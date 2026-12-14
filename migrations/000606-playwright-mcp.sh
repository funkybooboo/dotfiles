# 000606-playwright-mcp.sh -- playwright MCP extension mode: Chrome Web Store
#   enablement for ungoogled-chromium (chromium-web-store, latest-tracking)
#   + the extension-token dir
# Installs:        -- (nothing: `npx -y @playwright/mcp@latest` fetches the
#                  server on first use; node comes from mise)
# Links:           -- (config is tracked files: root/home/.pi/agent/mcp.json +
#                  skills/linkedin-profile/ replicate via 000206's link_tree;
#                  the two chromium flags are tracked-file edits in
#                  root/home/.config/chromium-flags.conf, linked by 000309)
# Enables:         --
# Note:            The automation browser is ungoogled-chromium (000309),
#                  which cannot use the Chrome Web Store by design (CWS is a
#                  Google web service). The playwright MCP --extension flow
#                  needs the CWS-distributed "Playwright Extension", so this
#                  latest-tracks NeverDecaf's chromium-web-store extension
#                  (the standard ungoogled CWS enabler) and unpacks it into
#                  ~/.local/share/chromium-extensions/chromium-web-store,
#                  where the tracked chromium-flags.conf loads it via
#                  --load-extension (still honored by non-branded Chromium
#                  builds -- only branded Chrome removed it, v137; verified
#                  live on this build 2026-12-14: its service worker appears
#                  in the CDP target list) together with
#                  --extension-mime-request-handling=always-prompt-for-install
#                  (an ungoogled switch; without it CWS installs refuse).
#                  LATEST-TRACKING (000307 pattern): every run asks the GitHub
#                  API for the newest release and re-extracts when it differs
#                  from the installed manifest.json version. API unreachable
#                  -> warn + skip, the installed copy stays.
#                  MANUAL REMAINDER (browser-side, never declarative):
#                    1. chromium -> CWS -> "Playwright Extension" -> Add to
#                       Chrome (works once chromium-web-store is loaded)
#                    2. sign in to LinkedIn once
#                    3. optional: copy PLAYWRIGHT_MCP_EXTENSION_TOKEN from the
#                       extension's Manage-clients page into
#                       ~/.config/playwright-mcp/extension-token (chmod 600,
#                       a secret -- NEVER in git), then add
#                       "PLAYWRIGHT_MCP_EXTENSION_TOKEN": "!cat ~/.config/playwright-mcp/extension-token"
#                       to the playwright entry in the tracked mcp.json.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "playwright MCP (chromium-web-store for ungoogled-chromium)"

# --- 1. extension-token dir ---------------------------------------------------
# The token file itself is the operator's secret; the migration only owns the
# directory with sane perms so the file never lands world-readable by default.
mkdir -p "$HOME/.config/playwright-mcp"
chmod 700 "$HOME/.config/playwright-mcp"
ok "token dir ~/.config/playwright-mcp (0700)"

# --- 2. resolve the latest chromium-web-store release (GitHub API) ------------
if ! command -v unzip &>/dev/null; then
  warn "unzip missing -- run 000218-unzip first"
  _add_warning "chromium-web-store: skipped, unzip unavailable"
  return 0 2>/dev/null || exit 0
fi

# Capture the JSON to a temp file FIRST: piping curl straight into grep races
# under pipefail (grep -m closes early -> curl gets SIGPIPE). Same fix as the
# librewolf/GE-Proton roll-forward blocks.
CWS_API="https://api.github.com/repos/NeverDecaf/chromium-web-store/releases/latest"
_json="$(mktemp)"
if ! curl -fsSL --connect-timeout 15 "$CWS_API" -o "$_json" 2>/dev/null; then
  warn "could not reach the GitHub release API (offline?) -- skipping"
  _add_warning "chromium-web-store: latest-release fetch failed (skipped)"
  rm -f "$_json"
  return 0 2>/dev/null || exit 0
