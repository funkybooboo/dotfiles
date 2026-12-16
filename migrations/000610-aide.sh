# 000610-aide.sh -- AIDE file integrity baseline (fleet lockdown block)
# Installs: aide via the NIX tier (Arch dropped aide to AUR-only, and AUR
#            is excluded by policy -- same path ungoogled-chromium took;
#            nixpkgs carries 0.19.5)
# Deploys: /etc/aide.conf,
#          /etc/systemd/system/aide-check.{service,timer},
#          /etc/systemd/system/aide-alert.service
# Enables: aide-check.timer
# Baseline: taken HERE, after 000608/000609 deployed their configs, so
#           the new policy files are IN the baseline instead of the
#           first night's diff. Never regenerated on re-runs -- the
#           operator reviews diffs; regeneration is a deliberate act
#           (sudo aide --init + mv, run by hand after an upgrade pass).
# Note: the binary is the operator's nix profile package, but the check
#       runs as a ROOT system unit via the absolute profile path --
#       only root can read /boot and /root, so a user unit cannot
#       baseline the whole set.
# Note: the alert leg curls the ntfy topic; opensnitch rule
#       008-allow-ntfy-alerts permits exactly that host+port for curl,
#       so the alert survives the deny default.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "aide (file integrity)"

install_nix .#aide

AIDE_BIN="/home/nate/.nix-profile/bin/aide"

sudo mkdir -p /var/lib/aide

deploy_etc_file "$DOTFILES_ROOT_ETC/aide.conf" "/etc/aide.conf" 644
deploy_etc_file "$DOTFILES_ROOT_ETC/systemd/system/aide-check.service" \
  "/etc/systemd/system/aide-check.service" 644
deploy_etc_file "$DOTFILES_ROOT_ETC/systemd/system/aide-check.timer" \
  "/etc/systemd/system/aide-check.timer" 644
deploy_etc_file "$DOTFILES_ROOT_ETC/systemd/system/aide-alert.service" \
  "/etc/systemd/system/aide-alert.service" 644

# Baseline once. A re-run with the db present must never clobber the
# working baseline.
if sudo test -f /var/lib/aide/aide.db; then
  skip "aide baseline (already present)"
else
  if sudo sh -c "$AIDE_BIN --init"; then
    sudo mv /var/lib/aide/aide.db.new /var/lib/aide/aide.db
    ok "aide baseline created (/var/lib/aide/aide.db)"
  else
    warn "aide --init failed -- timer not enabled; check /etc/aide.conf"
    _add_warning "aide baseline failed; aide-check.timer not enabled"
  fi
fi

# Arm the timer only when a baseline exists -- an armed timer with no db
# would alert a false failure every night.
if sudo test -f /var/lib/aide/aide.db; then
  enable_system_service "aide-check.timer"
fi
