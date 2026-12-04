# 000603-librewolf-policies.sh -- LibreWolf policies.json with ensure-semantics
# Installs:        the curated distribution/policies.json (AI controls
#                  blocked, telemetry dead, HTTPS-only, EME off, local
#                  network access on -- the operator's 2026-11-24 curation)
# Installs to:     /opt/librewolf/distribution/policies.json
# Enables:         --
# GPG verifies:    no (config content, not a download)
# sha256 verifies: yes (desired state pinned; rewrite on any drift)
#
# WHY THIS MIGRATION EXISTS: the curated policies.json lived only on the
# live machine (untracked, root-owned). 000307's roll helper swaps the
# WHOLE /opt/librewolf tree (mv -> .old, rm -rf .old), so every browser
# roll DESTROYS it and LibreWolf reverts to its defaults. This migration
# runs after 000307 lexicographically in the same migrate.sh pass, so the
# posture is rewritten immediately after any roll that nukes it --
# ensure-semantics, self-healing, idempotent by content hash.
#
# The file is root-owned under /opt: this migration uses sudo exactly
# like 000307 does (migrate.sh is an operator-run script).
#
# Standalone test: run twice; the second run must be a silent no-op.
# Drift test: modify the file, re-run; it must restore the pinned content.

# shellcheck source=_common.sh
[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

LW_PREFIX="/opt/librewolf"
POLICIES="${LW_PREFIX}/distribution/policies.json"
DEST_DIR="${LW_PREFIX}/distribution"

_want_sha256="f69006bd2584f461680f2899a6afd3937b91a2c6722cefd7062b1be63de312b2"

# the desired content, pinned byte-for-byte (the operator's curation)
want_file="$(mktemp)"
cat >"$want_file" <<'EOF_POLICIES'
{
    "__COMMENT__ More Information": "https://github.com/mozilla/policy-templates/blob/master/README.md",
    "policies": {
        "AIControls": {
            "Translations": {
                "Value": "available"
            },
            "PDFAltText": {
                "Value": "blocked"
            },
            "SmartTabGroups": {
                "Value": "blocked"
            },
            "LinkPreviewKeyPoints": {
                "Value": "blocked"
            },
            "SidebarChatbot": {
                "Value": "blocked"
            },
            "SmartWindow": {
                "Value": "blocked"
            },
            "SpeechRecognition": {
                "Value": "blocked"
            }
        },
        "AppUpdateURL": "https://localhost",
        "ContentAnalysis": {
            "Enabled": false,
            "InterceptionPoints": {
                "Clipboard": { "Enabled": false },
                "ClipboardCopy": { "Enabled": false },
                "Download": { "Enabled": false },
                "DragAndDrop": { "Enabled": false },
                "FileUpload": { "Enabled": false },
                "Print": { "Enabled": false }
            }
        },
        "DisableAppUpdate": true,
        "DisableDefaultBrowserAgent": true,
        "DisableFeedbackCommands": true,
        "DisableFirefoxStudies": true,
        "DisableRemoteImprovements": true,
        "DisableSetDesktopBackground": false,
        "DisableTelemetry": true,
        "DontCheckDefaultBrowser": true,
        "WebsiteFilter": {
            "Block": [
                "https://localhost/*"
            ],
            "Exceptions": [
                "https://localhost/*"
            ]
        },
        "EncryptedMediaExtensions": {
            "Enabled": false
        },
        "ExtensionSettings": {
            "*": {
                "blocked_install_message": "LibreWolf does not allow installing Language Packs.",
                "installation_mode": "allowed",
                "allowed_types": ["dictionary", "extension", "sitepermission", "theme"]
            },
            "uBlock0@raymondhill.net": {
                "install_url": "https://addons.mozilla.org/firefox/downloads/latest/uBlock0@raymondhill.net/latest.xpi",
                "installation_mode": "normal_installed",
                "private_browsing": true
            }
        },
        "FirefoxHome": {
            "Weather": false,
            "TopSites": false,
            "SponsoredTopSites": false,
            "Highlights": false,
            "Stories": false,
            "SponsoredStories": false
        },
        "FirefoxSuggest": {
            "WebSuggestions": false,
            "SponsoredSuggestions": false,
            "ImproveSuggest": false
        },
        "HttpsOnlyMode": "enabled",
        "LocalNetworkAccess": {
            "Enabled": true,
            "BlockTrackers": true,
            "EnablePrompting": true
        },
        "NoDefaultBookmarks": true,
        "OverridePostUpdatePage": "",
        "SkipTermsOfUse": true,
        "SupportMenu": {
            "Title": "LibreWolf Issue Tracker",
            "URL": "https://librewolf.dev/librewolf/issues"
        },
        "UserMessaging": {
            "UrlbarInterventions": false,
            "SkipOnboarding": true,
            "MoreFromMozilla": false,
            "FirefoxLabs": false
        }
    }
}
EOF_POLICIES

_got_sha256="$(sudo sha256sum "$POLICIES" 2>/dev/null | awk '{print $1}')"

if [ "$_got_sha256" = "$_want_sha256" ]; then
  ok "policies.json already at the pinned curation"
  rm -f "$want_file"
  exit 0
fi

info "installing the curated policies.json (sudo)"
sudo mkdir -p "$DEST_DIR"
sudo install -m 0644 "$want_file" "$POLICIES"
rm -f "$want_file"

_got_sha256="$(sudo sha256sum "$POLICIES" 2>/dev/null | awk '{print $1}')"
if [ "$_got_sha256" = "$_want_sha256" ]; then
  ok "policies.json installed (or drifted copy restored)"
else
  _add_error "policies.json sha256 mismatch after install"
fi
