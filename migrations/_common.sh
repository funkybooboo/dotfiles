#!/usr/bin/env bash
# _common.sh -- shared helpers and globals for migrations
#
# Sourced once by migrate.sh before running migrations. Each migration also
# guard-sources this file so it can be executed standalone:
#
#   [[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"
#
# Conflict policy: backup-only. A conflicting real file at a link target is
# moved to <dest>.bak.N before symlinking. There are no --force/--merge/--dry
# modes and no restore mode.

set -euo pipefail

# =============================================================================
# PATHS (computed from this file's location so standalone runs work)
# =============================================================================

if [[ -z "${_COMMON_LOADED:-}" ]]; then
  _COMMON_LOADED=1
fi

MIGRATIONS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$MIGRATIONS_DIR/.." && pwd)"
DOTFILES_ROOT="$REPO_ROOT/root"
DOTFILES_ROOT_ETC="$DOTFILES_ROOT/etc"
DOTFILES_HOME="$DOTFILES_ROOT/home"
DOTFILES_SOURCES="$REPO_ROOT/sources"

# =============================================================================
# COLORS & OUTPUT
# =============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

ok()   { echo -e "  ${GREEN}[+]${NC} $*"; }
fail() { echo -e "  ${RED}[x]${NC} $*"; }
warn() { echo -e "  ${YELLOW}[!]${NC} $*"; }
info() { echo -e "  ${BLUE}->${NC} $*"; }
skip() { echo -e "  ${DIM}-${NC} ${DIM}$*${NC}"; }

section() {
  if [[ -n "${_DOTFILES_QUIET:-}" ]]; then
    # Compact: one dim line, no box. Keeps progress visible without the
    # 3-line cyan banner that dominates steady-state re-run output.
    echo -e "${DIM}-- $* ${NC}"
  else
    echo ""
    echo -e "${BOLD}${CYAN}==========================================${NC}"
    echo -e "${BOLD}${CYAN}  $*${NC}"
    echo -e "${BOLD}${CYAN}==========================================${NC}"
  fi
}

# Summary tracking -- collected and printed once at the end by migrate.sh
WARNINGS=()
ERRORS=()
_add_warning() { WARNINGS+=("$1"); }
_add_error()   { ERRORS+=("$1"); }

# =============================================================================
# COMMAND HELPERS
# =============================================================================

# Run a command. Kept as a thin wrapper so migrations read clearly and so a
# single choke point exists if behaviour ever needs to change.
run_cmd() {
  "$@"
}

# Retry a command up to N times with a delay between attempts.
# Usage: run_cmd_retry <retries> <delay_secs> <cmd> [args...]
run_cmd_retry() {
  local retries="$1"; shift
  local delay="$1"; shift
  local attempt=1
  while [[ $attempt -le $retries ]]; do
    if "$@"; then
      return 0
    fi
    if [[ $attempt -lt $retries ]]; then
      warn "attempt $attempt/$retries failed for: $* -- retrying in ${delay}s"
      sleep "$delay"
    fi
    attempt=$((attempt + 1))
  done
  return 1
}

# =============================================================================
# PACKAGE INSTALL HELPERS
# =============================================================================

