# 000307-librewolf.sh -- LibreWolf from upstream binary release (codeberg bsys6)
# Installs:        librewolf (prebuilt binary tarball from codeberg releases)
# Installs to:     /opt/librewolf  (binary tree extracted here, owned by root)
# Links:           /usr/local/bin/librewolf -> /opt/librewolf/librewolf
#                  ~/.local/share/applications/librewolf.desktop (written file)
# Enables:         --
# GPG verifies:    yes (LibreWolf Maintainers <gpg@librewolf.net>,
#                  primary 662E3CDD6FE329002D0CA5BB40339DD82B12EF16)
# sha256 verifies: yes (against upstream-published .sha256sum sidecar)
#
# Source: codeberg.org/librewolf/bsys6 releases (bsys6 release download
#         URLs 303-redirect to dl.librewolf.net, LibreWolf's own CDN; the
#         Gitea API also publishes dl.librewolf.net asset URLs directly).
#         Assets per release:
#           librewolf-<ver>-linux-x86_64-package.tar.xz        (~100 MB)
#           librewolf-<ver>-linux-x86_64-package.tar.xz.sha256sum
#           librewolf-<ver>-linux-x86_64-package.tar.xz.sig    (GPG detached)
#
# Policy: this is TIER 2 (upstream release asset) per the install-priority
#         policy. NO AUR, NO makepkg, NO nix. The tarball is the same Firefox
#         build that the AUR `librewolf-bin` package repacks; we fetch + verify
#         it directly from upstream's signed release instead. Install prefix is
#         /opt/librewolf (matches Mozilla's own /opt convention + the AUR
#         layout (/usr/lib/librewolf) so librewolf behaves identically).
#
# LATEST-TRACKING (2026-11-27, was a pinned 153.0-3): every migrate run asks
#         the Gitea API for the newest bsys6 release and installs it when it
#         differs from /opt/librewolf/application.ini -- the GE-Proton
#         roll-forward pattern (000578), so the browser advances with the
#         rest of the stack instead of sitting months stale on security
#         fixes (153 vs upstream 161 when this changed). Installed == latest
#         -> skip; API unreachable -> warn + skip (never touches the install);
#         a resolved tag OLDER than installed (upstream yank) still installs,
#         trusting upstream's latest as the truth. Profiles land in the
#         per-user home dir, so the /opt swap never touches profiles.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "librewolf (codeberg release)"

# --- resolve the latest upstream release (Gitea API) --------------------------
# Capture the JSON to a temp file FIRST: piping curl straight into grep races
# under pipefail (grep -m closes early -> curl gets SIGPIPE). Same fix as the
# GE-Proton + gcx roll-forward blocks.
LW_REPO_API="https://codeberg.org/api/v1/repos/librewolf/bsys6/releases?limit=1"
_json="$(mktemp)"
if ! curl -fsSL --connect-timeout 15 "$LW_REPO_API" -o "$_json" 2>/dev/null; then
  warn "could not reach the bsys6 release API (offline?) -- skipping"
  _add_warning "librewolf: latest-release fetch failed (skipped)"
  rm -f "$_json"
  return 0 2>/dev/null || exit 0
