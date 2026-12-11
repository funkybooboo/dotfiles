# 000604-mason-venv-rebuild.sh -- self-heal Mason venv packages after python churn
# Installs:        nothing (repairs ~/.local/share/nvim/mason state)
# Links:          --
# Enables:        --
# GPG verifies:   no (local state repair, not a download)
# sha256 verifies: no (state, not content)
#
# WHY THIS MIGRATION EXISTS: Mason's pip packages (debugpy, clang-format,
# sqlfluff, sqlfmt, yamllint, ...) install into venvs created from whatever
# `python3` resolves to on PATH -- on this fleet that is mise's
# python/latest symlink. When mise upgrades/prunes that version, every Mason
# venv built against the old interpreter dies: the venv's bin/python resolves
# to an interpreter whose site-packages path (lib/python3.X/site-packages)
# no longer matches, so `import debugpy` fails and the DAP adapter exits 1
# ("command .../debugpy/venv/bin/python of adapter `python` exited with 1").
# Observed 2026-12-10: mise pruned 3.14.7 (venvs pointed at it), nvim DAP
# and clang-format both dead.
#
# The repair is Mason's own installer (it knows each recipe): remove the
# broken package dirs + their dangling bin/ symlinks, then a HEADLESS nvim
# runs :MasonInstall and waits until no install is active. The wait is not
# cosmetic: quitting nvim mid-install aborts it, and mason v2 re-attempts all
# missing ensure_installed packages on EVERY nvim startup, so a killed install
# just becomes the next session's churn. The embedded Lua poll is the correct
# oracle (get_all_packages + is_installing + dir-on-disk), not registry
# is_installed() alone, which reports true before files land.
#
# Idempotent: detects breakage by comparing each venv/pyvenv.cfg version
# (major.minor) against the interpreter the venv actually runs; a clean run
# is a silent no-op. Non-python Mason packages are ignored.
#
# Standalone test: run twice; the second run must be a silent no-op.
# Break test: hand-edit one pyvenv.cfg version field, re-run; it must
# rebuild that package and restore its bin/ links.

# shellcheck source=_common.sh
[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

MASON_DIR="${HOME}/.local/share/nvim/mason"
PKGS_DIR="${MASON_DIR}/packages"
BIN_DIR="${MASON_DIR}/bin"

# No nvim/mason state on this machine -> nothing to do.
if [[ ! -d "${PKGS_DIR}" ]] || ! command -v nvim >/dev/null 2>&1; then
  ok "mason venv check: no mason state or no nvim; nothing to do"
  exit 0
fi

# _major_minor <python-cmd> -- print "major.minor" or fail.
_major_minor() {
  "$1" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' \
    2>/dev/null | tail -n1
}

# Collect every package whose venv is broken: the venv interpreter fails to
# run, or its major.minor disagrees with pyvenv.cfg (site-packages moved).
broken=()
for cfg in "${PKGS_DIR}"/*/venv/pyvenv.cfg; do
  [[ -f "${cfg}" ]] || continue
  pkg_dir="$(dirname "$(dirname "${cfg}")")"
  pkg="$(basename "${pkg_dir}")"
  want="$(sed -n 's/^version *= *//p' "${cfg}" | cut -d. -f1-2)"
  got="$(_major_minor "${pkg_dir}/venv/bin/python")"
  if [[ -z "${got}" || "${got}" != "${want}" ]]; then
    broken+=("${pkg}")
  fi
done

if [[ ${#broken[@]} -eq 0 ]]; then
  ok "mason venvs healthy; nothing to do"
  exit 0
fi

info "mason venvs broken (interpreter churn): ${broken[*]}"

# Remove the broken package dirs and their dangling bin/ symlinks
# (mason's linker refuses to re-link over an existing symlink entry).
for pkg in "${broken[@]}"; do
  rm -rf "${PKGS_DIR}/${pkg}"
  if [[ -d "${BIN_DIR}" ]]; then
    for link in "${BIN_DIR}"/*; do
      [[ -L "${link}" ]] || continue
      case "$(readlink "${link}")" in
        "../packages/${pkg}"/*)
          [[ -e "${link}" ]] || rm -f "${link}"
          ;;
      esac
    done
  fi
done

# Headless reinstall: waits until no mason install is active, then quits
# cleanly so nothing is aborted mid-flight.
rebuild_lua="$(mktemp --suffix=.lua)"
cat >"${rebuild_lua}" <<'EOF_LUA'
local names = vim.env.MASON_REBUILD_NAMES and vim.split(vim.env.MASON_REBUILD_NAMES, ",", { plain = true }) or {}
local r = require("mason-registry")
require("mason.api.command")
vim.schedule(function()
  if #names > 0 then
    vim.cmd("MasonInstall " .. table.concat(names, " "))
  end
  local base = vim.fn.stdpath("data") .. "/mason/packages/"
  local done = vim.wait(840000, function()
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
  local failed = {}
  for _, p in ipairs(r.get_all_packages()) do
    if p:is_installing() then
      table.insert(failed, p.name)
    end
  end
  print("MASONREBUILT ok=" .. tostring(done) .. " active=[" .. table.concat(failed, ",") .. "]")
  vim.cmd("qa!")
end)
EOF_LUA

export MASON_REBUILD_NAMES="$(IFS=,; echo "${broken[*]}")"
out="$(nvim --headless -c "luafile ${rebuild_lua}" 2>&1)"
rm -f "${rebuild_lua}"

if grep -q "MASONREBUILT ok=true active=\[\]" <<<"${out}"; then
  ok "mason venvs rebuilt: ${broken[*]}"
else
  _add_warning "mason venv rebuild incomplete for: ${broken[*]} -- nvim output: ${out}"
  exit 0
fi

# Post-verify: every repaired venv must now agree with its pyvenv.cfg.
still_broken=()
for pkg in "${broken[@]}"; do
  cfg="${PKGS_DIR}/${pkg}/venv/pyvenv.cfg"
  [[ -f "${cfg}" ]] || { still_broken+=("${pkg}"); continue; }
  want="$(sed -n 's/^version *= *//p' "${cfg}" | cut -d. -f1-2)"
  got="$(_major_minor "${PKGS_DIR}/${pkg}/venv/bin/python")"
  if [[ -z "${got}" || "${got}" != "${want}" ]]; then
    still_broken+=("${pkg}")
  fi
done
if [[ ${#still_broken[@]} -gt 0 ]]; then
  _add_warning "mason venvs still broken after rebuild: ${still_broken[*]}"
else
  ok "all mason venvs verified against current python"
fi
