#!/bin/sh
# Checks dev-vault.sh on two throwaway Vaults with names, ports and volumes of their
# own, and removes them at the end. The real Vault of the computer is not touched.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); failed=0
export DEV_VAULT_NAME="dev-vault-test-$$" DEV_VAULT_PORT="${TEST_PORT:-18200}"
name=$DEV_VAULT_NAME
cleanup() {
  for n in "$name" "$name-m"; do
    docker rm -f "$n" > /dev/null 2>&1 || true
    docker network rm "$n-one" "$n-two" "${n}_default" > /dev/null 2>&1 || true
    docker volume rm "$n-data" "$n-keys" > /dev/null 2>&1 || true
  done
  rm -rf "$tmp"
}
trap cleanup EXIT; trap 'exit 1' INT TERM
run() { status=0; out=$(sh "$here/dev-vault.sh" "$@" < /dev/null 2>&1) || status=$?; }
check() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; echo "$out"; failed=1; fi; }
line() { sed -n "s/^$2=//p" "$tmp/$1.env"; }
ask() { # project, START or APP, method, path: the answer's code
  curl -s --noproxy '*' -o "$tmp/answer" -w '%{http_code}' -X "$3" -H "X-Vault-Token: $(line "$1" "VAULT_$2_TOKEN")" -d '{"data":{"KEY":"value-1"}}' "http://127.0.0.1:$DEV_VAULT_PORT/v1/secret/$4"
}
opens() { for _ in $(seq 40); do run status; [ "$status" != 0 ] || return 0; sleep 1; done; return 1; }

run up
check "without a choice nothing is set up, and both choices are explained" '[ $status -ne 0 ] && printf "%s" "$out" | grep -q "up auto" && printf "%s" "$out" | grep -q "up manual" && ! docker volume inspect $name-data > /dev/null 2>&1'
run up auto
check "it is set up and open" '[ $status -eq 0 ] && printf "%s" "$out" | grep -q "Vault is open"'
check "it listens on this computer only" '[ "$(docker port $name | sed "s/.*-> //" | sort -u)" = "127.0.0.1:$DEV_VAULT_PORT" ]'
printf 'MINE=kept' > "$tmp/one.env"; : > "$tmp/two.env"
run project one "$tmp/one.env"
check "a project gets its access, its own lines stay, and no key is printed" '[ $status -eq 0 ] && [ "$(line one MINE)" = kept ] && [ -n "$(line one VAULT_APP_TOKEN)" ] && ! printf "%s" "$out" | grep -q "$(line one VAULT_APP_TOKEN)"'
run project two "$tmp/two.env"
git init -q "$tmp/repo"; : > "$tmp/repo/open.env"; run project one "$tmp/repo/open.env"
check "a file that git would commit is refused" '[ $status -ne 0 ] && [ ! -s "$tmp/repo/open.env" ]'
run project '../one' "$tmp/one.env"; check "a name that is not a plain word is refused" '[ $status -ne 0 ]'

check "the running project writes a setting" '[ "$(ask one APP POST data/one/settings/a)" = 200 ]'
check "and cannot read or delete it" '[ "$(ask one APP GET data/one/settings/a)$(ask one APP DELETE metadata/one/settings/a)$(ask one APP DELETE data/one/settings/a)" = 403403403 ]'
check "its start reads it, and writes nothing" '[ "$(ask one START GET data/one/settings/a)$(ask one START POST data/one/settings/a)" = 200403 ]'
check "what a person gave is written, read and deleted" '[ "$(ask one APP POST data/one/people/p)$(ask one APP GET data/one/people/p)$(ask one APP DELETE metadata/one/people/p)$(ask one APP GET data/one/people/p)" = 200200204404 ]'
ask one APP POST data/one/people/q > /dev/null
check "its start does not see what people gave" '[ "$(ask one START GET data/one/people/q)" = 403 ]'
for use in APP START; do
  check "another project reaches none of it ($use)" '[ "$(ask two $use GET data/one/settings/a)$(ask two $use POST data/one/settings/a)$(ask two $use GET data/one/people/q)$(ask two $use GET metadata/one/people/?list=true)$(ask two $use GET metadata/?list=true)" = 403403403403403 ]'
