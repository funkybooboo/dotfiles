# Dotfiles

Arch Linux + Hyprland, managed as ordered, idempotent migrations.

## Quick start

```bash
git clone --recurse-submodules git@github.com:funkybooboo/dotfiles.git ~/dotfiles
cd ~/dotfiles
./migrate.sh    # install and configure everything; safe to re-run
# reboot into Hyprland
./setup.sh      # secrets, project repos, NAS sync
```

Installing onto a bare machine instead? See [docs/operator/install.md](docs/operator/install.md).

## How it works

One migration per piece of software. Each `migrations/NNNNNN-*.sh` installs the
thing it owns and links the config it owns, and must be safe to re-run;
`migrate.sh` runs them in lexicographic order. Config under `root/home/` is
symlinked into `~/`, so editing a live file edits the repo and `git status`
reports real drift.

`migrate.sh` handles software and knows nothing about your accounts.
`setup.sh` is the part that needs secrets and network: vault login, cloning
project repos, NAS sync.

## Documentation

The docs are organized by who reads them -- the [index](docs/README.md)
maps the homes. For the operator, running the machine:

- [Install](docs/operator/install.md) -- quick start, archinstall from scratch, what to back up first
- [Migrations](docs/operator/migrations.md) -- how the migration run works, writing one, snapshots and rollback
- [Packages](docs/operator/packages.md) -- which install tier to reach for, and when nix is the right one
- Keybindings -- every bind; the file (`docs/keybindings.md`) is generated
  on the machine by `hypr-keybindings-doc` (needs Hyprland running), so it
  is deliberately not tracked and not linked -- see [Install](docs/operator/install.md)
- [Contents](docs/operator/contents.md) -- repository layout and the scripts it ships
- [Secrets](docs/operator/secrets.md) -- vault, `secretmgr`, what never lands in git
- [NAS and gaming](docs/operator/nas_and_gaming.md) -- sync timers, Steam and Proton

For anyone changing this repo: the [workflows](docs/dev/workflows/README.md),
the [standards](docs/dev/standards/documentation.md), and the enforced rules
in [RULEBOOK.md](RULEBOOK.md).

- [Plans](plans/README.md) -- the planning layer: roadmap, stories, records, open questions

## License

GPL -- see [LICENSE](LICENSE)
