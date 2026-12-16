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
# FIXED 2026-12-15 (the stuck-migrate incident): the old wait had NO failure
# detector -- a silently-dead install (erlang-ls in headless: the recipe dies
# ~20s in, with no mason.log entry, no notify output, no package dir; probed
# with trace logging + full output capture -- the failure is invisible on
# every channel headless offers) left the loop polling a condition that could
# never become true, burning the full 30-minute timeout in silence. The
# operator Ctrl+C'd two whole migrate runs at that wall. The wait now prints a
# heartbeat every ~10s (elapsed / present / installing), BAILS after 60s of
# dead air (nothing installing + package still missing = the attempt died),
# hard-caps at 10 minutes for a genuine build, and streams its output live
# (tee) instead of capturing it. erlang-ls itself retries visibly in the
# EDITOR (:Mason shows the live error there) -- by design, that is where its
# failure is diagnosable; headless cannot see it.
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
    mason_out="$(mktemp)"
    cat >"${install_lua}" <<'EOF_LUA'
-- 000240 mason install wait (fixed 2026-12-15): heartbeat + failure
-- detection. The nvim spec's ensure_install ALREADY auto-fired the
-- install at startup (mason v2 retries missing packages every start);
-- issuing MasonInstall again is harmless (it asserts "already
-- installing" internally, and covers a spec that did not auto-fire).
local names = vim.split(vim.env.MASON_TOOLCHAIN_NAMES, ",", { plain = true })
local r = require("mason-registry")
require("mason.api.command")
local function out(s) vim.api.nvim_out_write(s .. "\n") end
vim.schedule(function()
  vim.cmd("MasonInstall " .. table.concat(names, " "))
  local base = vim.fn.stdpath("data") .. "/mason/packages/"
  local t0 = os.time()
  local idle = 0
  vim.wait(600000, function()
    local installing = 0
    for _, p in ipairs(r.get_all_packages()) do
      if p:is_installing() then installing = installing + 1 end
    end
    if installing > 0 then idle = 0 else idle = idle + 2 end
    local present = 0
    for _, n in ipairs(names) do
      if vim.fn.isdirectory(base .. n) == 1 then present = present + 1 end
    end
    if present == #names then return true end
    -- dead-air bail: nothing installing AND the package still missing
    -- 60s past startup means the attempt died; waiting cannot help
    if idle >= 60 and os.time() - t0 >= 60 then return true end
    if (os.time() - t0) % 10 < 2 then
      out(("mason: %4ds elapsed, %d/%d present, %d installing")
        :format(os.time() - t0, present, #names, installing))
    end
    return false
  end, 2000)
  local still = {}
  for _, p in ipairs(r.get_all_packages()) do
    if p:is_installing() then table.insert(still, p.name) end
  end
  local present = 0
  for _, n in ipairs(names) do
    if vim.fn.isdirectory(base .. n) == 1 then present = present + 1 end
  end
  out("MASONTL ok=" .. tostring(present == #names)
    .. " active=[" .. table.concat(still, ",") .. "]")
  vim.cmd("qa!")
end)
EOF_LUA
    export MASON_TOOLCHAIN_NAMES="$(IFS=,; echo "${missing[*]}")"
    # Stream the wait live (tee) instead of capturing silently: a blind
    # multi-minute wait is indistinguishable from a hang. timeout 660 is
    # the belt-and-braces outer cap (the lua caps itself at 600s).
    timeout 660 nvim --headless -c "luafile ${install_lua}" 2>&1 | tee "${mason_out}"
    rm -f "${install_lua}"
    if grep -q "MASONTL ok=true" "${mason_out}"; then
      ok "mason packages installed: ${missing[*]}"
    else
      _add_warning "mason LSP packages not converged: ${missing[*]} -- they retry visibly at every nvim startup (run :Mason in the editor to see the live error; headless cannot surface it)"
    fi
    rm -f "${mason_out}"
  else
    _add_warning "nvim not on PATH; mason will install ${missing[*]} at next nvim startup"
  fi
fi
