# 000616-nvim-rollforward.sh -- nvim's own roll-forward legs (plugins + treesitter parsers + mason registry)
# Installs: --
# Links:    ~/.config/nvim/lazy-lock.json, ~/.config/nvim/lazyvim.json
# Removes:  the live link of lua/plugins/disable-news-alert.lua (the tracked
#           spec itself was deleted -- LazyVim's news alerts RE-ENABLED, the
#           operator's call 2026-12-15: updates must announce their breaking
#           changes, and news.txt is that channel)
# Enables:  --
# Note: THE FOUR-LAYER UPDATE MODEL. nvim's binary rides pacman (000600's
#       system leg), the config rides git -- and the two INTERNAL layers had
#       NO update path: plugins (lazy.nvim, pinned by lazy-lock.json) and the
#       mason tool registry. This migration is their roll-forward, and it
#       runs on EVERY migrate run (the house's everything-floats-forward
#       philosophy, the operator's call 2026-12-15).
# Note: THE LOCKFILE IS NOW VERSIONED. lazy-lock.json + lazyvim.json are
#       tracked real files, live ones symlinked. Before linking, a REAL
#       live file's content is ADOPTED into the tracked tree when it
#       differs -- lazy may have rewritten the lock as a real file
#       (temp-then-rename writers replace symlinks, the herdr lesson),
#       and a blind relink would silently revert plugin updates.
# Note: HEADLESS IS THE DOCUMENTED PATH: "+Lazy! sync" (the ! = no
#       interaction) and ":MasonUpdate" (synchronous in headless by
#       mason's own design, their PR #1347). Output is STREAMED, not
#       captured (the 000240 blind-wait lesson), both legs capped and
#       non-fatal.
# Note: PARSERS RIDE THE QUERIES. lazy sync moves nvim-treesitter's
#       QUERIES; the compiled PARSER BINARIES are pinned per-revision
#       in its parsers.lua and lazy never touches them, so a
#       roll-forward leaves queries against a grammar the on-disk
#       parser cannot produce. Observed live 2026-12-31: every noice
#       cmdline render (: :w :q) died on "Impossible pattern
#       (command_name)" after the 2026-12-28 run left 39/39 parsers
#       at September revisions. install.update() is REVISION-FILTERED
#       -- a no-op when current, so it rides every run -- and its
#       Task:wait() makes the update synchronous in headless (the
#       :TSUpdate command does NOT wait; +qa would race it).
# Note: ERLANG-LS IS SAFE HERE: Lazy sync never touches mason's packages
#       and MasonUpdate only refreshes the REGISTRY -- the 000615
#       migration-owned build stands. The standing rule remains: never
#       click install on erlang-ls in mason's UI.
# Note: after a run that moved plugin pins, the lockfile diff IS the
#       changelog -- commit it as migrate housekeeping (the flake.lock
#       pattern), and the next editor session's news alert carries the
#       breaking-change notes.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "nvim roll-forward (plugins + mason registry)"

# 0. The removed news-muter spec: sweep the live link if it dangles.
_news_link="$HOME/.config/nvim/lua/plugins/disable-news-alert.lua"
if [[ -L "${_news_link}" && ! -e "${_news_link}" ]]; then
  rm -f "${_news_link}"
  ok "removed the dead news-alert spec link (LazyVim news re-enabled)"
fi

# 1. Version the nvim state files: adopt live content when fresher, then link.
for _state in lazy-lock.json lazyvim.json; do
  _tracked="$DOTFILES_HOME/.config/nvim/${_state}"
  _live="$HOME/.config/nvim/${_state}"
  if [[ -f "${_live}" && ! -L "${_live}" ]] && ! cmp -s "${_live}" "${_tracked}"; then
    cp "${_live}" "${_tracked}"
    ok "adopted live ${_state} into the tracked tree (was fresher)"
  fi
  link_file "${_tracked}" "${_live}"
done

