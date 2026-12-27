#!/bin/sh
# One development Vault for all the projects on this computer (HashiCorp Vault,
# in a container of its own). The guide is README.md, beside this file.
#
#   dev-vault.sh up auto       set it up; it unlocks itself after every restart
#   dev-vault.sh up manual     set it up; a person unlocks it after every restart
#   dev-vault.sh up            start it again, as it was set up
#   dev-vault.sh unlock        unlock it by hand: the key is asked for and not shown
#   dev-vault.sh status
#   dev-vault.sh project NAME FILE [WHO=SETTING,SETTING ...]
#                              gives a project access to its own secrets and nothing
#                              else, and writes what it needs into its settings file.
#                              WHO=...: a running part of the project that reads these
#                              settings when it needs them (README.md). Running it again
#                              changes the rules; keys that work and secrets stay
#   dev-vault.sh stop          the secrets stay
#
# Nothing here deletes a secret, a volume or a container of another project, and
# no secret is printed. The one exception is `up manual`, which shows the person
# the unlocking key once.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
export DEV_VAULT_NAME="${DEV_VAULT_NAME:-dev-vault}"
export DEV_VAULT_PORT="${DEV_VAULT_PORT:-8200}"
name=$DEV_VAULT_NAME

die() { echo "$1" >&2; exit 1; }
compose() { docker compose -f "$here/compose.yaml" "$@"; }
in_vault() { docker exec -i "$name" sh -c "$1" vault "${2:-}"; } # a script, and one plain word for it
as_root='VAULT_TOKEN=$(cat /vault/keys/root); export VAULT_TOKEN; '
code() { c=0; docker exec "$name" vault status > /dev/null 2>&1 || c=$?; echo $c; } # 0 open, 2 locked
made() { docker exec "$name" vault operator init -status > /dev/null 2>&1; }

start() {
  for volume in data keys; do
    docker volume inspect "$name-$volume" > /dev/null 2>&1 || docker volume create --label "dev-vault=$name" "$name-$volume" > /dev/null
  done
  compose up -d
  for _ in $(seq 60); do
    case $(code) in 0|2) break;; esac
    sleep 1
  done
  case $(code) in 0|2) ;; *) die "Vault does not answer. See: docker logs $name";; esac
  # A project's containers reach it by a network of that project's own. A container that was made anew has to join again.
  docker network ls -q --filter "label=dev-vault=$name" | while read -r network; do join "$network"; done
}
join() {
  docker network inspect -f '{{range .Containers}}{{println .Name}}{{end}}' "$1" | grep -qx "$name" || docker network connect --alias dev-vault "$1" "$name"
}

set_up() { # auto or manual
  if [ "$1" = manual ] && [ ! -t 1 ]; then die "the unlocking key is shown once, to a person: run this yourself, in a terminal"; fi
  in_vault 'umask 077
    vault operator init -key-shares=1 -key-threshold=1 > /vault/keys/new &&
    sed -n "s/^Initial Root Token: //p" /vault/keys/new | tr -d "\n" > /vault/keys/root &&
    sed -n "s/^Unseal Key 1: //p" /vault/keys/new | tr -d "\n" > /vault/keys/unseal &&
    [ -s /vault/keys/root ] && [ -s /vault/keys/unseal ] && rm /vault/keys/new &&
    vault write sys/unseal key=@/vault/keys/unseal > /dev/null'
  for _ in $(seq 30); do # it is ready a moment after it opens
    if in_vault "$as_root"'vault secrets list -format=json 2>/dev/null | grep -q "\"secret/\"" || vault secrets enable -path=secret -version=2 kv' > /dev/null 2>&1; then ready=yes; break; fi
    sleep 1
  done
  [ "${ready:-}" = yes ] || die "Vault opened but its store of secrets was not made. Run this again."
  if [ "$1" = manual ]; then
    echo "The unlocking key. Keep it in a safe place: it is shown only now, and without it the secrets cannot be opened again."
    in_vault 'cat /vault/keys/unseal; echo; rm /vault/keys/unseal'
  fi
}

up() {
  if docker volume inspect "$name-data" > /dev/null 2>&1; then new=no; else new=yes; fi
  if [ "$new" = yes ]; then
    case ${1:-} in auto|manual) ;; *)
      die "There is no Vault here yet. It locks itself at every restart, so the person chooses first:
  up auto     it unlocks itself. Simple, but whoever can use Docker on this computer can open it
  up manual   a person types the key after every restart. Safer, and until then projects have no secrets";;
    esac
    if [ "$1" = manual ] && [ ! -t 1 ]; then die "the unlocking key is shown once, to a person: run this yourself, in a terminal"; fi
  fi
  start
  if ! made; then set_up "${1:-auto}"; fi
  for _ in $(seq 20); do [ "$(code)" != 0 ] || break; sleep 1; done
  status
}

status() {
  docker container inspect "$name" > /dev/null 2>&1 || die "there is no Vault here (dev-vault.sh up)"
  case $(code) in
    0) echo "Vault is open at http://localhost:$DEV_VAULT_PORT, for this computer only";;
    2) echo "Vault is running and locked: dev-vault.sh unlock"; exit 2;;
    *) die "Vault is not running (dev-vault.sh up)";;
  esac
}

