# Migrations

What migrate.sh and setup.sh each own, and how the migrations they run are organized.

## migrate.sh vs setup.sh

**`migrate.sh`** -- generic software install + upgrade. Knows nothing about
your repos, secrets, or containers. First run installs everything; re-running
upgrades all software to upstream-latest:

- `pacman -Syu` (system update)
- `nix profile upgrade --all` (nix packages)
- `mise upgrade` (language runtimes)
- `flatpak update` (flatpak apps)
- Proton Drive manifest roll-forward
- `000600` roll-forward: mise upgrade, nix profile upgrade --all, pi update,
  tldr cache refresh

**`setup.sh`** -- personal/environment management. Run after reboot (needs
browser + network). First run: Proton Pass login, Tailscale auth, NAS rsync
password, `secretmgr bootstrap`, SSH/GPG agent setup, GitHub SSH verification,
clone personal repos into `~/Projects`. Re-running: updates `~/Projects` repos,
syncs GitHub forks with upstream, rolls `sources/*` submodules forward and
rebuilds them, refreshes running Podman container images.

## Migrations

169 migrations grouped by concern. `ls migrations/` for the full list.

| Range | Concern |
|-------|---------|
| `000001`-`000083` | System, bootloader, kernels, nix, AppArmor, security (000040 hardened+LTS kernels; 000041 stock `linux` kernel as a gaming/Steam boot option -- the hardened LSM cmdline from 000051 breaks Steam's game<->client IPC pipe on this hardware, so the stock entry is added with a clean cmdline to replicate the omarchy environment; 000012 graphical-session-keeper -- a no-op BindsTo= oneshot that holds graphical-session.target up and sweeps retired user units, because the stock target is StopWhenUnneeded=yes + RefuseManualStart=yes and was held up only by hypr-wallpaper.service's BindsTo= side effect until quickshell retired it: the daemon-reload that landed while the deleted unit's enabled symlink still dangled stopped the whole graphical session mid-migrate, taking the terminal running migrate.sh with it; android device support has a dedicated migration set) |
| `000100`-`000109` | Shell & editors |
| `000200`-`000239` | Dev tools (one migration per package -- split from former 000210-cli-utilities grab-bag; 000231-texlive bundles the TeX Live scheme metapackages as one ecosystem; 000232-smb bundles gvfs-smb+smbclient+cifs-utils as one SMB ecosystem; 000233-exercism the exercism CLI for exercism.nvim; 000234-codecrafters the codecrafters CLI; 000235-yazi the terminal file manager; 000236-worktrunk the `wt` git-worktree CLI for parallel AI agents, incl. its fish shell integration so `wt switch` can cd; 000237-herdr the agent multiplexer that keeps coding-agent terminals running across detach and reconnect -- nix flake, since Arch has no official package and AUR is excluded by policy; on `$mod+CTRL+Return`, keymap is a tmux-parity port from omarchy (`C-Space` prefix, splits/tabs/workspaces matching tmux.conf), runs from a `herdr.service` user unit instead of being daemonized into the spawning terminal's cgroup, plus the `hdl`/`hdlm`/`hsl` fish layout builders; 000239-presenterm the terminal slideshow tool, tier 1 since extra carries the same 0.16.1 the work repo gets from nixpkgs) |
| `000240` | Mason LSP toolchains (erlang rebar3 opam ocaml ruby, pacman extra): the nvim language specs ensure_install the mason packages erlang-ls/ocaml-lsp/rubocop/ruby-lsp, but their recipes need system toolchains that were never installed -- erlang-ls builds via `rebar3 escriptize`, ocaml-lsp is pkg:opam (mason assumes an EXISTING opam root + default switch; the migration bootstraps ocaml-system so no compiler build, --disable-sandboxing fallback for the hardened kernel), ruby-lsp/rubocop are pkg:gem. Before this, mason v2 re-attempted all four at EVERY nvim startup and failed (4 errors per session); the migration also runs the headless :MasonInstall wait-loop (000604's pattern) so the packages land during migrate instead of churning |
| `000300`-`000329` | Desktop, Hyprland, browsers (firefox + ungoogled-chromium via pacman/nix respectively, brave via nix, librewolf + mullvad-browser via upstream release assets -- one migration per browser: 000303-firefox, 000309-ungoogled-chromium (nix since Arch's repos don't carry it [AUR-only, excluded], Flathub doesn't either, and upstream's portable-linux assets run weeks stale with no checksums; same upstream release as Arch's chromium, so the profile, binary name and WM class carried over unchanged; a ~/.local/bin/chromium wrapper restores the flags-file handling nixpkgs' wrapper lacks; 2026-12-14 a tracked ~/.local/share/applications/chromium-browser.desktop override pins Exec to the wrapper's absolute path -- the nix entry's bare Exec=chromium resolved against the Hyprland session PATH, where the nix profile bin precedes ~/.local/bin (env.lua only appends the latter), so launcher starts silently skipped the flags file entirely, found via 000606's CWS enablement not applying), 000313-brave, 000307-librewolf (latest-tracking since 2026-11-27: every run resolves the newest bsys6 release via the Gitea API and installs it when it differs from /opt/librewolf/application.ini -- the GE-Proton roll-forward pattern, replacing the old 153.0-3 pin that sat eight releases stale), 000308-mullvad-browser (latest-tracking: every run resolves the newest GitHub release and installs it when it differs from the installed application.ini -- the librewolf/GE-Proton roll-forward pattern); ladybird via a dev-driven from-source build, 000329 -- the alpha ships only apt/rpm/flatpak/dmg (nothing Arch can consume), flatpak was declined, and nix cannot host the fix-and-drive workflow even though nixpkgs' ladybird binary-cache-hits at our pin (dry-run verified; a sandboxed derivation rebuilt from scratch is the opposite of an incremental dev loop), so from source it remains, now the homelab pattern: the tree is operator-owned at ~/Projects/ladybird, migrations provide only deps + the ladybird-dev helper (which owns the build and its traps: the rust pin, the JOB_POOLS patch, vcpkg libs into ~/.local/lib, the 16/2 job caps), and the old fetch+reset+rebuild-on-migrate auto-roll was removed because resetting the tree discarded local fixes -- the browser is daily-driven from the dev tree (fix -> drive -> PR, fork synced by setup.sh 10a; installs into ~/.local, .desktop included, never /usr)), LibreWolf tracked settings + webapps (000326 links a tracked user.js into the active profile -- discovered from profiles.ini [Install*] Default=, since profile names are machine-random and the legacy [Profile*] Default=1 marker can disagree; 000327 renders taskbar-tab webapp launcher templates with @PROFILE_DIR@ resolved to the local profile), audio, icon theme (000321 papirus-icon-theme), Hyprland hyprlang->Lua config migration (000322), espanso text expander (000325 -- Wayland build via nix, since Arch has no official package and upstream ships only a Debian .deb; needs the input group + a uinput udev rule for its EVDEV backend); quickshell (000328 -- the whole shell in one QML config: bar, tray, tooltips, notifications, wallpaper, application launcher, clipboard picker, window switcher and the volume/brightness keys, replacing waybar, mako, hyprlauncher, hyprpaper and a dozen shell scripts. hypridle and hyprlock are deliberately kept -- they have no bar overlap, and hypridle is also the logind bridge that locks on suspend, which quickshell cannot be. The `root/home/.config/quickshell/` tree matches the work repo's apart from the wallpaper filename and the Network button's command (impala here, nmtui there -- the same NetworkManager daemon either way, 000402), so only the migration differs otherwise: pacman here, a source build there. Interrogate the running shell with `quickshell ipc call shell status`) |
| `000400`-`000420` | System services: power, bluetooth, network, ssh, firewall, btrfs, Vulkan drivers (000402 NetworkManager with iwd as the wifi backend, so impala (000562) manages wifi and saved /var/lib/iwd networks keep connecting; systemd-networkd and its deployed .network files are retired here; 000409, host 64-bit + 32-bit graphics stack: 64-bit for mpv/ffmpeg/GTK4/libplacebo, 32-bit required by pacman steam + Proton; enables [multilib], runs before 000510; 000411 earlyoom tuning -- after the stock args let earlyoom execute the whole user session in kill-waves under test-stack memory pressure (68/139/169 kills over 2026-11-04..06, each wave ending in a reboot), the session shell (bar, terminal, audio, portals, agents) is --avoid'ed, root-owned processes are --ignore-root-user'ed, and the previously untracked zram0 conf doubles 4G -> 8G) |
| `000500`-`000591` | Apps: VPN, Tailscale, Proton Pass, Proton Drive, NAS sync, games, lazycsv, Ollama, caligula, Minecraft, rpi-imager, Discord, HandBrake, gcx (Grafana CLI), Bottles (Wine/flatpak), OrcaSlicer (native-linux slicer, replaces Windows-only Creality Slicer), OpenSCAD (coded 3D CAD modeller, pairs with OrcaSlicer for design-then-slice), LocalSend (cross-platform AirDrop-alternative LAN file sharing, flatpak; the nix package core-dumps here -- its Flutter binary dlopens the system libEGL.so.1 inside a nix-glibc process, and the GL mismatch kills eglGetPlatformDisplayEXT at startup, so flathub's GL-sandboxed build is the tier that works; also allows inbound 53317/tcp+udp through UFW (000405) so receiving works), VS Code (Microsoft editor, nix flake), mupdf (lightweight PDF/XPS/EPUB viewer; ships mupdf.desktop so the pre-existing application/epub+zip default resolves), opencode (SST terminal AI coding agent, nix flake; free models available via OpenRouter free tier / Google AI Studio, no API key required), Heroic Games Launcher (Epic/GOG/Amazon game launcher, flatpak, downloads its own Wine-GE/Proton-GE runners), GE-Proton (GloriousEggroll's custom Proton build for the native pacman Steam; Tier 2 upstream release tarball, sha512-verified, extracted into ~/.steam/steam/compatibilitytools.d and rolled forward to upstream-latest on each run; older versions are kept so per-game tool pins keep working), gamescope (Valve's nested gaming micro-compositor from the Steam Deck; pacman; frame limiting, integer scaling, HDR; runs as a Wayland client window under Hyprland, e.g. `gamescope -f -W 1920 -H 1080 -- steam -tenfoot`), gamemode (Feral GameMode, pacman; gamemoderun wrapper in Steam launch options requests CPU/GPU perf modes for any game incl. Proton; D-Bus activated, no service; pairs with gamescope in launch options, install order 000579 -> 000580), steam launch options audit (000581: read-only per-migrate reminder listing installed games whose localconfig.vdf LaunchOptions are missing or lack the gamescope/gamemoderun wrapper, plus PROTON_LOG leftovers; Steam does not sync launch options between machines, so every run is the reminder), KiCad (electronic schematic and PCB design suite, pacman; kicad-library bundles the symbol/footprint/template libraries alongside, a separate package kicad does not depend on), Digital (hneemann's digital logic designer and circuit simulator, nix flake since Arch carries no package; pure Java/Swing so no nix-on-Arch GL mismatch; pairs with KiCad as design-then-lay-out for digital electronics), Xournal++ (handwriting/annotation app, pacman; pairs with the Wacom Intuos S tablet, whose runtime needs no package: the kernel hid-wacom driver + libinput expose it and the reboot into a current kernel is what actually brings it up -- a stale booted kernel whose module tree the linux-hardened upgrade deleted binds the tablet to hid-generic with no input node at all), Wacom tablet runtime (000586: python-evdev plus two repo-owned daemons started by autostart.lua -- hypr-tablet-follow maps the pen to the focused monitor by atomically rewriting the machine-local tablet.lua, which Hyprland's config file-watcher reloads, since the tablet output is static config; hypr-tablet-buttons reads ONLY the pad evdev node matched by name -- stylus and pad share one USB id, which is why keyd was rejected: it grabs by id and its docs call mouse support experimental -- and injects the ExpressKey macros undo/redo/save/eraser through uinput via the 000325 udev rule, since Hyprland 0.56.2 has no tablet-button binds and input-remapper is AUR-only; the 2026-11-27 ghostty crash extended it twice: the pad is now ALSO hidden from libinput by a deployed udev rule -- Wayland zwp_tablet_pad events are delivered by GTK4 to every session app built with each app's keyboard-focus surface, NULL in any unfocused app, and gdk_surface_handle_event derefs it unguarded, so one ExpressKey press segfaulted every unfocused GTK4 app incl. all ghostty terminals at once (GTK #8298, unfixed in 4.24.2; the rule is safe because no Wayland client ever consumed pad events usefully -- the daemon reads the raw evdev node, unaffected) -- and the focus guard became a per-app FOCUS_MAP: Xournal++ keeps undo/redo/save/eraser, LibreWolf gets the Excalidraw set (undo/redo, hold-space-pan, pencil), since the hosted excalidraw instance is a taskbar tab inside LibreWolf and the class is the browser's, not the tab's) + desktop apps split one-per-package from former 000530-desktop-apps grab-bag, Weasis (000587: DICOM medical image viewer, flatpak; opens DICOMDIR imaging discs VLC cannot, rolled forward by 000301), nfs-utils (000588: NFS client mount helpers, pacman; util-linux 2.41+ has a native NFS mount path that fails without /sbin/mount.nfs with "fsconfig() failed: NFS: mount program didn't pass remote address" -- first hit running the homelab legacy extraction's read-only pulls from the truenas exports), ansible (000589: the homelab IaC engine, pacman; drives the PVE cluster declaratively from ~/Projects/homelab -- make converge/update/verify), homelab maintenance tooling (000590: the ansible collections -- community.proxmox, ansible.posix, community.general, oxlorg.opnsense -- so a fresh machine can run the homelab maintenance loop after cloning the repo; installs from the repo's ansible/requirements.yml when present, else the known set; the loop's secrets stay the operator's: local/*.env is never machine-migrated), homelab watch (000591: off-cluster node-down watcher -> the ntfy homelab topic; debbie pings the 4 x86 nodes every 5 min via a systemd USER timer + lingering and pushes state changes to the phone -- born from framework vanish event #3; interim OPS-8 wiring until prometheus alert rules land) |
| `000600` | Runtime roll-forward: pacman system upgrade (the roll-forward policy home -- install_pacman only installs-missing, so the full package upgrade lives here), mise runtimes, nix profile + nix itself (upgrade-nix), pi, tldr |
| `000601` | Browser media codecs (gst-libav -- Firefox-family browsers reach H.264 + AAC decode through the system GStreamer set, which is incomplete without it; found via the jellyfin web console's VideoCodecNotSupported + manifestIncompatibleCodecsError trail. LibreWolf upstream builds ship without the patented codec decoders regardless -- media playback belongs to a codec-capable browser) |
| `000603` | LibreWolf policies.json with ensure-semantics: the operator's curated posture (AI controls blocked, telemetry dead, HTTPS-only) was UNTRACKED and 000307's roll helper destroys the whole /opt/librewolf tree on every update -- this migration pins the content by sha256 and rewrites on drift, self-healing after rolls (runs after 000307 lexicographically in the same pass) |
| `000604` | Mason venv self-heal: nvim's pip-based Mason packages (debugpy, clang-format, sqlfluff, sqlfmt, yamllint) live in venvs built from whatever `python3` resolves to (mise's python/latest on this fleet); when mise upgrades/prunes that version every venv dies and DAP exits 1 (observed 2026-12-10, mise pruned 3.14.7). Every run compares each venv's pyvenv.cfg major.minor against the interpreter it actually runs; on mismatch it clears the package dirs + dangling bin/ symlinks and reinstalls via headless `:MasonInstall` that WAITS for every install to close (quitting nvim mid-install aborts it, and mason v2 re-attempts all missing ensure_installed packages at every startup -- a killed install just becomes the next session's churn) |
| `000605` | Scanner support (Canon CanoScan LiDE 300): sane + simple-scan, pacman extra. sane ships the pixma backend (LiDE 300 = USB 04a9:1913, no vendor Linux driver exists) and the udev uaccess rules that grant the seat session the device node -- no group edits. Workflow is scan-to-PDF then drop into the homelab paperless-ngx consume folder; paperless OCRs server-side, so no local OCR stack. First-use check: `scanimage -L` must list `pixma:04A9:1913` before any GUI; 300 dpi before the first scan |
| `000606` | Playwright MCP (extension mode) enablement: ungoogled-chromium cannot use the Chrome Web Store by design, but the playwright MCP `--extension` flow needs the CWS-distributed Playwright Extension -- so this latest-tracks NeverDecaf's chromium-web-store extension (the standard ungoogled CWS enabler; GitHub API, 000307's roll-forward pattern; crx downloaded, CRX3 header stripped, unpacked) into ~/.local/share/chromium-extensions/chromium-web-store, where the tracked chromium-flags.conf loads it via --load-extension (verified live: its service worker registers; only branded Chrome removed that flag, v137) plus --extension-mime-request-handling=always-prompt-for-install, and creates ~/.config/playwright-mcp (0700) for the operator's extension token. The pi side is tracked files: mcp.json gained the playwright server (npx @playwright/mcp@latest --extension, exposure direct) and 000206's link_tree carries it + the linkedin-profile skill. Manual remainder (browser-side, never declarative): one-click "Add to Chrome" of the Playwright Extension, LinkedIn sign-in, optional token file |
| `000602` | Retired software: minecraft launcher + weasis + android-udev/adbusers removed idempotently (operator demand audit 2026-11-27; data preserved -- minecraft worlds, flatpak app data; install migrations deleted from the tree, recoverable in git) |
| `000607` | pi-agent memory backup: ~/.pi/agent/memory.json is ~500 accumulated distilled facts and unbacked machine-local state; sync-pi-memory pushes a one-way dated snapshot (newest 30 kept) to /mnt/truenas/nate/PiAgent daily via a user timer. Deliberately not the shared sync-to-nas lib -- that is a bidirectional mirror with --delete + seed semantics, wrong for an irreplaceable single file; this is strictly local -> NAS, never pulled back, never deleted by mirror logic |
| `000608` | USBGuard device authorization (fleet lockdown): block-by-default, with the initial ruleset generated from every device attached at first run (the WD19 dock chain, keyboard, tablet, scanner, fingerprint reader) BEFORE the service starts -- an empty policy refuses to enable; never regenerated over the operator's curated rules.conf (machine-local by design -- the reproducible part is the tracked daemon conf + the generator); TWO live-caught traps, 2026-12-15: the package SHIPS AN EMPTY rules.conf (tmpfiles-armed at install), so only a non-empty file (test -s) may read as curated -- existence alone would arm the daemon on an empty block-default policy, every device dark; and AuditBackend accepts exactly FileAudit|LinuxAudit (man 5), never "auditd", which aborts startup. Rescue hatch in the conf header: systemd.mask=usbguard-daemon.service on the kernel cmdline boots with USBGuard inert |
| `000609` | OpenSnitch application firewall (fleet lockdown): the tracked daemon config is the upstream package file with exactly ONE key flipped (DefaultAction deny -- strict from day one, the operator's call); InterceptUnknown stays false deliberately (true prompts kernel-originated traffic like the NFS automount, and with no UI connected the prompt times out into a deny); 11 seeded rules cover the pre-login no-UI window (dhcp/dns/ntp/tailscaled) plus pacman/ssh/mount.nfs and the ntfy alert path; QueueBypass stays true so a dead daemon fails open; opensnitch-ui rides the Hyprland autostart |
| `000610` | AIDE file integrity baseline (fleet lockdown): aide via the nix tier (Arch dropped aide to AUR-only), v0.19 database_in syntax; the root system unit runs the nix-profile binary because only root can read /boot and /root; baseline taken in-migration after 000608/000609 deploy their configs, timer armed only when the db exists; check failures alert the phone via an OnFailure ntfy unit, which 000609's curl rule permits. Same-block tracked-file edits: auditd persistence/dropper rules (000082 redeploys) and sysctl micro-adds (000070 redeploys) |
| `000611` | USBGuard notification leg (fleet lockdown): usbguard-notifier via the nix tier -- upstream USBGuard has NO GUI (the official Qt applet was removed; both wiki substitutes are AUR-only, excluded by policy, and nixpkgs carries the maintained notifier). A login-time user daemon turns device events into desktop notifications through the session's notification host (quickshell), watching the system daemon over IPC (wheel-allowed, no sudo); the fish function `usb` is the CLI workflow in one word (list devices, name the blocked, print the approve command). Gate: a new USB device pops a notification, `usb` shows it, one allow-device --permanent blesses it |
| `000612` | The `sec` one-screen security snapshot (fleet lockdown): every layer's live state on one unprivileged screen -- kernel + Secure Boot, the sysctl pins (drift-checks each against its pinned value), ufw, usbguard policy + notifier, opensnitch, auditd, the aide and rkhunter timers, the ntfy alert leg. Root-requiring checks (ausearch/auditctl/aide) move to a footer of hints so the command never prompts and works over ssh. Exit status 0/1/2 = all green / something down / unknown, so a bar module or timer can consume it later. Fail-soft: a component not yet installed reports absent, not error. Pairs with `usb` (USBGuard) and opensnitch-ui (the GUI) |
| `000613` | Secure Boot staging (fleet lockdown's last step): installs sbctl, creates the keys once, signs AND REGISTERS (-s) every EFI binary the firmware loads -- fallback loaders, systemd-boot, every UKI -- so sbctl's pacman hook keeps them signed across kernel/bootloader updates. Signing is inert while SB is disabled; the two manual operator steps (firmware Setup Mode trip, then `sbctl enroll-keys -m`) are the only path to enabled, and the documented recovery is Clear-keys in firmware (no brick: the keys live in clearable EFI variables). aide.conf gained per-boot churn exclusions in the same pass (random-seed, .updated, ld.so.cache, gpg sockets, root caches -- reviewed after the first live check flagged only those; the malicious variants stay watched) |
| `000614` | IPv4 preference for dual-stack destinations (/etc/gai.conf) + the nix substitution verdict: the Proton exit tunnel kills concurrent flows (parallel curl ranges die per-connection while single-stream completes the identical URL) AND its IPv6 path hangs outright. nix is the only parallel downloader in the house, so only its upgrades died. ALL local levers exhausted by experiment -- firewall exonerated (stopped-daemon test failed identically), IPv6 exonerated (v4-only still failed), the daemon exonerated (the exact failing nars prefetch cleanly through it), http-connections inert for substitution fetches, max-parallel nonexistent as a setting. Final verdict: the warning carries its cause on every run (000600 fix), affected packages stay pinned at working versions, and the real fix is router/tunnel work -- filed in the homelab issues register, network-block territory |
| `000615` | erlang_ls built FOR mason, on the OTP it was made for: mason's erlang-ls pins tag 1.1.0, whose dep tree (katana_code 2.1.1, redbug) predates OTP 29's hard deprecations -- every install attempt died mid-build, editor and headless alike, with the real error only surfacing once the editor's recipe was reproduced by hand (rebar3 escriptize in a clean clone). Suppression whack-a-mole was abandoned at a semantic (unsuppressible) float-pattern error; the fix builds 1.1.0 with the flake-pinned beam27 rebar3 (OTP 27 toolchain) and places the escript in mason's own layout -- dir presence is what ensure_install checks, so the retries and the editor error stop. The escript then RUNS on system OTP 29 (BEAM forward-compat, live-verified). Standing rule: never click erlang-ls install in mason's UI -- the migration owns the package; a future registry bump past OTP-29 compat means delete the dir and hand it back to mason |
| `000616` | nvim's own roll-forward legs, completing the four-layer update model: plugins (lazy.nvim, pinned by a NOW-TRACKED lazy-lock.json) + the mason tool registry (via the SYNCHRONOUS registry.refresh() API -- the :MasonUpdate command does not exist in a fresh headless instance, E492, because mason lazy-loads; and the registry.update callback API has a signature trap). lazy-lock.json + lazyvim.json are versioned real files with live symlinks, ADOPTING live content when fresher before linking (temp-rename writers replace symlinks, the herdr lesson). Lazy sync runs streamed and capped ('+Lazy! sync' +qa, the documented headless form), exit codes judged for real (piping nvim into tail once turned a command error into a false success). The lockfile diff is the changelog -- commit it as housekeeping. The disable-news-alert spec is DELETED: LazyVim's news alerts re-enabled, updates now announce their own breaking changes. erlang-ls stays safe: sync never touches mason packages, refresh never reinstalls |
| `000617` | The erledigen tooling port, wired as machine state: git core.hooksPath -> .githooks so every commit cites its story (the commit-msg hook, the plain-bash form of erledigen's commitlint ADR-017); rides a migration because hooksPath is machine-local git config. The port's lint gate caught a real bug on its FIRST run: usbguard-notifier.service had StartLimitIntervalSec/StartLimitBurst in [Service] (systemd silently ignores unknown section keys -- the same class as the OnFailure lesson) -- the restart backstop never armed until the lint flagged it |

`sudo` is a preflight prerequisite (not installed by a migration).

### Writing a migration

1. Create `migrations/NNNNNN-name.sh` -- next free number in the right concern
   range (table above). Mind ordering: migrations run in lexicographic order,
   so a migration may only depend on runtimes installed by lower-numbered ones.
2. Guard-source the helpers as the first line:
   `[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"`
3. Use only the `_common.sh` helpers -- never call `pacman`/`sudo`/`ln` directly:
   `install_pacman`, `install_nix`, `install_flatpak`, `remove_flatpak`,
   `remove_pkg`, `link_file`, `link_tree`, `link_dir`, `deploy_etc_file`,
   `enable_user_service`, `enable_system_service`, `enable_system_service_no_start`.
4. Be **idempotent**: re-running must be safe (check before installing, skip
   when already done). Conflicts are backup-only (`<dest>.bak.N`) -- no
   `--force`/`--merge`/dry-run/restore.
5. Be **non-fatal**: a single failure must not abort the run. Record problems
   with `_add_warning` / `_add_error` so they surface in the final summary.
   (`install_pacman`/`install_nix` already return 0 and warn on failure.)
6. Header comment: `# NNNNNN-name.sh -- <one-line summary>` followed by
   `# Installs:`, `# Links:`, `# Enables:`, `# Note:` lines, matching the
   existing style.
7. After writing: test it standalone (`bash migrations/NNNNNN-name.sh`)
   including the idempotent re-run path and the missing-dependency path;
   update the migration count in this README; `git add` + commit with a clear
   message; remind the user to re-run `./migrate.sh` on other machines (or note
   that the change replicates via the existing link helpers).
8. Any wait longer than a few seconds must **report liveness**: print a
   heartbeat while waiting, conclude "it died" on dead air, and cap the total
   wait -- never poll a condition that can stay false forever in silence (the
   000240 lesson, 2026-12-15: a silent 30-minute wait with no failure
   detector read as a hang and cost two interrupted migrate runs). For long
   subcommands, stream output live (`tee`) instead of capturing it -- a
   captured wait is indistinguishable from a stuck one.
9. **grep exits 1 on zero matches.** A count used in arithmetic or under
   the runner's error-exit must carry `|| true` -- the all-clean case is
   otherwise the crash case (000613's all-signed check died on its own
   success, 2026-12-15). Same class: a pipeline's exit code belongs to
   its LAST command; judge the command that matters, not the tail.

### Rule ledger

| rule | enforcer | proof |
|---|---|---|
| grep counts in command-substitution contexts carry or-true (grep exits 1 on zero matches) | tools/lint.sh grep-c trap scan | 673ef1e |
| every commit cites its story | .githooks/commit-msg | 3de6388 |
| tracked units are systemd-analyze clean before deploy | tools/lint.sh unit scan | 6fe5df1 |
| tracked json is valid before commit | tools/lint.sh json scan | 8729d59 |
| agent-written content is ascii | tools/lint.sh ascii scan (vendored math allowlisted by path) | 77c4e43 |
| shell files parse before commit | tools/lint.sh bash -n sweep | 487f0d6 |

## Snapshots and restore

`migrate.sh` wraps the whole run in a snapper pre/post snapshot pair for `/` and
`/home`, taken after preflight and before the first migration. It **aborts if `/`
is not btrfs**: migrations rewrite the bootloader (`000020`), install kernels
(`000040`) and edit the kernel cmdline (`000051`), and the per-file
`<dest>.bak.N` copies cover none of that. Bypass with `DOTFILES_SKIP_SNAPSHOT=1`.

`000406-btrfs.sh` creates the `root` and `home` snapper configs and enables
`snapper-cleanup.timer` (without that timer, retention never runs). Retention is
`NUMBER_LIMIT=20`, roughly ten runs' worth of pairs. Hourly timeline snapshots
stay off -- these are on-demand snapshots, not a backup schedule.

The first run on a fresh machine cannot snapshot, since `000406` is what installs
snapper and it runs inside the loop being guarded. That run warns and continues;
later runs snapshot normally.

**See what a run changed**

```bash
sudo snapper -c root list                    # find the pre/post pair
sudo snapper -c root status <pre>..<post>    # changed paths
```

**Undo a run, machine still boots**

```bash
sudo snapper -c root undochange <pre>..<post>
```

**Undo a run, machine does not boot**

`snapper rollback` is not reliable here. It works by setting the btrfs default
subvolume, but this machine mounts `subvol=@` explicitly, which ignores it. Swap
the subvolume by hand:

1. Boot a live USB, unlock the LUKS container.
2. Mount the top level: `mount -o subvolid=5 /dev/mapper/<name> /mnt`
3. `mv /mnt/@ /mnt/@.broken`
4. Snapshot the good state back into place. The source path depends on where
   `/.snapshots` lives: `/mnt/@snapshots/<n>/snapshot` if it is its own
   subvolume, or `/mnt/@.broken/.snapshots/<n>/snapshot` if it is still a
   directory inside `@`.
   `btrfs subvolume snapshot <source> /mnt/@`
5. Reboot. Delete `@.broken` only once the restored system is confirmed good.

**Kernel or bootloader breakage**

`/boot` is FAT32, so no btrfs snapshot covers it. A rolled-back `@` restores
`/usr/lib/modules/*` while `/boot` keeps the newer UKI, and the two will not
match. Downgrade the kernel from the retained pacman cache (`@pkg`) instead:

```bash
sudo pacman -U /var/cache/pacman/pkg/<kernel>-<oldver>.pkg.tar.zst
```

Then confirm the UKI in `/boot` was actually regenerated --
`limine-mkinitcpio-hook` is deliberately not installed (see
`000020-bootloader.sh`), so this may need doing by hand.

**Prerequisite: `/.snapshots` should be its own subvolume**

Otherwise snapshots sit inside `@`, the subvolume you would roll back, and a
cleanup of `@.broken` takes them with it. `snapper create-config` normally
creates it as a subvolume, but it refuses when `/.snapshots` already exists as a
plain directory -- which is what the manual `btrfs-snapshot` script leaves
behind. Fixing it needs an `/etc/fstab` entry, which is machine-specific and not
deployed by migrations.

### Sources as git submodules

Repos consumed from source live as git submodules under `sources/`:
`lazymusic` and the `99` nvim plugin are loaded in place from the checkout
(000305's .desktop and nvim's `dir`, respectively); `lazycsv` is built and
installed by its migration (000540). Clone with `--recurse-submodules` or rely
on `migrate.sh` preflight (`git submodule update --init --recursive --depth 1`).
Re-running `setup.sh` rolls the submodules to upstream-latest -- it builds
nothing; trees consumed in place are fresh immediately, and installed binaries
converge on the next `migrate.sh` run, which rebuilds whenever the submodule
commit moved (stamps under `~/.cache/dotfiles-sources`). Commit the resulting
pointer bumps to pin new versions across machines.

Ladybird (000329) is the deliberate exception, twice over: it follows
upstream master, so a pinned submodule is the wrong shape -- and since the
alpha it is a dev-driven project rather than a migration-rolled build. The
tree is operator-owned at `~/Projects/ladybird`, the `ladybird-dev` helper
builds and installs it (the fix -> daily-drive -> PR loop; the fork is
synced by `setup.sh` 10a), and migrations only provide deps + the helper.
The old auto-roll (fetch + `reset --hard` + stamp under
`~/.cache/dotfiles-sources`) was removed precisely because resetting the
tree on every migrate run discarded local edits -- impossible for a tree
you are driving fixes from.

**Not deployed by migrations** (machine-specific): `/etc/fstab`,
`/etc/crypttab`, `/etc/mkinitcpio.conf`, `/etc/hosts`.

**Deferred:** USBGuard, OpenSnitch.