# 2. Plugins to latest, lockfile rewritten. Streamed, capped, non-fatal.
if command -v nvim >/dev/null 2>&1; then
  _lock_before=$(md5sum "$HOME/.config/nvim/lazy-lock.json" 2>/dev/null | cut -d' ' -f1)
  _nvim_log="$(mktemp)"

  # 2. Plugins to latest, lockfile rewritten. Output to a log (streamed
  #    after), and the EXIT CODE is nvim's own -- piping nvim into tail
  #    makes the pipeline's rc tail's, which once turned a hard command
  #    error into a false "[+] refreshed" (observed live 2026-12-15:
  #    E492 Not an editor command, yet the leg reported success).
  info "lazy sync (plugins to latest, lockfile rewrite)"
  timeout 600 nvim --headless '+Lazy! sync' +qa >"${_nvim_log}" 2>&1
  _sync_rc=$?
  tail -25 "${_nvim_log}" | sed 's/^/    /'
  if [[ ${_sync_rc} -eq 0 || ${_sync_rc} -eq 124 ]]; then
    _lock_after=$(md5sum "$HOME/.config/nvim/lazy-lock.json" 2>/dev/null | cut -d' ' -f1)
    if [[ "${_lock_before}" != "${_lock_after}" ]]; then
      ok "plugin pins moved (lockfile changed) -- diff and commit as housekeeping; news alerts carry the breaking changes"
    else
      skip "plugin pins unchanged (lockfile already current)"
    fi
  else
    warn "lazy sync exited ${_sync_rc} (non-fatal; plugins stay at the current pins)"
    _add_warning "nvim roll-forward: lazy sync exited ${_sync_rc}; plugin pins not moved"
  fi

  # 2b. Treesitter parsers to nvim-treesitter's pinned revisions.
  #     Lazy sync moved the queries; the parsers are compiled
  #     binaries pinned per-revision and must follow or the two drift
  #     apart (the noice cmdline breakage of 2026-12-31).
  info "treesitter parser roll-forward (parsers to pinned revisions)"
  timeout 600 nvim --headless '+Lazy! load nvim-treesitter' \
    "+lua local i=require('nvim-treesitter.install') local ok,err=pcall(function() i.update({},{summary=true}):wait() end) if ok then print('TS_PARSERS_ROLLED') else print('TS_UPDATE_FAILED', err) vim.cmd('cquit 1') end" \
    '+qa!' >"${_nvim_log}" 2>&1
  _ts_rc=$?
  tail -6 "${_nvim_log}" | sed 's/^/    /'
  if [[ ${_ts_rc} -eq 0 ]]; then
    ok "treesitter parsers rolled (revision-filtered, no-op when current)"
  else
    warn "parser roll-forward exited ${_ts_rc} (non-fatal; parsers stay as they are)"
    _add_warning "nvim roll-forward: treesitter parser update exited ${_ts_rc}"
  fi

  # 3. Mason tool registry refresh. THE LAZY-LOAD BOUNDARY: mason is a
  #    lazy-loaded plugin, so the :MasonUpdate COMMAND does not exist in
  #    a fresh headless instance (E492, observed live). The REGISTRY LUA
  #    API is load-safe: require("mason-registry") loads mason's core,
  #    .update(callback) fetches registries, and the callback quits.
  info "mason registry refresh (via the registry API, not the command)"
  cat >"${_nvim_log}.lua" <<'EOF_LUA'
local registry = require("mason-registry")
registry.refresh()
print("MASON_REGISTRY_REFRESHED count=" .. #registry.get_all_packages())
vim.cmd("qa!")
EOF_LUA
  timeout 300 nvim --headless -u NONE --noplugin -l "${_nvim_log}.lua" >"${_nvim_log}" 2>&1 ||   timeout 300 nvim --headless "+luafile ${_nvim_log}.lua" +qa >"${_nvim_log}" 2>&1
  _mason_rc=$?
  tail -6 "${_nvim_log}" | sed 's/^/    /'
  if grep -q "MASON_REGISTRY_REFRESHED" "${_nvim_log}" 2>/dev/null; then
    ok "mason registry refreshed (API confirmed, $(grep -o "count=[0-9]*" "${_nvim_log}" | tail -1 | cut -d= -f2) packages)"
  else
    warn "registry refresh did not confirm (exit ${_mason_rc}; non-fatal, stays current)"
    _add_warning "nvim roll-forward: mason registry refresh unconfirmed (exit ${_mason_rc})"
  fi
  rm -f "${_nvim_log}" "${_nvim_log}.lua"
else
  warn "nvim not on PATH -- plugin and registry legs skipped"
  _add_warning "nvim roll-forward skipped: nvim absent"
fi