# Install pacman packages idempotently (--needed skips already-installed).
# Always returns 0 so a single pacman failure (package renamed, removed,
# conflict, or moved to nix) doesn't abort the migration run under 'set -e'.
#
# Resilience: a single bad target in a multi-package `pacman -S` aborts the
# ENTIRE transaction (none of the other packages install). To avoid that, we
# pre-filter the requested packages against the sync repos with `pacman -Si`,
# install the available ones in one transaction, and warn explicitly about any
# that are not in a pacman repo (those are usually nix packages or renamed
# packages that belong in install_nix instead).
#
# Failures are recorded via _add_warning and surface in the final summary.
# Usage: install_pacman pkg1 pkg2 ...
install_pacman() {
  local pkg available=() missing=()
  for pkg in "$@"; do
    if pacman -Si "$pkg" >/dev/null 2>&1; then
      available+=("$pkg")
    else
      missing+=("$pkg")
    fi
  done

  if (( ${#missing[@]} > 0 )); then
    warn "not in pacman repos (skipping -- likely nix or renamed): ${missing[*]}"
    _add_warning "pacman packages not in repos (install via nix or manually): ${missing[*]}"
  fi

  if (( ${#available[@]} > 0 )); then
    if [[ -n "${_DOTFILES_QUIET:-}" ]]; then
      # Quiet: run pacman to a temp file (NOT inside $(...) -- command
      # substitution strips sudo's controlling terminal, so an expired sudo
      # timestamp mid-run would fail with "a terminal is required to read the
      # password" and silently install nothing). A normal `sudo ... >file 2>&1`
      # keeps the TTY for the prompt. `sudo -v` first refreshes the timestamp so
      # the captured call won't need to prompt blind. On a pure no-op ("there is
      # nothing to do") the spam ("warning: X is up to date -- skipping" x N) is
      # suppressed entirely; the calling migration's own ok line still reports
      # the package. On a real install the captured output is replayed so
      # upgrades/errors stay visible.
      sudo -v 2>/dev/null || true
      local _pac_tmp; _pac_tmp=$(mktemp)
      if sudo pacman -S --needed --noconfirm "${available[@]}" >"$_pac_tmp" 2>&1; then
        grep -q 'there is nothing to do' "$_pac_tmp" || cat "$_pac_tmp"
      else
        cat "$_pac_tmp"
        warn "pacman install failed for one or more packages: ${available[*]}"
        _add_warning "pacman install failed for: ${available[*]}"
      fi
      rm -f "$_pac_tmp"
    else
      if ! sudo pacman -S --needed --noconfirm "${available[@]}"; then
        warn "pacman install failed for one or more packages: ${available[*]}"
        _add_warning "pacman install failed for: ${available[*]}"
      fi
    fi
  fi
}

# -----------------------------------------------------------------------------
# Install a Flatpak app from the flathub remote. Idempotent + non-fatal.
# Requires the flathub remote (provisioned by 000301-flatpak.sh).
# Usage: install_flatpak <app-id>
install_flatpak() {
  local app="$1"
  if flatpak list --columns=application 2>/dev/null | grep -qx "$app"; then
    skip "flatpak $app (installed)"
    return 0
  fi
  if flatpak install -y --noninteractive flathub "$app"; then
    ok "flatpak: $app"
  else
    warn "flatpak install failed: $app"
    _add_warning "flatpak install failed: $app"
  fi
}

# Remove a Flatpak app idempotently (non-fatal). Skips if not installed.
# Used when an app moves off flatpak to a pacman/nix package so the
# flatpak copy doesn't ghost the replacement .desktop / binary. `--delete-data`
# drops the app's per-user data too (the new package keeps none of it by design).
# Usage: remove_flatpak <app-id> <keep|purge>
# The intent is NAMED, never guessed: a MOVE (flatpak -> nix, say)
# passes keep so the new tier picks up configs; a pure REMOVAL passes
# purge -- no trace left, data included (the 2026-12-18 operator
# ruling: remove = gone entirely; move = configs survive; migrations
# do neither -- this helper serves direct acts only). A missing
# intent falls back to keep and warns: destroying data on ambiguity
# is the one default this repo will not ship.
remove_flatpak() {
  local app="$1"
  local intent="${2:-}"
  if [[ "$intent" != "keep" && "$intent" != "purge" ]]; then
    warn "remove_flatpak: intent not named (keep|purge) -- keeping data, name the intent"
    intent="keep"
  fi
  if ! flatpak list --columns=application 2>/dev/null | grep -qx "$app"; then
    skip "flatpak $app (not installed)"
    return 0
  fi
  info "removing flatpak: $app (intent: $intent)"
  local _dd=""
  [[ "$intent" == "purge" ]] && _dd="--delete-data"
  if flatpak uninstall -y --noninteractive $_dd "$app" 2>/dev/null; then
    ok "removed flatpak: $app (intent: $intent)"
  else
    warn "failed to remove flatpak $app"
    _add_warning "failed to remove flatpak: $app"
  fi
}

# -----------------------------------------------------------------------------
# Resolve the nix binary. nix is installed by 000011 via the UPSTREAM Nix
# installer (releases.nixos.org), NOT the Arch extra/nix pacman package, so it
# lives at /nix/var/nix/profiles/default/bin/nix and only reaches PATH for NEW
# login shells via /etc/profile.d/nix.sh. migrate.sh sources each migration in
# an isolated subshell that does NOT re-source that file, so `command -v nix`
# is empty for every migration AFTER 000011 in the same run. Fall back to the
# absolute installer path so `install_nix` keeps working in-process after the
# pacman->upstream swap.
_nix_bin() {
  if command -v nix &>/dev/null; then
    command -v nix
  elif [[ -x /nix/var/nix/profiles/default/bin/nix ]]; then
    echo /nix/var/nix/profiles/default/bin/nix
  fi
}

# -----------------------------------------------------------------------------
# Install a package from our local flake (~/dotfiles/flake.nix) via
# `nix profile add`. Idempotent + non-fatal. This is the TIER 2 install
# source (after pacman). The flake wraps nixpkgs with allowUnfree = true
# and pins the nixpkgs revision via flake.lock -- so `nix profile add .#<pkg>`
# works for both free and unfree packages without --impure or env vars.
# No sudo needed -- nix installs into the user's profile (~/.nix-profile/).
# Usage: install_nix <flake-attribute>   e.g. install_nix .#calcure
install_nix() {
  local attr="$1"
  local pkgname="${attr#.#}"
  local nix_bin; nix_bin="$(_nix_bin)"
  if [[ -z "$nix_bin" ]]; then
    warn "nix not found -- run the nix migration (000011) first"
    _add_warning "nix not installed; cannot install $pkgname"
    return 0
  fi
  # Check if already installed -- match the exact flake attribute line in
  # `nix profile list` to avoid false positives from substring matches.
  # The flake attribute appears as "packages.x86_64-linux.<pkgname>" for
  # our local flake. We capture to a temp file first because `nix profile
  # list` is non-deterministic under pipefail (intermittently returns
  # partial/empty output when piped directly).
  local _nix_list_tmp
  _nix_list_tmp=$(mktemp)
  "$nix_bin" profile list >"$_nix_list_tmp" 2>/dev/null || true
  if grep -q "packages\.x86_64-linux\.$pkgname" "$_nix_list_tmp"; then
    rm -f "$_nix_list_tmp"
    skip "nix $pkgname (installed)"
    return 0
  fi
  rm -f "$_nix_list_tmp"
  info "installing $pkgname from flake"
  if "$nix_bin" profile add "$attr" 2>/dev/null; then
    ok "nix: $pkgname"
  else
    warn "nix profile add failed for $pkgname"
    _add_warning "nix install failed: $pkgname"
  fi
}

# -----------------------------------------------------------------------------
# Remove one or more packages idempotently (non-fatal). Used to drop superseded
# packages after their nix/pacman replacement is
# in place. Uses plain -R (leaves shared deps as orphans; a later `pacman -Qdt`
# cleanup can sweep them) and falls back to -Rdd if a dep check blocks removal.
# Usage: remove_pkg <pkg1> [pkg2 ...]
remove_pkg() {
  local pkg
  for pkg in "$@"; do
    if ! pacman -Q "$pkg" &>/dev/null; then
      skip "$pkg (not installed)"
      continue
    fi
    info "removing superseded package: $pkg"
    if sudo pacman -R --noconfirm "$pkg" 2>/dev/null; then
      ok "removed: $pkg"
    elif sudo pacman -Rdd --noconfirm "$pkg" 2>/dev/null; then
      ok "removed (--nodeps): $pkg"
    else
      warn "failed to remove $pkg"
      _add_warning "failed to remove: $pkg"
    fi
  done
}

# -----------------------------------------------------------------------------
# Remove one or more apt packages idempotently (non-fatal). The apt mirror of
# remove_pkg. No-op when apt is absent: migrations shared verbatim with the
# work (Debian) repo call this unconditionally so the two files stay identical,
# and on this Arch machine apt does not exist -- the package is simply not
# installed, which is what the caller wants asserted anyway.
# Usage: remove_apt <pkg1> [pkg2 ...]
remove_apt() {
  if ! command -v apt-get &>/dev/null; then
    skip "$* (not installed; no apt on this machine)"
    return 0
  fi
  local pkg
  for pkg in "$@"; do
    if ! dpkg -s "$pkg" &>/dev/null; then
      skip "$pkg (not installed)"
      continue
    fi
    info "removing package: $pkg"
    if sudo apt-get remove --purge -y "$pkg" >/dev/null 2>&1; then
      ok "removed: $pkg"
    else
      warn "failed to remove $pkg"
      _add_warning "failed to remove: $pkg"
    fi
  done
}

# -----------------------------------------------------------------------------
# Drop packages from the nix profile after their flake attr is gone. Deleting the
# attr stops a fresh install pulling it, but an existing profile keeps the old
# closure installed and on PATH ahead of the pacman copy.
# Usage: remove_nix <pkg1> [pkg2 ...]
remove_nix() {
  local nix_bin
  nix_bin="$(_nix_bin)"
  [[ -n "$nix_bin" ]] || return 0

  # Captured to a temp file rather than piped: `nix profile list` is
  # non-deterministic under pipefail and intermittently yields partial or empty
  # output when piped directly, which reads as "not installed" and silently skips
  # the removal. install_nix already does this for the same reason.
  local list_tmp
  list_tmp=$(mktemp)
  "$nix_bin" profile list >"$list_tmp" 2>/dev/null || true

  local pkg
  for pkg in "$@"; do
    if ! grep -q "packages\\.x86_64-linux\\.$pkg" "$list_tmp"; then
      skip "nix $pkg (not installed)"
      continue
    fi
    info "removing superseded nix package: $pkg"
    if "$nix_bin" profile remove "$pkg" >/dev/null 2>&1; then
      ok "removed nix: $pkg"
    else
      warn "failed to remove nix $pkg"
      _add_warning "failed to remove nix package: $pkg"
    fi
  done

  rm -f "$list_tmp"
}

# -----------------------------------------------------------------------------
# Stop and disable a user unit this repo no longer ships. The mirror of
# enable_user_service, and needed for the same reason the package removers are:
# deleting the unit file stops a fresh machine ever enabling it, but an existing
# machine keeps the enabled symlink and keeps restarting the service -- which for
# a unit with Restart=always means it never actually stops.
# Usage: disable_user_service <unit>
disable_user_service() {
  local unit="$1"

  if ! systemctl --user list-unit-files "$unit" &>/dev/null \
     || ! systemctl --user is-enabled --quiet "$unit" 2>/dev/null \
        && ! systemctl --user is-active --quiet "$unit" 2>/dev/null; then
    skip "$unit (not enabled)"
    return
  fi

  if systemctl --user disable --now "$unit" 2>/dev/null; then
    ok "disabled: $unit"
  else
    warn "failed to disable $unit"
    _add_warning "systemd user unit failed to disable: $unit"
  fi

  systemctl --user daemon-reload 2>/dev/null || true
}

# -----------------------------------------------------------------------------
# Remove deployed symlinks whose repo source is gone. Deleting a file from
# root/home/ stops a fresh machine ever getting it, but leaves a dangling link on
# every machine that already ran the migration which created it -- and a dangling
# link on PATH is worse than a missing one, because it resolves and then fails.
# The test is exact: a symlink whose target does not exist, nothing else.
# Usage: unlink_stale <path1> [path2 ...]
unlink_stale() {
  local path
  for path in "$@"; do
    if [[ -L "$path" && ! -e "$path" ]]; then
      rm -f "$path"
      ok "removed dangling link: $path"
    fi
  done
}

# =============================================================================
# BUILT-FROM-SOURCE HELPERS
# =============================================================================

# source_ready <name>
#   True when sources/<name> is a populated submodule. Callers either report:
#     if source_ready 99; then ok "..."; fi
#   or short-circuit:
#     source_ready lazycsv || { return 0 2>/dev/null || exit 0; }
#   Tests `.git` with -e, NOT -d: a populated submodule's .git is a FILE holding
#   a `gitdir:` pointer. The remediation hint uses $REPO_ROOT rather than a
#   literal path, which matters here -- both repos are cloned on the same machine
#   and a hardcoded ~/dotfiles names the sibling, not this one.
source_ready() {
  local name="$1"
  [[ -e "$DOTFILES_SOURCES/$name/.git" ]] && return 0
  warn "sources/$name not populated -- skipping build"
  _add_warning "sources/$name missing; run 'git -C $REPO_ROOT submodule update --init sources/$name'"
  return 1
}

_SOURCES_STAMP_DIR="$HOME/.cache/dotfiles-sources"

# source_built_current <name> <bin>
#   True when <bin> resolves AND was built from the commit sources/<name> is
#   currently at, meaning the build can be skipped. A missing binary rebuilds even
#   when the stamp matches, so deleting the binary is a valid way to force one.
source_built_current() {
  local name="$1" bin="$2" head stamp
  command -v "$bin" &>/dev/null || return 1
  head="$(git -C "$DOTFILES_SOURCES/$name" rev-parse HEAD 2>/dev/null)" || return 1
  stamp="$(cat "$_SOURCES_STAMP_DIR/$name" 2>/dev/null)" || return 1
  [[ -n "$head" && "$head" == "$stamp" ]]
}

# source_mark_built <name>
#   Record the commit just built. Call only after a successful build AND install.
source_mark_built() {
  local name="$1" head
  head="$(git -C "$DOTFILES_SOURCES/$name" rev-parse HEAD 2>/dev/null)" || return 0
  mkdir -p "$_SOURCES_STAMP_DIR"
  printf '%s\n' "$head" >"$_SOURCES_STAMP_DIR/$name"
}

# =============================================================================
# SYSTEMD HELPERS
# =============================================================================

# Enable a systemd USER service idempotently. Runs daemon-reload first so newly
# linked unit files are picked up. Starts the unit if not already active.
# Accepts dotfiles-shipped units AND package-provided units.
# Usage: enable_user_service "foo.service"
enable_user_service() {
  local unit="$1"
  # daemon-reload BEFORE the existence check, so a unit file linked moments
  # ago in this migration is visible to it.
  systemctl --user daemon-reload 2>/dev/null || true
  # Resolve the unit through systemd, never a filesystem path: dotfiles
  # units live in ~/.config/systemd/user/ after link_file, but package-
  # provided units (podman.socket, ...) only exist under /usr/lib/systemd/user.
  # The old $HOME/.config path check silently skipped package units, so a
  # migration's declared enable never actually happened for them -- the
  # user podman.socket was disabled on a machine whose 000204-podman
  # migration claimed to enable it, and the docker-API clients died with it.
  if ! systemctl --user cat "$unit" >/dev/null 2>&1; then
    skip "$unit (unit not known to systemd)"
    return
  fi
  if systemctl --user is-enabled --quiet "$unit" 2>/dev/null; then
    systemctl --user start "$unit" 2>/dev/null || true
    skip "$unit (already enabled)"
  else
    if systemctl --user enable --now "$unit" 2>/dev/null; then
      ok "enabled: $unit"
    else
      warn "failed to enable $unit"
      _add_warning "systemd user unit failed to enable: $unit"
    fi
  fi
}

# Enable a systemd SYSTEM service idempotently (sudo). Runs daemon-reload first.
# Usage: enable_system_service "foo.service"
# Note: Starts the unit immediately (--now). Only use this for services that
#       cannot disrupt the running session. For services that would (e.g.
#       greetd grabbing the active TTY, ufw dropping an SSH session), use
#       enable_system_service_no_start instead -- the unit starts on next boot.
enable_system_service() {
  local unit="$1"
  sudo systemctl daemon-reload 2>/dev/null || true
  if sudo systemctl is-enabled --quiet "$unit" 2>/dev/null; then
    sudo systemctl start "$unit" 2>/dev/null || true
    skip "$unit (already enabled)"
  else
    if sudo systemctl enable --now "$unit" 2>/dev/null; then
      ok "enabled: $unit"
    else
      warn "failed to enable $unit"
      _add_warning "systemd system unit failed to enable: $unit"
    fi
  fi
}

# Enable a systemd SYSTEM service idempotently (sudo) WITHOUT starting it now.
# Use for services that would disrupt the running session if started
# immediately (greetd takes over the active VT; ufw applies default-deny and
# can drop an SSH session). The unit is enabled and will start on next boot.
# Usage: enable_system_service_no_start "foo.service"
enable_system_service_no_start() {
  local unit="$1"
  sudo systemctl daemon-reload 2>/dev/null || true
  if sudo systemctl is-enabled --quiet "$unit" 2>/dev/null; then
    skip "$unit (already enabled -- starts on next boot)"
  else
    if sudo systemctl enable "$unit" 2>/dev/null; then
      ok "enabled (no start): $unit -- starts on next boot"
    else
      warn "failed to enable $unit"
      _add_warning "systemd system unit failed to enable: $unit"
    fi
  fi
}

# Disable a systemd SYSTEM service idempotently (sudo). Disables and stops it,
# then reloads so the unit drop-in dirs and dependencies settle. The mirror of
# enable_system_service, for retiring a service a migration used to enable:
# deleting the enabling call only stops fresh machines from enabling it.
# Usage: disable_system_service "foo.service"
disable_system_service() {
  local unit="$1"

  if ! sudo systemctl is-enabled --quiet "$unit" 2>/dev/null \
     && ! sudo systemctl is-active --quiet "$unit" 2>/dev/null; then
    skip "$unit (not enabled)"
    return
  fi

  if sudo systemctl disable --now "$unit" 2>/dev/null; then
    ok "disabled: $unit"
  else
    warn "failed to disable $unit"
    _add_warning "systemd system unit failed to disable: $unit"
  fi

  sudo systemctl daemon-reload 2>/dev/null || true
}

# =============================================================================
# SYMLINK HELPERS (HOME tree)
# =============================================================================

# _dest_is_src <dest> <src>
#   True when dest already resolves to src itself. A hand-made dir
#   symlink inside a link_tree'd destination (the live
#   ~/.pi/agent/extensions/lib, 2026-12-29) makes every link_tree dest
#   path resolve straight back into the repo: without this check
#   link_file's identical-content branch rm'd the tracked source file
#   and left a symlink pointing at its own path, which pi's next start
#   read as a broken extension. Linking a path onto itself is never a
#   change -- it is always destruction.
_dest_is_src() {
  local dest_real src_real
  dest_real="$(realpath -e -- "$1" 2>/dev/null)" || dest_real=""
  src_real="$(realpath -e -- "$2" 2>/dev/null)" || src_real=""
  [[ -n "$dest_real" && "$dest_real" == "$src_real" ]]
}

# _resolve_conflict <dest> <src>
#   Backup-only conflict resolution before linking src -> dest.
#   Returns 0 to proceed with linking, 1 to skip (already correct).
_resolve_conflict() {
  local dest="$1"
  local src="$2"

  # A dest that IS the source (dest resolves through parent dir
  # symlinks back to src) is already as linked as it can get -- and
  # the branches below would destroy the tracked file to "link" it.
  if _dest_is_src "$dest" "$src"; then
    return 1
  fi

  # Already a symlink?
  if [[ -L "$dest" ]]; then
    if [[ "$(readlink "$dest")" == "$src" ]]; then
      return 1  # already correctly linked
    fi
    rm -f "$dest"  # wrong target -- replace
  fi

  # Nothing at dest -- proceed
  [[ -e "$dest" ]] || [[ -L "$dest" ]] || return 0

  # Real file with identical content -- silently replace with symlink
  if [[ -f "$dest" ]] && [[ ! -L "$dest" ]] && cmp -s "$src" "$dest"; then
    info "replacing identical file with symlink: ${dest/$HOME/\~}"
    rm -f "$dest"
    return 0
  fi

  # Conflict -- back up the existing file, then proceed
  local backup_dest="${dest}.bak"
  local counter=1
  while [[ -e "$backup_dest" ]]; do
    backup_dest="${dest}.bak.${counter}"
    counter=$((counter + 1))
  done
  info "backing up: ${dest/$HOME/\~} -> ${backup_dest/$HOME/\~}"
  mv "$dest" "$backup_dest"
  return 0
}

# link_file <src> <dest>
#   Symlink a single file into the HOME tree with backup-on-conflict.
link_file() {
  local src="$1"
  local dest="$2"
  if _resolve_conflict "$dest" "$src"; then
    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
  fi
}

# link_tree <src_root> <dest_root> [exclude_dirs...]
#   Symlink individual files from src_root into dest_root, preserving structure.
link_tree() {
  local src_root="$1"
  local dest_root="$2"
  shift 2
  local exclude_dirs=("$@")
  local src
  local find_args=(find "$src_root" -type f)
  for dir in "${exclude_dirs[@]}"; do
    find_args+=(-not -path "$src_root/$dir/*")
  done
  mkdir -p "$dest_root"
  while IFS= read -r src; do
    local rel="${src#"${src_root}/"}"
    link_file "$src" "$dest_root/$rel"
  done < <("${find_args[@]}")

  # Deleting a file from the repo used to leave its symlink behind forever, since
  # this function only ever walked the source. A stale link is not inert: quickshell
  # scans its whole config directory, so a link to a removed .qml breaks any tool
  # that globs the tree. Only links pointing INTO this source root are pruned, and
  # only when the target is gone -- real files, and links elsewhere, are not ours.
  local link target
  while IFS= read -r -d '' link; do
    target="$(readlink "$link")"
    case "$target" in
      "$src_root"/*) [[ -e "$target" ]] || rm -f "$link" ;;
    esac
  done < <(find "$dest_root" -type l -print0)
}

# link_dir <src> <dest>
#   Symlink an entire directory as a single unit.
link_dir() {
  local src="$1"
  local dest="$2"

  # A dest that IS the source would be backed up out of the repo and
  # replaced with a self-link -- the same trap _dest_is_src guards
  # link_file against, at dir scale.
  if _dest_is_src "$dest" "$src"; then
    return
  fi
  if [[ -L "$dest" ]]; then
    if [[ "$(readlink "$dest")" == "$src" ]]; then
      return
    fi
    rm -f "$dest"
  fi
  if [[ -e "$dest" ]] || [[ -L "$dest" ]]; then
    local bak="${dest}.bak.$(date +%s)"
    info "backing up: ${dest/$HOME/\~} -> ${bak/$HOME/\~}"
    mv "$dest" "$bak"
  fi
  mkdir -p "$(dirname "$dest")"
  ln -sfn "$src" "$dest"
  ok "linked dir: ${dest/$HOME/\~}"
}

# =============================================================================
# /etc DEPLOY HELPER
# =============================================================================

# deploy_etc_file <src> <dest> [mode]
#   Idempotently copy a file into /etc with sudo. If dest exists and differs,
#   back it up to <dest>.bak.<timestamp> first. Sets root:root and the given mode
#   (default 644). Skips silently when already up to date.
deploy_etc_file() {
  local src="$1"
  local dest="$2"
  local mode="${3:-644}"

  if [[ ! -f "$src" ]]; then
    warn "source missing, skipping: $src"
    return
  fi

  if [[ -f "$dest" ]] && sudo cmp -s "$src" "$dest" 2>/dev/null; then
    skip "$dest (already up to date)"
    return
  fi

  if [[ -f "$dest" ]]; then
    local bak="${dest}.bak.$(date +%s)"
    info "backing up $dest -> $bak"
    sudo cp "$dest" "$bak"
  fi

  sudo mkdir -p "$(dirname "$dest")"
  sudo cp "$src" "$dest"
  sudo chown root:root "$dest"
  sudo chmod "$mode" "$dest"
  ok "deployed: $dest"
}

# Remove an /etc file that an earlier run of a migration deployed.
# deploy_etc_file's inverse, for retiring /etc artifacts: the repo file is
# deleted too, otherwise the next run would just redeploy it. No backup is
# taken -- unlike a conflicting replacement, a retired file is dead config.
# Usage: remove_etc_file <path>
remove_etc_file() {
  local path="$1"

  if [[ ! -f "$path" && ! -L "$path" ]]; then
    skip "$path (absent)"
    return
  fi

  if sudo rm -f "$path" 2>/dev/null; then
    ok "removed: $path"
  else
    warn "failed to remove $path"
    _add_warning "failed to remove $path"
  fi
}

# =============================================================================
# SNAPSHOT HELPERS (called by migrate.sh)
# =============================================================================

# Parallel arrays pairing each snapper config with the "pre" snapshot number
# taken for it, so snapshot_post_migration can close the pair. Bash has no
# nested arrays, so two indexed arrays is the idiom.
_SNAP_CONFIGS=()
_SNAP_PRE_NUMBERS=()

# snapshot_pre_migration
#   Open a snapper pre/post pair around the whole migration run.
#
#   Why fatal when the root filesystem is not btrfs: migrations rewrite the
#   bootloader (000020), install kernels (000040) and edit the kernel cmdline
#   (000051). A run that breaks boot leaves no way back, and the per-file
#   <dest>.bak.N copies this repo makes cover neither /boot nor a kernel. Same
#   shape as preflight's disk-encryption checks -- enforce, with one env escape.
#
#   Why NOT fatal when snapper is merely absent or unconfigured:
#   000406-btrfs.sh is what installs and configures snapper, and it runs inside
#   the very loop this function guards. On a fresh machine the first run
#   therefore cannot snapshot -- and has nothing worth preserving. Later runs
#   do, and get one. The warning is still recorded so a box where 000406
#   actually failed does not look identical to a fresh one.
#
#   Override with DOTFILES_SKIP_SNAPSHOT=1.
snapshot_pre_migration() {
  section "Pre-Migration Snapshot"

  if [[ "${DOTFILES_SKIP_SNAPSHOT:-0}" == "1" ]]; then
    warn "DOTFILES_SKIP_SNAPSHOT=1 -- running with no restore point"
    _add_warning "migrations ran without a pre-migration snapshot (DOTFILES_SKIP_SNAPSHOT=1)"
    return 0
  fi

  local fstype
  fstype="$(findmnt -n -o FSTYPE / 2>/dev/null || true)"
  if [[ "$fstype" != "btrfs" ]]; then
    fail "root filesystem is ${fstype:-unknown}, not btrfs -- cannot snapshot."
    fail "migrations change the bootloader and kernel; refusing to run blind."
    fail "on an intentionally non-btrfs machine, re-run with:"
    fail "  DOTFILES_SKIP_SNAPSHOT=1 ./migrate.sh"
    exit 1
  fi
  ok "root filesystem is btrfs"

  if ! command -v snapper &>/dev/null; then
    warn "snapper not installed yet -- no snapshot (000406-btrfs.sh installs it)"
    _add_warning "no pre-migration snapshot: snapper not installed (expected on a first run)"
    return 0
  fi

  local sha
  sha="$(git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"

  local cfg number
  for cfg in root home; do
    if [[ ! -f "/etc/snapper/configs/$cfg" ]]; then
      skip "snapper config '$cfg' not created yet"
      continue
    fi
    number="$(sudo snapper -c "$cfg" create --type pre \
      --cleanup-algorithm number --print-number \
      --description "pre-migrate $sha" 2>/dev/null || true)"
    if [[ "$number" =~ ^[0-9]+$ ]]; then
      _SNAP_CONFIGS+=("$cfg")
      _SNAP_PRE_NUMBERS+=("$number")
      ok "pre snapshot #$number ($cfg)"
    else
      warn "failed to create pre snapshot for '$cfg'"
      _add_warning "snapper pre snapshot failed for config '$cfg'"
    fi
  done

  if (( ${#_SNAP_CONFIGS[@]} == 0 )); then
    warn "no snapshot taken -- snapper is installed but has no usable config"
    _add_warning "no pre-migration snapshot: no snapper config found (run 000406-btrfs.sh)"
  fi

  return 0
}

# snapshot_post_migration
#   Close each pair opened by snapshot_pre_migration.
#
#   Never fatal, and never returns non-zero: migrate.sh runs under `set -e`, so
#   a failure here would skip print_summary and hide the run's own results. The
#   run has already happened by this point, so a missing post snapshot costs the
#   status/undochange diff and nothing more.
snapshot_post_migration() {
  (( ${#_SNAP_CONFIGS[@]} > 0 )) || return 0

  section "Post-Migration Snapshot"

  local sha
  sha="$(git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"

  local i cfg pre post
  for i in "${!_SNAP_CONFIGS[@]}"; do
    cfg="${_SNAP_CONFIGS[$i]}"
    pre="${_SNAP_PRE_NUMBERS[$i]}"
    post="$(sudo snapper -c "$cfg" create --type post --pre-number "$pre" \
      --cleanup-algorithm number --print-number \
      --description "post-migrate $sha" 2>/dev/null || true)"
    if [[ "$post" =~ ^[0-9]+$ ]]; then
      ok "post snapshot #$post ($cfg)"
      info "review: sudo snapper -c $cfg status ${pre}..${post}"
      info "revert: sudo snapper -c $cfg undochange ${pre}..${post}"
    else
      warn "failed to create post snapshot for '$cfg' (pre #$pre left unpaired)"
      _add_warning "snapper post snapshot failed for config '$cfg'; pre #$pre has no pair"
    fi
  done

  return 0
}

# =============================================================================
# PREFLIGHT & SUMMARY (called by migrate.sh)
# =============================================================================

preflight() {
  section "Preflight Checks"

  if [[ $EUID -eq 0 ]]; then
    fail "Do not run as root. Run as your normal user (sudo is called internally)."
    exit 1
  fi
  ok "not running as root"

  # sudo is a hard prerequisite: it is used from the very first migration
  # (000001-system-update). It is intentionally NOT installed by a migration --
  # on a truly fresh Arch install `base`/`base-devel` do not include it, so we
  # fail here with a clear instruction instead of dying mid-run later.
  if command -v sudo &>/dev/null; then
    ok "sudo available"
  else
    fail "sudo is not installed -- migrations use it from the first step."
    fail "install it first:  pacman -S sudo"
    exit 1
  fi

  # Authenticate sudo ONCE up front (caches the timestamp for ~15 min). Without
  # this, the first migration's `sudo pacman -Syu` prompts mid-run and, if the
  # user cancels with Ctrl+C, the timestamp is never cached -- so every later
  # migration re-prompts and the non-fatal loop turns a single cancel into a
  # spam of password prompts. If this fails or is cancelled, abort the whole
  # run here with a clear message rather than failing 131 times.
  if ! sudo -v 2>/dev/null; then
    fail "sudo authentication failed or was cancelled -- cannot proceed."
    fail "Re-run migrate.sh and enter your password at the prompt."
    exit 1
  fi
  ok "sudo authenticated (cached for this run)"

  if [[ -f /etc/os-release ]]; then
    . /etc/os-release
    case "${ID:-}" in
      arch | manjaro | endeavouros)
        ok "distro: $NAME"
        ;;
      *)
        fail "unsupported distro: ${NAME:-unknown} -- Arch Linux required"
        exit 1
        ;;
    esac
  else
    fail "cannot detect distro (/etc/os-release not found)"
    exit 1
  fi

  if ping -c1 -W2 archlinux.org &>/dev/null; then
    ok "internet connectivity"
  else
    fail "no internet connection -- required for package installation"
    exit 1
  fi

  # ---------------------------------------------------------------------------
  # Initialize git submodules (sources/*). A plain `git clone` of the dotfiles
  # repo does NOT populate submodule working trees, so the migrations that
  # consume them (000108 99-plugin, 000305 lazymusic, 000540 lazycsv) would
  # find empty directories. This --init --recursive is a fast no-op when
  # submodules are already checked out at the recorded SHA; --depth 1 keeps
  # the clone cost down. Non-fatal:
  # a failure is recorded as a warning so the rest of the run continues and
  # the affected migration reports its own missing-source warning.
  # ---------------------------------------------------------------------------
  if [[ -f "$REPO_ROOT/.gitmodules" ]]; then
    if git -C "$REPO_ROOT" submodule update --init --recursive --depth 1 2>/dev/null; then
      _submods=$(git -C "$REPO_ROOT" config -f "$REPO_ROOT/.gitmodules" --name-only --get-regexp 'path' 2>/dev/null | wc -l)
      ok "git submodules initialized (${_submods} source tree(s): sources/*)"
    else
      warn "git submodule init failed -- building from source may be skipped"
      _add_warning "git submodule init failed; some sources/* migrations may skip their build"
    fi
  else
    skip "git submodules (no .gitmodules present)"
  fi

  # ---------------------------------------------------------------------------
  # Disk encryption checks (enforced). Silent encryption-setup failure is
  # otherwise undetectable: archinstall can pull in cryptsetup and write a
  # crypttab template yet never actually create the LUKS container, leaving an
  # unencrypted system that boots with no passphrase prompt. Three independent
  # signals are checked -- all must pass on a properly encrypted install. See
  # the README "Fresh install (archinstall)" section for the setup that
  # satisfies these.
  #
  # Override with DOTFILES_ALLOW_UNENCRYPTED=1 to skip (for intentionally
  # unencrypted systems -- discouraged for a laptop).
  # ---------------------------------------------------------------------------
  if [[ "${DOTFILES_ALLOW_UNENCRYPTED:-0}" == "1" ]]; then
    warn "DOTFILES_ALLOW_UNENCRYPTED=1 -- skipping disk encryption checks"
    _add_warning "running without disk encryption (DOTFILES_ALLOW_UNENCRYPTED=1)"
  else
    _enc_fail=0

    # 1. Kernel cmdline must reference cryptdevice= (tells the initramfs to
    #    unlock a LUKS device for root). /proc/cmdline is world-readable.
    if grep -q 'cryptdevice=' /proc/cmdline 2>/dev/null; then
      ok "kernel cmdline has cryptdevice= (encrypted root)"
    else
      fail "no cryptdevice= in /proc/cmdline -- root is not configured for LUKS"
      _enc_fail=1
    fi

    # 2. A LUKS container must physically exist (lsblk reports crypto_LUKS).
    if lsblk -o FSTYPE -n 2>/dev/null | grep -q 'crypto_LUKS'; then
      ok "LUKS container detected by lsblk"
    else
      fail "no crypto_LUKS device found by lsblk -- disk is not encrypted"
      _enc_fail=1
    fi

    # 3. mkinitcpio must carry the encrypt hook (initramfs can prompt + unlock).
    if grep -E '^HOOKS=' /etc/mkinitcpio.conf 2>/dev/null | grep -qw 'encrypt'; then
      ok "mkinitcpio has encrypt hook"
    else
      fail "mkinitcpio.conf HOOKS lacks 'encrypt' -- initramfs cannot unlock LUKS"
      _enc_fail=1
    fi

    if (( _enc_fail != 0 )); then
      echo ""
      fail "disk encryption checks FAILED -- the root filesystem is not encrypted."
      fail "See the README 'Fresh install (archinstall)' section for the setup,"
      fail "or, if you intentionally run without encryption, re-run with:"
      fail "  DOTFILES_ALLOW_UNENCRYPTED=1 ./migrate.sh"
      exit 1
    fi
  fi
}

print_summary() {
  local mode="${1:-migrate}"
  echo ""
  echo -e "${BOLD}${CYAN}==========================================${NC}"
  echo -e "${BOLD}${CYAN}  Summary${NC}"
  echo -e "${BOLD}${CYAN}==========================================${NC}"

  if [[ ${#WARNINGS[@]} -gt 0 ]]; then
    echo ""
    echo -e "  ${YELLOW}Warnings (${#WARNINGS[@]}):${NC}"
    for w in "${WARNINGS[@]}"; do
      warn "$w"
    done
  fi

  if [[ ${#ERRORS[@]} -gt 0 ]]; then
    echo ""
    echo -e "  ${RED}Errors (${#ERRORS[@]}):${NC}"
    for e in "${ERRORS[@]}"; do
      fail "$e"
    done
    echo ""
    if [[ "$mode" == "secrets" ]]; then
      echo -e "  ${RED}Secrets setup completed with errors -- see above.${NC}"
    else
      echo -e "  ${RED}Migrations completed with errors -- see above.${NC}"
    fi
    exit 1
  fi

  echo ""
  if [[ "$mode" == "secrets" ]]; then
    echo -e "  ${GREEN}[+] Secrets & sync setup complete!${NC}"
  else
    echo -e "  ${GREEN}[+] Migrations complete!${NC}"
    echo -e "  ${DIM}Next: reboot into Hyprland, then run ./setup.sh${NC}"
  fi
  echo ""
}