unlock() {
  [ "$(code)" = 2 ] || { status; return; }
  if [ -t 0 ]; then
    shown=$(stty -g); trap 'stty "$shown"' EXIT; trap 'exit 1' INT TERM; stty -echo
  fi
  printf 'The unlocking key: ' >&2; IFS= read -r key || true; echo >&2
  printf '%s' "$key" | in_vault 'vault write sys/unseal key=- > /dev/null 2>&1' || die "that key does not open it"
  status
}

rules() { # who, what it may do
  printf '%s\n' "$2" | in_vault "$as_root"'vault policy write "$1" - > /dev/null' "$project-$1" || die "the access rules were not made"
}

project() {
  project=${1:-}; file=${2:-}
  printf '%s' "$project" | grep -Eq '^[a-z0-9][a-z0-9-]{0,40}$' || die "a project's name is small letters, digits and hyphens"
  [ -f "$file" ] || die "say which settings file of the project to write into; it must exist, and git must ignore it"
  folder=$(cd "$(dirname "$file")" && pwd)
  if git -C "$folder" rev-parse > /dev/null 2>&1 && ! git -C "$folder" check-ignore -q "$(basename "$file")"; then
    die "git does not ignore $file, so an access key must not be written there. Nothing was changed."
  fi
  [ "$(code)" = 0 ] || status

  # Two places for each project. settings/: what the project itself needs, such as the
  # key of a service. people/: what its users gave it, each their own.
  # Two access keys. The one for starting reads the settings. The one for the running
  # project (app) writes settings and sees which exist, but can neither read nor delete
  # one, so a hole in the project does not give them away. What a person gave, it reads,
  # writes and deletes, because it works with it and the person may take it back.
  # Beyond that a running part reads only the settings named for it. app=... adds them
  # to the running project's key; any other WHO gets a key of its own, for these alone.
  start_rules="path \"secret/data/$project/settings/*\" { capabilities = [\"read\"] }
path \"secret/metadata/$project/settings/*\" { capabilities = [\"read\"] }"
  app_rules="path \"secret/data/$project/settings/*\" { capabilities = [\"create\", \"update\"] }
path \"secret/metadata/$project/settings/*\" { capabilities = [\"read\"] }
path \"secret/data/$project/people/*\" { capabilities = [\"create\", \"update\", \"read\"] }
path \"secret/metadata/$project/people/*\" { capabilities = [\"read\", \"list\", \"delete\"] }"
  shift 2
  for reader in "$@"; do
    printf '%s' "$reader" | grep -Eq '^[a-z][a-z-]*=[a-z0-9-]+(,[a-z0-9-]+)*$' && [ "${reader%%=*}" != start ] || die "a reader looks like app=livekit or sign-in=google,mail"
  done
  uses="start app"
  rules start "$start_rules"
  for reader in "$@"; do
    who=${reader%%=*} may='"read"' own=""
    [ "$who" != app ] || may='"create", "update", "read"'
    for setting in $(printf '%s' "${reader#*=}" | tr , ' '); do
      own="$own
path \"secret/data/$project/settings/$setting\" { capabilities = [$may] }"
      [ "$who" = app ] || own="$own
path \"secret/metadata/$project/settings/$setting\" { capabilities = [\"read\"] }"
    done
    if [ "$who" = app ]; then app_rules="$app_rules$own"; else rules "$who" "$own"; uses="$uses $who"; fi
  done
  rules app "$app_rules"
  network="$name-$project"
  docker network inspect "$network" > /dev/null 2>&1 || docker network create --label "dev-vault=$name" "$network" > /dev/null
  join "$network"

  umask 077
  new=$(mktemp "$folder/.dev-vault.XXXXXX")
  trap 'rm -f "$new"' EXIT
  grep -Ev '^VAULT_(ADDR|PROJECT|NETWORK|[A-Z_]+_TOKEN)=' "$file" > "$new" || true
  [ -z "$(tail -c 1 "$new")" ] || echo >> "$new"
  {
    echo "VAULT_ADDR=http://127.0.0.1:$DEV_VAULT_PORT"
    echo "VAULT_PROJECT=$project"
    echo "VAULT_NETWORK=$network"
    for use in $uses; do
      line=VAULT_$(printf '%s' "$use" | tr a-z- A-Z_)_TOKEN
      token=$(sed -n "s/^$line=//p" "$file" | tail -n 1 | tr -d ' \r')
      if [ -z "$token" ] || ! printf '%s' "$token" | in_vault "$as_root"'vault write -field=policies auth/token/lookup token=- 2> /dev/null' | grep -Eq "(\[|[[:space:]])$project-$use(\]|[[:space:]]|$)"; then
        token=$(in_vault "$as_root"'vault token create -orphan -no-default-policy -policy="$1" -ttl=87600h -display-name="$1" -field=token' "$project-$use")
      fi
      [ -n "$token" ] || die "no access key was made. $file was left as it was."
      echo "$line=$token"
    done
  } >> "$new"
  cat "$new" > "$file" # the file keeps its owner and its rights
  echo "$project now has access to its own secrets (secret/$project/...), written into $file"
}

case ${1:-} in
  up) up "${2:-}";;
  unlock|status) "$1";;
  project) shift; [ $# -ge 2 ] || die "dev-vault.sh project NAME FILE [WHO=SETTING,SETTING ...]"; project "$@";;
  stop) compose stop;;
  *) sed -n '2,/^set -eu/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 1;;
esac