fi
# The API may serve the payload pretty-printed or compact; splitting on
# commas first puts every "tag_name":"..." pair on its own line in both
# shapes (a version tag never contains a comma). Fails closed on surprises.
LW_VERSION="$(tr ',' '\n' <"$_json" | sed -n 's/.*"tag_name":"\([^"]*\)".*/\1/p' | head -1)"
rm -f "$_json"
if [[ -z "$LW_VERSION" ]]; then
  warn "latest-release payload had no tag_name -- skipping"
  _add_warning "librewolf: latest-release payload unparsable (skipped)"
  return 0 2>/dev/null || exit 0
fi
LW_REL="https://codeberg.org/librewolf/bsys6/releases/download/${LW_VERSION}"
LW_ARCH="x86_64"   # only x86_64 profiled here (workstation). arm64 exists upstream.

# LibreWolf release signing key (GPG). Imported once into the user keyring so
# `gpg --verify` works. Primary fingerprint from librewolf.net/docs. The key
# gained NEW signing SUBKEYS in 2026-04 (EDDSA 0x915585A1C36690B1 et al) --
# a stale copy of the primary without those subkeys fails --verify with
# "No public key", so the import helper refreshes even when already present.
LW_GPG_KEY="662E3CDD6FE329002D0CA5BB40339DD82B12EF16"
LW_GPG_KEYSERVER="hkps://keys.openpgp.org"

LW_PREFIX="/opt/librewolf"
LW_BIN_SYMLINK="/usr/local/bin/librewolf"
LW_DESKTOP="$HOME/.local/share/applications/librewolf.desktop"
DL_DIR="$HOME/.cache/dotfiles-downloads"

# --- sanity: this migration runs as a sudo-capable user (preflight enforces)
#     but we still need sudo for /opt + /usr/local/bin writes. ----

# --- helper: import the release signing key (idempotent, non-fatal) ----------
# Best-effort: modern gpg auto-retrieves the key during --verify, so an import
# failure here does NOT block verification -- the verify step reports for real.
# Always (re-)fetches from the keyserver: `recv-keys` on an already-imported
# key UPDATES it, picking up new signing subkeys (see the 2026-04 rotation
# note above) instead of trusting a possibly-stale local copy.
_lw_import_key() {
  local ks
  if ! gpg --list-keys "$LW_GPG_KEY" >/dev/null 2>&1; then
    info "importing LibreWolf release GPG key ${LW_GPG_KEY:0:16}..."
  fi
  for ks in "$LW_GPG_KEYSERVER" hkps://keyserver.ubuntu.com; do
    if gpg --keyserver "$ks" --recv-keys "$LW_GPG_KEY" >/dev/null 2>&1; then
      ok "LibreWolf GPG key present and refreshed (via $ks)"
      return 0
    fi
  done
  # Not fatal: gpg auto-key-retrieve may fetch it at verify time; the verify
  # step reports for real.
  warn "could not refresh LibreWolf GPG key -- verify step will report"
  _add_warning "librewolf GPG key refresh failed (network); the verify step's result governs -- informational unless verify also fails"
  return 0
}

# --- helper: fetch + sha256-verify + GPG-verify a release asset --------------
#   args: <filename>  -> sets $_DL (path), $_SHA_OK, $_GPG_OK
_lw_fetch_verify() {
  local fname="$1"
  local url="${LW_REL}/${fname}"
  _DL="$DL_DIR/${fname}"
  mkdir -p "$DL_DIR"
  if [[ -f "$_DL" ]]; then
    skip "cached ${fname}"
  else
    info "downloading ${fname}"
    if ! run_cmd_retry 3 5 curl -fL --connect-timeout 30 -A 'Mozilla/5.0' -o "$_DL" "$url"; then
      warn "download failed: ${url}"
      _add_warning "librewolf: download failed for ${fname}"
      _SHA_OK=false; _GPG_OK=false; return 1
    fi
  fi

  # sha256 against the upstream .sha256sum sidecar (authoritative)
  local sha_file="${_DL}.sha256sum"
  if ! curl -fsSL --connect-timeout 15 -A 'Mozilla/5.0' -o "$sha_file" "${LW_REL}/${fname}.sha256sum" 2>/dev/null; then
    warn "could not fetch .sha256sum sidecar for ${fname}"
    _add_warning "librewolf: missing sha256sum sidecar for ${fname}"
    _SHA_OK=false
  else
    local up my
    up="$(awk '{print $1}' "$sha_file")"
    my="$(sha256sum "$_DL" | awk '{print $1}')"
    if [[ -n "$up" && "$up" == "$my" ]]; then
      ok "sha256 verified: ${fname}"
      _SHA_OK=true
    else
      warn "sha256 MISMATCH for ${fname}: expected ${up} got ${my}"
      _add_warning "librewolf: sha256 mismatch for ${fname} (upstream changed?)"
      _SHA_OK=false
    fi
  fi

  # GPG detached signature (.sig sidecar)
  local sig_file="${_DL}.sig"
  if ! curl -fsSL --connect-timeout 15 -A 'Mozilla/5.0' -o "$sig_file" "${LW_REL}/${fname}.sig" 2>/dev/null; then
    warn "could not fetch .sig sidecar for ${fname} (GPG skip)"
    _add_warning "librewolf: missing .sig for ${fname}"
    _GPG_OK=false
  else
    if gpg --verify "$sig_file" "$_DL" >/tmp/lw_gpg.out 2>&1; then
      ok "GPG verified: ${fname}"
      _GPG_OK=true
    else
      warn "GPG verify FAILED for ${fname}:"
      sed 's/^/    /' /tmp/lw_gpg.out 2>/dev/null | head -5 >&2
      _add_warning "librewolf: GPG verify failed for ${fname}"
      _GPG_OK=false
    fi
    rm -f /tmp/lw_gpg.out
  fi
}

# --- helper: install an extracted tree to /opt/librewolf ---------------------
#   arg: <src_dir containing librewolf/>  ->  result at $LW_PREFIX
_lw_install_tree() {
  local src_pkg="$1"   # path to a dir containing a top-level librewolf/
  if [[ ! -d "$src_pkg/librewolf" ]]; then
    warn "tarball did not extract a librewolf/ dir"
    _add_warning "librewolf: tarball layout unexpected (no librewolf/ dir)"
    return 1
  fi
  info "installing to ${LW_PREFIX} (sudo)"
  sudo rm -rf "${LW_PREFIX}.new" 2>/dev/null || true
  if ! sudo cp -a "$src_pkg/librewolf" "${LW_PREFIX}.new"; then
    warn "failed to stage ${LW_PREFIX}.new"
    _add_warning "librewolf: staging copy failed"
    return 1
  fi
  sudo chown -R root:root "${LW_PREFIX}.new"
  # Ensure world-readable so the /usr/local/bin symlink is traversable for
  # non-root users. Harmless when upstream already ships 0755 (librewolf does).
  sudo chmod -R a+rX "${LW_PREFIX}.new"
  # Atomic-ish swap: rename old aside, move new in, remove old.
  sudo rm -rf "${LW_PREFIX}.old" 2>/dev/null || true
  if [[ -d "$LW_PREFIX" ]]; then
    sudo mv "$LW_PREFIX" "${LW_PREFIX}.old"
  fi
  sudo mv "${LW_PREFIX}.new" "$LW_PREFIX"
  sudo rm -rf "${LW_PREFIX}.old" 2>/dev/null || true
  ok "installed -> ${LW_PREFIX}"
}

# --- helper: write /usr/local/bin/librewolf symlink + .desktop ---------------
_lw_register() {
  sudo mkdir -p "$(dirname "$LW_BIN_SYMLINK")"
  sudo ln -sfn "$LW_PREFIX/librewolf" "$LW_BIN_SYMLINK"
  ok "symlink ${LW_BIN_SYMLINK} -> ${LW_PREFIX}/librewolf"
  mkdir -p "$(dirname "$LW_DESKTOP")"
  cat > "$LW_DESKTOP" <<EOF
[Desktop Entry]
Version=1.0
Name=LibreWolf
GenericName=Web Browser
Comment=LibreWolf is a custom Firefox build focused on privacy + freedom.
Exec=librewolf %u
Icon=$LW_PREFIX/browser/chrome/icons/default/default128.png
Terminal=false
Type=Application
Categories=Network;WebBrowser;Security;
StartupWMClass=LibreWolf
StartupNotify=true
MimeType=text/html;text/xml;application/xhtml+xml;application/vnd.mozilla.xul+xml;x-scheme-handler/http;x-scheme-handler/https;
EOF
  ok "wrote ${LW_DESKTOP/$HOME/\~}"
}

# --- 1. already installed at the latest version? skip -------------------------
_lw_version() {
  if [[ -f "$LW_PREFIX/application.ini" ]]; then
    awk -F= '/^Version=/{print $2; exit}' "$LW_PREFIX/application.ini"
  fi
}

if [[ "$(_lw_version)" == "$LW_VERSION" ]]; then
  skip "librewolf ${LW_VERSION} (installed at ${LW_PREFIX})"
  _lw_register   # ensure launcher/symlink exist (idempotent)
  ok "librewolf (codeberg release)"
  return 0 2>/dev/null || exit 0
fi

# --- 2. import GPG key, fetch + verify tarball --------------------------------
_lw_import_key
_lw_fetch_verify "librewolf-${LW_VERSION}-linux-${LW_ARCH}-package.tar.xz"

if [[ "$_SHA_OK" != "true" ]]; then
  warn "refusing to install librewolf: sha256 not verified"
  ok "librewolf (skipped, verification failed)"
  return 0 2>/dev/null || exit 0
fi
if [[ "$_GPG_OK" != "true" ]]; then
  warn "GPG not verified -- installing with sha256-only (see warnings)"
fi

# --- 3. extract + install -----------------------------------------------------
tmp="$(mktemp -d)"
if tar xJf "$_DL" -C "$tmp" 2>/dev/null; then
  _lw_install_tree "$tmp"
  _lw_register
else
  warn "tar extract failed for $_DL"
  _add_error "librewolf: tar extract failed"
fi
rm -rf "$tmp" "$_DL" "${_DL}.sha256sum" "${_DL}.sig"

ok "librewolf (codeberg release)"