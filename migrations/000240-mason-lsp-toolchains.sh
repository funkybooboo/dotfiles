# 000240-mason-lsp-toolchains.sh -- system toolchains for Mason's erlang/ocaml/ruby LSPs
# Installs:        erlang rebar3 opam ocaml ruby (pacman, extra repo)
#                  + opam bootstrap (init + default ocaml-system switch, no sudo)
#                  + mason packages erlang-ls ocaml-lsp rubocop ruby-lsp
# Links:          --
# Enables:        --
# GPG verifies:   no (repo packages; opam/gem bootstrap is local state)
# sha256 verifies: no
#
# WHY THIS MIGRATION EXISTS: the nvim specs (erlang.lua, ocaml.lua, ruby.lua)
# ensure_install the mason packages erlang-ls, ocaml-lsp, rubocop, ruby-lsp,
# but their recipes need system toolchains that were never installed:
#   - erlang-ls  builds via `rebar3 escriptize` (needs erlang + rebar3 on PATH)
#   - ocaml-lsp  is `pkg:opam/ocaml-lsp-server`; mason runs a bare
#                 `opam install --destdir=. --yes`, which ASSUMES an already
#                 initialized opam root with a default switch
#   - ruby-lsp, rubocop are `pkg:gem/...` (needs ruby/gem on PATH)
# Every nvim startup re-attempted all four and failed (mason v2 retries all
# missing ensure_installed packages at every startup), logging four errors per
# session since the language specs landed. Operator call 2026-12-11: install
# the toolchains, do not drop the ensure_installed entries.
#
# The opam switch is created from the SYSTEM compiler (ocaml-system) so no
# compiler build happens; fallback is opam's own base-compiler download+build
# if the system switch fails. The mason install step reuses the wait-loop
# pattern from 000604: quitting nvim mid-install aborts it, and mason v2
# re-attempts at every startup, so we poll until no install is active.
#
# Idempotent: install_pacman is install-missing; the opam bootstrap checks
# for an existing root/switch; the mason step checks package dirs first.
#
# Standalone test: run twice; the second run must be a silent no-op.
# NOTE: install_pacman uses sudo -- run standalone as the operator, or via
# migrate.sh (which preflights sudo).

# shellcheck source=_common.sh
[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "mason LSP toolchains (erlang/ocaml/ruby)"

install_pacman erlang rebar3 opam ocaml ruby

# --- opam bootstrap (no sudo): init + default switch ----------------------
if ! command -v opam >/dev/null 2>&1; then
  _add_warning "opam not on PATH after install; skip bootstrap and retry migrate"
else
  if [[ ! -f "${HOME}/.opam/config" ]]; then
    info "opam: initializing root"
    # The hardened kernel may refuse bwrap's user namespaces; fall back.
    opam init --bare -y >/dev/null 2>&1 ||
      opam init --bare -y --disable-sandboxing >/dev/null 2>&1 ||
      _add_warning "opam init failed; run: opam init --bare -y"
  fi
  if [[ -f "${HOME}/.opam/config" ]] &&
    ! opam switch list --short 2>/dev/null | grep -q .; then
    info "opam: creating default switch (system compiler)"
    opam switch create default ocaml-system -y >/dev/null 2>&1 ||
      opam switch create default -y >/dev/null 2>&1 ||
      _add_warning "opam switch create failed; run: opam switch create default"
  fi
  if opam switch list --short 2>/dev/null | grep -q .; then
    ok "opam root + default switch present"
  else
    _add_warning "opam has no switch; ocaml-lsp mason install will fail"
  fi
fi

# --- mason packages: install via headless nvim that WAITS ------------------
MASON_PKGS="${HOME}/.local/share/nvim/mason/packages"
missing=()
blocked=()
for pkg in erlang-ls ocaml-lsp rubocop ruby-lsp; do
  # Only attempt a package whose toolchain is actually present -- a recipe
  # without its toolchain fails fast, never lands, and the wait loop below
  # would then poll until timeout for a dir that cannot appear.
  case "${pkg}" in
    erlang-ls) [[ -n "$(command -v rebar3)" ]] || { blocked+=("${pkg}"); continue; } ;;
    ocaml-lsp) opam switch list --short 2>/dev/null | grep -q . || { blocked+=("${pkg}"); continue; } ;;
    rubocop | ruby-lsp) [[ -n "$(command -v gem)" ]] || { blocked+=("${pkg}"); continue; } ;;
  esac
  [[ -d "${MASON_PKGS}/${pkg}" ]] || missing+=("${pkg}")
done

if [[ ${#blocked[@]} -gt 0 ]]; then
  _add_warning "mason LSP packages skipped, toolchain absent: ${blocked[*]} (they retry at every nvim startup until fixed)"
fi

if [[ ${#missing[@]} -eq 0 && ${#blocked[@]} -eq 0 ]]; then
  ok "mason LSP packages installed: erlang-ls ocaml-lsp rubocop ruby-lsp"
elif [[ ${#missing[@]} -gt 0 ]]; then
  info "mason packages missing: ${missing[*]}"
  if command -v nvim >/dev/null 2>&1; then
    install_lua="$(mktemp --suffix=.lua)"
    cat >"${install_lua}" <<'EOF_LUA'
local names = vim.env.MASON_TOOLCHAIN_NAMES and vim.split(vim.env.MASON_TOOLCHAIN_NAMES, ",", { plain = true }) or {}
local r = require("mason-registry")
require("mason.api.command")
vim.schedule(function()
  if #names > 0 then
    vim.cmd("MasonInstall " .. table.concat(names, " "))
  end
  local base = vim.fn.stdpath("data") .. "/mason/packages/"
  local done = vim.wait(1800000, function()
    for _, p in ipairs(r.get_all_packages()) do
      if p:is_installing() then
        return false
      end
    end
    for _, n in ipairs(names) do
      if vim.fn.isdirectory(base .. n) ~= 1 then
        return false
      end
    end
    return true
  end, 2000)
  local still = {}
  for _, p in ipairs(r.get_all_packages()) do
    if p:is_installing() then
      table.insert(still, p.name)
    end
  end
  print("MASONTL ok=" .. tostring(done) .. " active=[" .. table.concat(still, ",") .. "]")
  vim.cmd("qa!")
end)
EOF_LUA
    export MASON_TOOLCHAIN_NAMES="$(IFS=,; echo "${missing[*]}")"
    out="$(nvim --headless -c "luafile ${install_lua}" 2>&1)"
    rm -f "${install_lua}"
    if grep -q "MASONTL ok=true active=\[\]" <<<"${out}"; then
      ok "mason packages installed: ${missing[*]}"
    else
      _add_warning "mason LSP packages not converged: erlang-ls/ocaml-lsp/rubocop/ruby-lsp missing toolchains or installs failed; nvim output: ${out}"
    fi
  else
    _add_warning "nvim not on PATH; mason will install ${missing[*]} at next nvim startup"
  fi
fi
