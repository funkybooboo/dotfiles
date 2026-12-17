# 000241-devenv.sh -- devenv (nix-based dev environments)
# Installs: devenv (via the dotfiles flake, nix tier)
# Links:    --
# Enables:  --
# Note: one piece of software = one migration. devenv is the house
#       dev-environment front end as of the homelab's OPS-76 adoption
#       and the house template's devenv-first v2: a project's tools
#       and tasks come from its devenv flake, hash-locked, so no
#       install ever resolves from PyPI at random (pipx's October and
#       December 2026 advisory class). The nix tier is the only tier
#       for it: devenv is a nix-world tool, and the dotfiles flake's
#       nixpkgs pin locks the version (nixos-unstable carries 2.4.0
#       today); the version rolls with the 000600 pin pass, never on
#       its own. The homelab repo pins its own tools inside its own
#       devenv flake; this migration installs the CLI that runs it.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "devenv"

install_nix .#devenv

ok "devenv"
