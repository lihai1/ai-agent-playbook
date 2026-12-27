# One development Vault for all the projects on a computer

HashiCorp Vault in a container of its own. It keeps its secrets over restarts, answers on this computer only (`127.0.0.1:8200`: Windows, WSL and containers), and gives each project access to its own secrets and to nothing else.

```sh
sh dev-vault.sh up auto                  # or: up manual. The person chooses, see below
sh dev-vault.sh project shop ~/.config/dev-vault/shop.env # access for one project, written into this file
sh dev-vault.sh project shop ~/.config/dev-vault/shop.env app=payments mailer=mail # and a running part reads a setting itself
sh dev-vault.sh status
```

It is a suggestion for local development, not a requirement: whether a project uses it at all is the person's choice, asked per project (`references/devops.md`). It is not for production.

It needs Docker with Compose 2.23.1 or later. In WSL with Docker Desktop, run it inside WSL.

## Who unlocks it

Vault locks itself at every restart. Ask the person which they want, and set it up only after the answer:

| | What happens after a restart | What it costs |
| --- | --- | --- |
| `up auto` | it unlocks itself | the key lies in a Docker volume beside the data, so whoever can use Docker on the computer can open it |
| `up manual` | it stays locked until the person runs `dev-vault.sh unlock` and types the key | until then no project gets its secrets. The key is shown once, and without it the secrets are lost |

The person runs `up manual` in a terminal of their own, because the key is shown there.

In both, whoever can use Docker on the computer can read the administration key (volume `dev-vault-keys`). It protects projects from each other, and from what comes from outside. It does not protect from the person who owns the computer.

## What a project gets

`FILE` holds the project's access keys, so keep it outside the project's folder. Make it once, readable by its owner only, and start the project with it beside its own settings:

```sh
mkdir -p ~/.config/dev-vault && (umask 077; touch ~/.config/dev-vault/shop.env)
docker compose --env-file .env --env-file ~/.config/dev-vault/shop.env up
```

`project NAME FILE` writes five lines into `FILE` and changes no other line. A file inside a repository is refused unless git ignores it:

| Line | What it is |
| --- | --- |
| `VAULT_ADDR` | the address from this computer. From a container it is `http://dev-vault:8200`, on the network below |
| `VAULT_PROJECT` | its part in the Vault: `secret/<project>/` |
| `VAULT_NETWORK` | a Docker network that only this project and the Vault are on. The project's Compose file joins it as an external network |
| `VAULT_START_TOKEN` | reads `settings/`, for the command that starts the project. Give it to no container |
| `VAULT_APP_TOKEN` | for the running project: writes `settings/` and sees which exist, without reading them; reads, writes and deletes `people/` |

`settings/` is what the project itself needs, such as the key of a service. `people/` is what its users gave it, each under their own name; that one user sees only their own is the project's work, unless the place is locked per user, below. The project loads its settings when it starts, and says clearly when the Vault is locked or missing.

### A setting that counts at once

Ask the person when a changed setting counts. Without a reader nothing that runs can read `settings/`, so it counts from the next start. To make it count at once, name who reads what, and only what that part needs:

- `app=payments`: the running project may also read `settings/payments`.
- `mailer=mail,sms`: another part gets a key of its own, `VAULT_MAILER_TOKEN`, that reads these two and nothing else.

Running `project` again sets the rights to exactly what the command says, so repeat the readers. Secrets stay, and so do the keys that work. When a key leaked, cancel it in the Vault and run `project` again: it makes a new one.

### Locking `people/` per user

For a project whose users give it secrets, when the person chose it. The script does not set this up; the project does, in the Vault and in its own code:

- The Vault checks the user's sign-in token itself (its JWT login), against the service that issued it, and gives a short key for `people/<that user>/` alone (a templated policy).
- The project's own key loses the right to read `people/`. It may keep deleting, so that a removed user's secrets go too. Running `project` again gives the right back, so take it away again after it.
- Check it: a user opens their own, another user's is refused, and the project's key alone is refused.

## What must not happen

- Never delete the container, the volumes `dev-vault-data` and `dev-vault-keys`, or a copy of them, without the person's explicit yes. `docker compose down -v` does not delete these volumes.
- Never print a key or a secret. `dev-vault.sh` prints none, except the unlocking key at `up manual`.
- Only development keys, never production ones.

`sh test.sh` checks all of this on throwaway Vaults of its own, in about a minute.