done

# Running parts that read a few settings themselves. The keys that are there stay.
for a in a b c; do ask one APP POST "data/one/settings/$a" > /dev/null; done
kept=$(line one VAULT_APP_TOKEN)
run project one "$tmp/one.env" app=a sign-in=b,c
check "readers are added: the project's keys and secrets stay as they were" '[ $status -eq 0 ] && [ "$(line one VAULT_APP_TOKEN)" = "$kept" ] && [ "$(ask one START GET data/one/settings/a)" = 200 ] && [ "$(line one MINE)" = kept ]'
check "the running project reads the one setting named for it, and still writes all" '[ "$(ask one APP GET data/one/settings/a)$(ask one APP GET data/one/settings/b)$(ask one APP POST data/one/settings/a)$(ask one APP POST data/one/settings/b)$(ask one APP DELETE data/one/settings/a)" = 200403200200403 ]'
check "another part reads its own two, and nothing else" '[ "$(ask one SIGN_IN GET data/one/settings/b)$(ask one SIGN_IN GET metadata/one/settings/c)$(ask one SIGN_IN GET data/one/settings/a)$(ask one SIGN_IN POST data/one/settings/b)$(ask one SIGN_IN GET data/one/people/q)$(ask one SIGN_IN GET data/two/settings/a)" = 200200403403403403 ]'
cp "$tmp/one.env" "$tmp/before"; run project one "$tmp/one.env" 'app=../two'
check "a setting that is not a plain word is refused, and nothing changes" '[ $status -ne 0 ] && cmp -s "$tmp/one.env" "$tmp/before"'

inside() { docker run --rm --network "$1" --entrypoint wget hashicorp/vault:2.2.3 -qO- "http://dev-vault:8200/v1/sys/health" 2> /dev/null; }
check "a project's containers reach it by name" 'inside $name-one | grep -q "\"sealed\":false"'
docker restart "$name" > /dev/null; opens || true
check "after a restart it unlocks itself, and the secrets are there" '[ "$(ask one START GET data/one/settings/a)" = 200 ] && grep -q value-1 "$tmp/answer"'
docker compose -f "$here/compose.yaml" down -v > /dev/null 2>&1; run up
check "down -v deletes no secret, and up brings everything back" '[ $status -eq 0 ] && [ "$(ask one START GET data/one/settings/a)" = 200 ] && inside $name-two | grep -q "\"sealed\":false"'

export DEV_VAULT_NAME="$name-m" DEV_VAULT_PORT=$((DEV_VAULT_PORT + 1))
run up manual
check "unlocked by hand: not set up without a person who sees the key" '[ $status -ne 0 ] && ! docker volume inspect $name-m-data > /dev/null 2>&1'
script -qec "sh '$here/dev-vault.sh' up manual" /dev/null < /dev/null > "$tmp/shown" 2>&1 || true
key=$(tr -d '\r' < "$tmp/shown" | grep -A1 "The unlocking key\." | tail -n 1)
out=""; check "the key is shown once and stays nowhere" '[ ${#key} -ge 40 ] && ! docker exec $name-m ls /vault/keys | grep -Eq "unseal|new"'
docker restart "$name-m" > /dev/null; sleep 5; run up
check "after a restart it stays locked" '[ $status -eq 2 ] && printf "%s" "$out" | grep -q "locked"'
unlock() { status=0; out=$(echo "$1" | sh "$here/dev-vault.sh" unlock 2>&1) || status=$?; }
unlock "wrong"; check "a wrong key does not open it" '[ $status -ne 0 ]'
unlock "$key"; check "the right key opens it, and is not printed" '[ $status -eq 0 ] && ! printf "%s" "$out" | grep -qF "$key"'

[ "$failed" -eq 0 ] && echo "all passed" || { echo "some checks FAILED"; exit 1; }