fi
# Split on commas first: every "k":"v" pair lands on its own line in both
# the pretty-printed and compact payload shapes (000307's trick). The sed
# tolerates the optional space after the colon: GitHub serves pretty-printed
# JSON, codeberg compact.
CWS_TAG="$(tr ',' '\n' <"$_json" | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1)"
CWS_URL="$(tr ',' '\n' <"$_json" | sed -n 's/.*"browser_download_url": *"\([^"]*Chromium\.Web\.Store\.crx\)".*/\1/p' | head -1)"
rm -f "$_json"
if [[ -z "$CWS_TAG" || -z "$CWS_URL" ]]; then
  warn "release payload had no usable tag/asset -- skipping"
  _add_warning "chromium-web-store: latest-release payload unparsable (skipped)"
  return 0 2>/dev/null || exit 0
fi
CWS_VER="${CWS_TAG#v}"

EXT_ROOT="$HOME/.local/share/chromium-extensions"
EXT_DIR="$EXT_ROOT/chromium-web-store"
DL_DIR="$HOME/.cache/dotfiles-downloads"

# --- 3. skip when already at latest -------------------------------------------
INSTALLED_VER=""
if [[ -f "$EXT_DIR/manifest.json" ]]; then
  INSTALLED_VER="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$EXT_DIR/manifest.json" | head -1)"
fi
if [[ "$INSTALLED_VER" == "$CWS_VER" ]]; then
  skip "chromium-web-store $CWS_VER already installed"
  return 0 2>/dev/null || exit 0
fi

# --- 4. download the crx, verify the CRX3 magic, unpack -----------------------
mkdir -p "$DL_DIR" "$EXT_ROOT"
CWS_CRX="$DL_DIR/Chromium.Web.Store.crx"
if ! curl -fsSL --connect-timeout 15 "$CWS_URL" -o "$CWS_CRX"; then
  warn "crx download failed -- keeping the installed copy"
  _add_warning "chromium-web-store: crx download failed"
  return 0 2>/dev/null || exit 0
fi
if [[ "$(head -c4 "$CWS_CRX")" != "Cr24" ]]; then
  warn "downloaded asset is not a CRX (magic mismatch) -- skipping"
  _add_warning "chromium-web-store: crx magic mismatch"
  return 0 2>/dev/null || exit 0
fi
# CRX3 layout: "Cr24" + u32 version + u32 header-length + header + zip body.
# od -tu4 reads native-endian, which is the CRX's little-endian on this
# x86_64 fleet. tail -c +N is 1-indexed, so the zip body starts at byte
# 12 + header_len + 1.
_hlen="$(od -An -tu4 -j8 -N4 "$CWS_CRX" | tr -d ' ')"
if [[ ! "$_hlen" =~ ^[0-9]+$ ]]; then
  warn "crx header length unparsable -- skipping"
  _add_warning "chromium-web-store: crx header unparsable"
  return 0 2>/dev/null || exit 0
fi
_tmp="$(mktemp -d)"
if ! tail -c +"$((13 + _hlen))" "$CWS_CRX" > "$_tmp/ext.zip" \
   || ! unzip -q "$_tmp/ext.zip" -d "$_tmp/ext"; then
  warn "crx unpack failed -- skipping"
  _add_warning "chromium-web-store: crx unpack failed"
  rm -rf "$_tmp"
  return 0 2>/dev/null || exit 0
fi
# Sanity: the unpacked tree must be the extension itself. The manifest's name
# is i18n-templated (__MSG_extension_Name__), so key on the service worker
# the live test saw registered as
# chrome-extension://ocaahdebbfolfmndjeplogmgcagdmblk/scripts/background.js.
if [[ ! -f "$_tmp/ext/manifest.json" || ! -f "$_tmp/ext/scripts/background.js" ]]; then
  warn "unpacked tree does not look like chromium-web-store -- skipping"
  _add_warning "chromium-web-store: unpacked tree failed sanity check"
  rm -rf "$_tmp"
  return 0 2>/dev/null || exit 0
fi

# --- 5. swap in (backup-only conflict, .bak.N) --------------------------------
if [[ -d "$EXT_DIR" ]]; then
  _n=1
  while [[ -e "${EXT_DIR}.bak.${_n}" ]]; do _n=$((_n + 1)); done
  mv "$EXT_DIR" "${EXT_DIR}.bak.${_n}"
fi
mv "$_tmp/ext" "$EXT_DIR"
rm -rf "$_tmp"
ok "chromium-web-store ${CWS_VER} -> ${EXT_DIR} (loaded by chromium-flags.conf)"
