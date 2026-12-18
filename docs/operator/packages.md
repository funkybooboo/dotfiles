# Packages

How software sources are prioritized and installed.

## Install priority

Software is installed in priority order from the first source that can
provide it. Each install is recorded in the migration that owns it.

| Tier | Source | What lives here |
|------|--------|-----------------|
| 1 | **pacman** | Arch official repos (core/extra/multilib), GPG-signed. Dominant tier. |
| 2 | **upstream release assets** | Prebuilt binaries or source tarballs published by the project itself on its GitHub/GitLab/Codeberg/etc. release page. sha256-verified against an upstream-published checksum file, GPG-verified where a release key exists (e.g. Mullvad Browser, LibreWolf, gcx, HandBrake). |
| 3 | **nix** | Local flake (`flake.nix`) wrapping nixpkgs with `allowUnfree = true`, pinned via `flake.lock`. Hermetic sandboxed builds, PR-reviewed, binary cache at cache.nixos.org. |
| 4 | **from source** | Clone the repo (or download a source tarball from the releases page) and build it. Used when no prebuilt binary is published.
| 5 | **flatpak** | Flathub. Proton Pass GUI (Proton's official Linux dist), Bottles, OrcaSlicer, Heroic Games Launcher, LocalSend. |

Tier 4 sources live in one of two places: personal repos are pinned as git
submodules under `sources/` (rolled forward by `setup.sh`, pointer-committed
like `flake.lock`, builds stamp-skipped via `~/.cache/dotfiles-sources`),
while dev-driven projects (Ladybird, 000329) live as operator-owned trees
under `~/Projects` and are built by their own helper (`ladybird-dev`): the
fix -> daily-drive -> PR workflow means there is no pin at all, and
migrations provide only deps + the helper, never touching the tree.

**No language-ecosystem registries as install sources for machine state.**
Pypi, npm, RubyGems and friends never serve software this repo installs:
unpinned install-time resolution (`uv tool`, `pipx`, `npm -g`, `gem
install`) is excluded from every tier, and a tier-4 build must carry its
dependency pins in the audited repo (a committed Cargo.lock, or vendored
dependencies) so our build reproduces against frozen hashes -- resolution
happened upstream, not on this machine at install time. The ruling's
provenance (2026-12-18): gunchev's usbguard_gui, audited clean in its own
~5k lines, was rejected anyway -- its only install path resolves PyQt6
from PyPI at install time, a channel the audit-gated pin cannot close, and
the compromise lands in the same privilege tier the app's polkit rule
opens. Cargo-locked builds (lazycsv 000540, USBGuardGUI 000620) remain
legit under this rule: hash-pinned in-repo is the accepted pattern. Scope:
machine state -- what migrations own; per-project dev ecosystems stay
governed by the per-project rule below.

**No AUR or yay.** Packages not in Arch official repos come from the
upstream release assets, then nix, then from source. Language runtimes
(rust, python, go, node, zig, bun) are managed globally by mise;
language-ecosystem packages (cargo, npm, pip, go, gem) are per-project only.

### nix usage

Nix itself is installed by `000011-nix` via the **upstream Nix installer**
(`releases.nixos.org`), NOT the Arch `extra/nix` pacman package -- the Arch
package links `libmimalloc` and crashes (SIGSEGV) on glibc ABI bumps. Update
nix itself with `nix upgrade-nix`; update flake packages as below.

```bash
nix profile add .#<pkg>       # install a package from the flake
nix profile upgrade --all      # upgrade all nix packages
nix flake update               # bump the nixpkgs pin (in ~/dotfiles/)
nix upgrade-nix               # upgrade nix itself (upstream installer)
```

One known ceiling (000614): the Proton exit tunnel kills concurrent flows,
so nix's parallel substitution downloads can die mid-upgrade. The warning
carries its cause on every run, affected packages stay pinned at working
versions, and the real fix is router/tunnel work (homelab territory), not
any local lever -- every local lever was tried and exonerated.

