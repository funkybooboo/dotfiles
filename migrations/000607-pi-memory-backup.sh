# 000607-pi-memory-backup.sh -- pi-agent memory store NAS backup
# Installs: -- (nothing; the NAS automount is 000525's)
# Links:    ~/.config/systemd/user/pi-memory-sync.{service,timer},
#           ~/.local/bin/sync-pi-memory
# Enables:  pi-memory-sync.timer (user)
# Why:      ~/.pi/agent/memory.json is ~500 distilled facts accumulated over
#           months of agent sessions and is otherwise unbacked machine-local
#           state. sync-pi-memory pushes a one-way dated snapshot (newest 30
#           kept) to /mnt/truenas/nate/PiAgent once a day. Deliberately NOT
#           the shared sync-to-nas lib: that one is a bidirectional mirror
#           with --delete + seed semantics; an irreplaceable single file
#           must be backed up strictly one-way, never pulled back, never
#           deleted by mirror logic.
# Note:     The NAS side of the chain is snapshot/B2 territory -- if the
#           'nate' dataset is not in the TrueNAS cloud-sync leaf set, adding
#           /mnt/truenas/nate/PiAgent to a snapshot task is the operator's
#           call on the NAS itself (out of this machine's scope).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "pi-agent memory backup"

link_file "$DOTFILES_HOME/.config/systemd/user/pi-memory-sync.service" \
  "$HOME/.config/systemd/user/pi-memory-sync.service"
link_file "$DOTFILES_HOME/.config/systemd/user/pi-memory-sync.timer" \
  "$HOME/.config/systemd/user/pi-memory-sync.timer"
link_file "$DOTFILES_HOME/.local/bin/sync-pi-memory" \
  "$HOME/.local/bin/sync-pi-memory"

enable_user_service "pi-memory-sync.timer"
