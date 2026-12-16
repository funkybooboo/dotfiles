# 000615-erlang-ls-build.sh -- build erlang_ls for mason, on the OTP it was made for
# Installs: -- (nothing into the profile; the build tool rides nix shell)
# Builds:   erlang_ls 1.1.0 (mason's pinned version) with beam27's rebar3
# Places:   ~/.local/share/nvim/mason/packages/erlang-ls/bin/erlang_ls
#           + the mason/bin/erlang_ls symlink (mason's own layout)
# Enables:  --
# Note: THE ROOT CAUSE (found 2026-12-15 after the editor finally showed
#       the failing recipe): mason's erlang-ls pins tag 1.1.0, whose dep
#       tree (katana_code 2.1.1, redbug, ...) predates OTP 29's hard
#       deprecations -- `case catch ...`, float-pattern semantics, and
#       friends -- so EVERY mason install attempt died mid-build on the
#       operator's OTP 29.1.3, in the editor and headless alike.
#       Whack-a-mole suppression was abandoned after four flags when a
#       SEMANTIC (unsuppressible) float-pattern error surfaced.
#       THE FIX: build with OTP 27 -- the toolchain the release was made
#       for -- via nixpkgs' beam27Packages.rebar3 (PINNED through the
#       flake's rebar3_beam27 attr), then the built escript RUNS on the
#       system OTP 29 (BEAM forward-compat, verified live: usage output
#       under the system escript).
# Note: mason sees the package directory and stops retrying
#       (ensure_install checks dir presence), so the editor error and
#       the migrate warning both clear. Mason's own :MasonInstall
#       retries would OVERWRITE this with a broken build -- do not
#       click install on erlang-ls in the UI; this migration owns it.
#       If a future mason-registry version bumps erlang-ls past OTP-29
#       compatibility, delete the package dir and let mason take over
#       again.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "erlang-ls (built for mason, on OTP 27)"

MASON_PKGS="${HOME}/.local/share/nvim/mason/packages"
NIX_BIN="/nix/var/nix/profiles/default/bin/nix"
DOTFILES_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -d "${MASON_PKGS}/erlang-ls" ]]; then
  skip "mason erlang-ls (package dir present -- mason accepts it)"
  exit 0
fi

if ! command -v git >/dev/null 2>&1; then
  warn "git missing -- cannot build erlang-ls"
  _add_warning "erlang-ls build skipped: git not available"
  exit 0
fi
if [[ ! -x "$NIX_BIN" ]]; then
  warn "nix missing -- cannot build erlang-ls on OTP 27"
  _add_warning "erlang-ls build skipped: nix not available (run the nix migration first)"
  exit 0
fi

_build_dir="$(mktemp -d)"

info "cloning erlang_ls 1.1.0 (mason's pinned version)"
if ! git clone --depth 1 --branch 1.1.0 https://github.com/erlang-ls/erlang_ls \
     "${_build_dir}/erlang_ls" >/dev/null 2>&1; then
  warn "clone failed (network?) -- not built, mason keeps its own retry path"
  _add_warning "erlang-ls build skipped: clone failed"
  rm -rf "${_build_dir}"
  exit 0
fi

info "building with the pinned beam27 rebar3 (OTP 27 toolchain)"
if ! (cd "${_build_dir}/erlang_ls" && \
      "$NIX_BIN" shell "${DOTFILES_ROOT}#rebar3_beam27" -c sh -c 'rebar3 escriptize' \
      >/dev/null 2>&1); then
  warn "escriptize failed -- not placed; mason keeps its own retry path"
  _add_warning "erlang-ls build failed at rebar3 escriptize"
  rm -rf "${_build_dir}"
  exit 0
fi

_escript="${_build_dir}/erlang_ls/_build/default/bin/erlang_ls"
if [[ ! -f "${_escript}" ]]; then
  warn "build produced no escript -- not placed"
  _add_warning "erlang-ls build: escript missing after escriptize"
  rm -rf "${_build_dir}"
  exit 0
fi

# Place in mason's own layout: package dir + bin symlink. Dir presence
# is what mason's ensure_install checks -- presence means no retries.
mkdir -p "${MASON_PKGS}/erlang-ls/bin" "${HOME}/.local/share/nvim/mason/bin"
cp "${_escript}" "${MASON_PKGS}/erlang-ls/bin/erlang_ls"
chmod 755 "${MASON_PKGS}/erlang-ls/bin/erlang_ls"
ln -sfn "../packages/erlang-ls/bin/erlang_ls" \
       "${HOME}/.local/share/nvim/mason/bin/erlang_ls"
rm -rf "${_build_dir}"

# The runtime proof: the escript answers under the SYSTEM OTP.
if escript "${MASON_PKGS}/erlang-ls/bin/erlang_ls" -v >/dev/null 2>&1 \
   || escript "${MASON_PKGS}/erlang-ls/bin/erlang_ls" -h >/dev/null 2>&1; then
  ok "erlang-ls 1.1.0 built (OTP 27) and running under system OTP $(erl -noshell -eval 'io:format("~s", [erlang:system_info(otp_release)]), halt().' 2>/dev/null)"
else
  warn "escript placed but did not answer under the system OTP -- verify in the editor"
  _add_warning "erlang-ls placed in mason layout but the runtime probe failed"
fi
