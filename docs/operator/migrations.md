# Migrations

What migrate.sh and setup.sh each own, and how the migrations they run are organized.

## migrate.sh vs setup.sh

**`migrate.sh`** -- generic software install + upgrade. Knows nothing about
your repos, secrets, or containers. First run installs everything; re-running
upgrades all software to upstream-latest:

- `pacman -Syu` (system update; 000001 at the top, 000600 as the roll-forward home)
- `nix flake update` + `nix profile upgrade --all` + `nix upgrade-nix` (000600)
- `mise upgrade` (language runtimes; 000600)
- `flatpak update` (000301) and the Proton Drive manifest roll-forward (000551)
- nvim plugins + mason registry (000616), pi update and tldr/fzf cache refresh (000600)

**`setup.sh`** -- personal/environment management. Run after reboot (needs
browser + network). First run: Proton Pass login, Tailscale auth, NAS rsync
password, `secretmgr bootstrap`, SSH/GPG agent setup, GitHub SSH verification,
clone personal repos into `~/Projects`. Re-running: updates `~/Projects` repos,
syncs GitHub forks with upstream, rolls `sources/*` submodules to
upstream-latest (no builds -- trees consumed in place are fresh immediately,
installed binaries converge on the next `migrate.sh` run; see
[Sources as git submodules](#sources-as-git-submodules)), and refreshes
running Podman container images.

## Migrations

185 migrations grouped by concern; every one is listed under its range below.
`ls migrations/` for the raw list. The notes are the doc of record: a
migration that is not listed here does not exist as far as the docs are
concerned, and `tools/lint.sh` enforces exactly that (count, phantom
references, coverage).

| Range | Concern |
|-------|---------|
| `000001`-`000082` | System, kernels, bootloader, security |
| `000100`-`000109` | Shells and editors |
| `000200`-`000241` | Dev tools, one migration per package |
| `000300`-`000330` | Desktop, Hyprland, browsers, media |
| `000400`-`000420` | System services |
| `000500`-`000594` | Applications |
| `000600`-`000623` | Roll-forward, self-healing, fleet lockdown, repo hooks, apps the tier ladder routes to nix |

`sudo` is a preflight prerequisite (not installed by a migration).

### System, kernels, bootloader, security (`000001`-`000082`)

- `000001` system-update -- full system upgrade (`pacman -Syu`) at the top of
  every run; system updates are pacman-only
- `000010` base -- Arch base system packages
- `000011` nix -- the nix package manager via the upstream installer, NOT the
  Arch `extra/nix` package (see [Packages](packages.md))
- `000012` graphical-session-keeper -- a no-op BindsTo= oneshot that holds
  graphical-session.target up and sweeps retired user units, because the
  stock target is StopWhenUnneeded=yes + RefuseManualStart=yes and was held
  up only by hypr-wallpaper.service's BindsTo= side effect until quickshell
  retired it: the daemon-reload that landed while the deleted unit's enabled
  symlink still dangled stopped the whole graphical session mid-migrate,
  taking the terminal running the migrations with it
- `000020` bootloader -- Limine + efibootmgr. The boot config
  (`/boot/limine/limine.conf`) is machine-local; `limine-mkinitcpio-hook` is
  deliberately not installed (its `/etc/default/limine` layout is not this
  machine's)
- `000021` plymouth -- boot splash
- `000022` greetd + `000023` greetd-config -- display manager + tuigreet
  greeter; the config deploys tuigreet -> uwsm Hyprland + PAM
- `000040` hardened-kernels -- `linux-hardened` + `linux-lts`
- `000041` stock-kernel -- the stock `linux` kernel as a gaming/Steam boot
  option: the hardened LSM cmdline from 000051 breaks Steam's game<->client
  IPC pipe on this hardware, so the stock entry is added with a clean cmdline
  to replicate the omarchy environment
- `000050` apparmor + `000051` apparmor-cmdline -- AppArmor profiles, service,
  and the `apparmor=1 lsm=...` kernel cmdline
- `000070` kernel-hardening-sysctl -- kernel hardening sysctl pins (drift is
  redeployed; `sec` checks each against its pinned value)
- `000080` rkhunter -- rootkit scanner + config + timers
- `000082` auditd -- the audit daemon + hardening rules (persistence/dropper
  rules; redeploys when same-block tracked files change, per 000610)

### Shells and editors (`000100`-`000109`)

- `000100` bash -- bash shell dotfiles (no install; bash is in base)
- `000101` fish -- fish shell + config + functions + set as login shell
- `000102` starship -- cross-shell prompt
- `000103` atuin -- shell history
- `000104` tmux -- terminal multiplexer
- `000105` bat -- cat clone with syntax highlighting
- `000106` btop -- system monitor
- `000107` ripgrep -- grep replacement + config
- `000108` neovim -- Neovim + plugin tooling + config (the four-layer update
  model: binary via pacman, config via git, plugins + mason registry via
  000616)
- `000109` vim -- vimrc only (no install; neovim reads it)

### Dev tools, one migration per package (`000200`-`000241`)

Split one-per-package from the former `000210` cli-utilities grab-bag (and,
in the 000500 range, a former desktop-apps grab-bag); the grab-bag migrations
themselves were deleted -- git history owns them.

- `000200` git -- git + GitHub CLI + diff pagers + config + hooks
- `000201` lazygit -- TUI for git
- `000202` mise -- polyglot runtime manager (node, python, go, rust, ...)
- `000203` python -- system Python + poetry + pythonrc
- `000204` podman -- container runtime + docker/compose wrappers
- `000205` fzf, `000207` fd, `000210` eza, `000211` dust, `000212` fastfetch,
  `000213` jq, `000215` zoxide, `000216` tree, `000220` ncdu,
  `000221` inotify-tools, `000222` ast-grep, `000226` gum -- single pacman
  packages, one migration each
- `000206` pi-agent -- the pi coding agent (nix) + config (the tracked
  `mcp.json` and its link_tree live here)
- `000209` mermaid-cli -- `mmdc` for Snacks.image diagram rendering
- `000214` wl-clipboard -- Wayland clipboard
- `000217` tealdeer -- tldr client (cache refreshed by 000600)
- `000218` unzip, `000219` rsync, `000223` 7zip, `000224` socat,
  `000225` pandoc-cli, `000227` lazydocker, `000228` act -- pacman
- `000229` tdf, `000230` timg -- PDF/TUI image viewers (nix flakes)
- `000231` texlive -- the TeX Live scheme metapackages bundled as one
  ecosystem (XeLaTeX, fonts, LaTeX extras) for document builds
- `000232` smb -- gvfs-smb + smbclient + cifs-utils bundled as one SMB
  ecosystem
- `000233` exercism -- the exercism CLI (nix) for exercism.nvim
- `000234` codecrafters -- the codecrafters CLI (nix)
- `000235` yazi -- terminal file manager
- `000236` worktrunk -- the `wt` git-worktree CLI for parallel AI agents,
  incl. its fish shell integration so `wt switch` can cd
- `000237` herdr -- the agent multiplexer that keeps coding-agent terminals
  running across detach and reconnect -- nix flake, since Arch has no official
  package and AUR is excluded by policy; on `$mod+CTRL+Return`, keymap is a
  tmux-parity port from omarchy (`C-Space` prefix, splits/tabs/workspaces
  matching tmux.conf), runs from a `herdr.service` user unit instead of being
  daemonized into the spawning terminal's cgroup, plus the `hdl`/`hdlm`/`hsl`
  fish layout builders
- `000238` herdr-nvim -- nvim sidebar + agent annotations for herdr
- `000239` presenterm -- terminal slideshow tool (tier 1 since extra carries
  the same 0.16.1 the work repo gets from nixpkgs)
- `000240` mason-lsp-toolchains -- system toolchains for Mason's
  erlang/ocaml/ruby LSPs (erlang rebar3 opam ocaml ruby, pacman extra): the
  nvim language specs ensure_install the mason packages
  erlang-ls/ocaml-lsp/rubocop/ruby-lsp, but their recipes need system
  toolchains that were never installed -- erlang-ls builds via
  `rebar3 escriptize`, ocaml-lsp is pkg:opam (mason assumes an EXISTING opam
  root + default switch; the migration bootstraps ocaml-system so no compiler
  build, --disable-sandboxing fallback for the hardened kernel), ruby-lsp/
  rubocop are pkg:gem. Before this, mason v2 re-attempted all four at EVERY
  nvim startup and failed (4 errors per session); the migration also runs the
  headless :MasonInstall wait-loop (000604's pattern) so the packages land
  during migrate instead of churning

- `000241` devenv -- the nix-based dev-environment manager (nix tier, via the
  dotfiles flake: devenv is a nix-world tool and the flake's nixpkgs pin locks
  its version, today 2.4.0, rolling only with the 000600 pin pass). The house
  front end as of the homelab's OPS-76 adoption and the template's devenv-first
  v2: a project's tools and tasks come from its devenv flake, hash-locked, so
  no install ever resolves from PyPI at random (pipx's Oct/Dec 2026 advisory
  class). Projects pin their own tools inside their own devenv flakes; this
  installs the CLI that runs them

### Desktop, Hyprland, browsers, media (`000300`-`000330`)

- `000300` fonts -- Nerd Fonts + Noto + fontconfig
- `000301` flatpak -- Flathub remote + the per-run `flatpak update`
- `000302` ghostty -- terminal emulator
- `000303` firefox -- pacman
- `000304` pipewire -- audio/video server + mixer + wiremix config
- `000305` mpv -- media player + config + the lazymusic player (submodule,
  loaded in place)
- `000306` obs-studio -- screen recording/streaming
- `000307` librewolf -- latest-tracking since 2026-11-27: every run resolves
  the newest bsys6 release via the Gitea API and installs it when it differs
  from /opt/librewolf/application.ini -- the GE-Proton roll-forward pattern,
  replacing the old 153.0-3 pin that sat eight releases stale
- `000308` mullvad-browser -- latest-tracking: every run resolves the newest
  GitHub release and installs it when it differs from the installed
  application.ini -- the librewolf/GE-Proton roll-forward pattern
- `000309` chromium -- ungoogled-chromium via nix (Arch's repos don't carry
  it [AUR-only, excluded], Flathub doesn't either, and upstream's
  portable-linux assets run weeks stale with no checksums; same upstream
  release as Arch's chromium, so the profile, binary name and WM class
  carried over unchanged); a ~/.local/bin/chromium wrapper restores the
  flags-file handling nixpkgs' wrapper lacks -- a tracked
  ~/.local/share/applications/chromium-browser.desktop override pins Exec to
  the wrapper's absolute path, because the nix entry's bare Exec=chromium
  resolved against the Hyprland session PATH, where the nix profile bin
  precedes ~/.local/bin (env.lua only appends the latter), so launcher starts
  silently skipped the flags file entirely (found via 000606's CWS enablement
  not applying)
- `000310` hyprland -- the compositor + Wayland ecosystem + config + the
  hypr-* scripts
- `000313` brave -- nix flake
- `000315` nwg-displays -- Wayland display/output manager
- `000316` kvantum -- Qt theme engine + config
- `000317` gtk-theme -- GTK 3/4 dark theme config + xsettingsd
- `000318` kde-globals -- KDE global settings (Breeze Dark look)
- `000319` xdg -- XDG user dirs + environment variables + mime apps (the
  curated defaults seed a real file; see .gitignore for why mimeapps.list is
  not tracked)
- `000320` wayland-utilities -- screenshot/recording/wallpaper/keyboard utils
- `000321` icon-theme -- papirus-icon-theme for consistent app icons
- `000322` hyprland-lua -- the hyprlang->Lua config migration
- `000325` espanso -- text expander, Wayland build via nix (Arch has no
  official package and upstream ships only a Debian .deb; needs the input
  group + a uinput udev rule for its EVDEV backend -- the same rule 000586's
  ExpressKey injection rides)
- `000326` librewolf-settings -- a tracked user.js linked into the active
  profile, discovered from profiles.ini [Install*] Default=, since profile
  names are machine-random and the legacy [Profile*] Default=1 marker can
  disagree
- `000327` librewolf-webapps -- taskbar-tab webapp launcher templates with
  @PROFILE_DIR@ resolved to the local profile
- `000328` quickshell -- the whole shell in one QML config: bar, tray,
  tooltips, notifications, wallpaper, application launcher, clipboard
  picker, window switcher and the volume/brightness keys, replacing waybar,
  mako, hyprlauncher, hyprpaper and a dozen shell scripts. hypridle and
  hyprlock are deliberately kept -- they have no bar overlap, and hypridle is
  also the logind bridge that locks on suspend, which quickshell cannot be.
  The `root/home/.config/quickshell/` tree matches the work repo's apart from
  the wallpaper filename and the Network button's command (impala here, nmtui
  there -- the same NetworkManager daemon either way, 000402). Interrogate
  the running shell with `quickshell ipc call shell status`
- `000329` ladybird -- dev-driven from-source build: the alpha ships only
  apt/rpm/flatpak/dmg (nothing Arch can consume), flatpak was declined, and
  nix cannot host the fix-and-drive workflow (a sandboxed derivation rebuilt
  from scratch is the opposite of an incremental dev loop), so from source it
  remains -- the tree is operator-owned at ~/Projects/ladybird, migrations
  provide only deps + the ladybird-dev helper (which owns the build and its
  traps: the rust pin, the JOB_POOLS patch, vcpkg libs into ~/.local/lib, the
  16/2 job caps), and the old fetch+reset+rebuild-on-migrate auto-roll was
  removed because resetting the tree discarded local fixes -- the browser is
  daily-driven from the dev tree (fix -> drive -> PR, fork synced by setup.sh
  10a; installs into ~/.local, .desktop included, never /usr)
- `000330` notification-daemon -- keep quickshell as the notification server:
  a deliberate no-op on Arch (there is no xfce4-notifyd package here), kept
  in both repos so they do not diverge on intent. D-Bus name ownership is
  first-come, and the xfce daemon has three ways back in (XDG autostart,
  D-Bus activation, SystemdService), so the migration removes the package
  where it exists and leaves user-scope tombstones (a Hidden=true autostart
  override + a masked unit) that survive a reinstall

### System services (`000400`-`000420`)

- `000400` power-management -- power-profiles-daemon + brightnessctl + udev
  rule + the battery-notify lib script
- `000401` bluetooth -- bluez + bluez-utils
- `000402` network -- NetworkManager with iwd as the wifi backend, so impala
  (000562) manages wifi and saved /var/lib/iwd networks keep connecting;
  systemd-networkd and its deployed .network files are retired here
- `000403` ssh -- OpenSSH client + config + ssh-agent user service
- `000404` gnupg -- GnuPG + pinentry + config
- `000405` firewall -- UFW
- `000406` btrfs -- btrfs tools + snapper configs + swappiness sysctl;
  creates the `root` and `home` snapper configs and enables
  `snapper-cleanup.timer` (see [Snapshots and restore](#snapshots-and-restore))
- `000407` filesystem-tools -- DOS/exFAT utilities
- `000408` system-utilities -- system service & maintenance utilities
- `000409` vulkan-drivers -- host 64-bit + 32-bit graphics stack: 64-bit for
  mpv/ffmpeg/GTK4/libplacebo, 32-bit required by pacman steam + Proton;
  enables [multilib], runs before 000510
- `000410` lsscsi -- SCSI device listing
- `000411` earlyoom-tuning -- keep earlyoom from executing the user session:
  after the stock args let earlyoom execute the whole user session in
  kill-waves under test-stack memory pressure (68/139/169 kills over
  2026-11-04..06, each wave ending in a reboot), the session shell (bar,
  terminal, audio, portals, agents) is --avoid'ed, root-owned processes are
  --ignore-root-user'ed, and the previously untracked zram0 conf doubles
  4G -> 8G
- `000420` personal-admin-scripts -- the admin/maintenance shell scripts
  linked into ~/.local/bin and ~/.local/lib (see
  [Contents](contents.md#scripts))

### Applications (`000500`-`000591`)

- `000500` calcure -- TUI calendar + config (the calendar-tui launcher runs it)
- `000501` television -- TUI channel-switcher / launcher (now in extra/)
- `000510` steam -- pacman
- `000511` virtualization -- libvirt + virt-manager + QEMU + network
  config + the launcher leg (2026-12-24): the packaged virt-manager
  launches through `#!/usr/bin/env python3`, and the session PATH puts
  mise's PyGObject-less python ahead of the system one, so every
  launch died on `import gi` before a window opened -- a
  ~/.local/bin wrapper pins the system interpreter and a same-ID
  desktop override pins the launcher Exec to the wrapper's absolute
  path (the 000309 chromium pattern, both binaries: virt-manager and
  virt-install)
- `000520` proton-vpn -- Proton VPN CLI + GUI + the `vpn` wrapper script
- `000521` globalprotect -- the OpenConnect VPN client for work
- `000522` tailscale -- mesh VPN
- `000523` proton-pass -- Proton Pass CLI + GUI + bash completions
- `000524` secretmgr -- the secrets tool + config (see [Secrets](secrets.md))
- `000525` nas-sync -- TrueNAS SMB sync units + helper scripts + timers (see
  [NAS and gaming](nas_and_gaming.md))
- `000526` monero -- Monero GUI wallet
- `000540` lazycsv -- CSV viewer/editor (Rust TUI, built from the
  sources/lazycsv submodule)
- `000542` ollama -- local LLM runtime + model pulls
- `000543` caligula -- disk imaging TUI
- `000545` rpi-imager + `000546` rpi-imager-gui -- Raspberry Pi Imager + its
  Wayland/XWayland root-access wrapper
- `000547` discord -- chat client (official Arch repo)
- `000551` proton-drive -- the official prebuilt CLI binary (no Arch or
  Flatpak package exists; pinned-sha rolling-URL, rolled forward via
  Proton's stable manifest on every run); `auth login` is deferred to
  setup.sh
- `000552` handbrake -- video transcoder (pacman; upstream release assets for
  the flatpak-refusers -- see [Packages](packages.md))
- `000553` gcx -- the Grafana CLI (official prebuilt binary, dual-arch)
- `000554` thunar, `000555` evince, `000556` gnome-calculator,
  `000557` gnome-disk-utility, `000558` gnome-keyring, `000559` imagemagick,
  `000560` libreoffice-fresh, `000561` ghostscript -- desktop apps split
  one-per-package from the former desktop-apps grab-bag
- `000562` impala -- TUI wifi manager (the NetworkManager/iwd frontend)
- `000563` blanket -- ambient noise
- `000564` bluetui -- TUI bluetooth manager
- `000565` signal-desktop, `000566` losslesscut (nix), `000567` cliamp (nix),
  `000568` lazyjournal (nix), `000569` lazysql (nix) -- one per app
- `000570` bottles -- Wine manager GUI for running Windows apps (flatpak)
- `000572` openscad -- programmers solid 3D CAD modeller (pacman; pairs with
  OrcaSlicer for design-then-slice)
- `000573` vscode -- the Microsoft editor (nix flake)
- `000574` tesseract -- OCR engine
- `000575` mupdf -- lightweight PDF/XPS/EPUB viewer; ships mupdf.desktop so
  the pre-existing application/epub+zip default resolves
- `000576` opencode -- SST terminal AI coding agent (nix flake; free models
  available via OpenRouter free tier / Google AI Studio, no API key required)
- `000577` heroicgameslauncher -- Epic/GOG/Amazon game launcher (flatpak;
  downloads its own Wine-GE/Proton-GE runners). The nix tier was TRIED
  2026-12-18 (DEB-10) and lost on evidence: the nix AppImage wrap bwraps
  a hard path to /etc/zoneinfo, which Arch's tzdata does not provide --
  the launch dies before the UI. Flathub's sandbox provides it; the
  flatpak stays by decision, not by default
- `000578` proton-ge-custom -- GE-Proton, GloriousEggroll's custom Proton
  build for the native pacman Steam; tier 2 upstream release tarball,
  sha512-verified, extracted into ~/.steam/steam/compatibilitytools.d and
  rolled forward to upstream-latest on each run; older versions are kept so
  per-game tool pins keep working
- `000579` gamescope -- Valve's nested gaming micro-compositor from the Steam
  Deck (pacman; frame limiting, integer scaling, HDR; runs as a Wayland
  client window under Hyprland, e.g. `gamescope -f -W 1920 -H 1080 -- steam
  -tenfoot`)
- `000580` gamemode -- Feral GameMode (pacman; gamemoderun wrapper in Steam
  launch options requests CPU/GPU perf modes for any game incl. Proton;
  D-Bus activated, no service; pairs with gamescope in launch options,
  install order 000579 -> 000580)
- `000581` steam-opts-audit -- read-only per-migrate reminder listing
  installed games whose localconfig.vdf LaunchOptions are missing or lack
  the gamescope/gamemoderun wrapper, plus PROTON_LOG leftovers; Steam does
  not sync launch options between machines, so every run is the reminder
- `000582` localsend -- cross-platform AirDrop-alternative LAN file sharing
  (flatpak; the nix package core-dumps here -- its Flutter binary dlopens
  the system libEGL.so.1 inside a nix-glibc process, and the GL mismatch
  kills eglGetPlatformDisplayEXT at startup, so flathub's GL-sandboxed build
  is the tier that works; re-verified 2026-12-18 when DEB-10 tried the nix
  move again and hit the same abort; also allows inbound 53317/tcp+udp through UFW
  (000405) so receiving works)
- `000583` kicad -- electronic schematic and PCB design suite (pacman;
  kicad-library bundles the symbol/footprint/template libraries alongside, a
  separate package kicad does not depend on)
- `000584` digital -- hneemann's digital logic designer and circuit simulator
  (nix flake since Arch carries no package; pure Java/Swing so no
  nix-on-Arch GL mismatch; pairs with KiCad as design-then-lay-out for
  digital electronics)
- `000585` xournalpp -- handwriting/annotation app (pacman; pairs with the
  Wacom Intuos S tablet, whose runtime needs no package: the kernel
  hid-wacom driver + libinput expose it and the reboot into a current kernel
  is what actually brings it up -- a stale booted kernel whose module tree
  the linux-hardened upgrade deleted binds the tablet to hid-generic with no
  input node at all)
- `000586` wacom-tablet -- the tablet runtime: python-evdev plus two
  repo-owned daemons started by autostart.lua -- hypr-tablet-follow maps
  the pen to the focused monitor by atomically rewriting the machine-local
  tablet.lua, which Hyprland's config file-watcher reloads, since the tablet
  output is static config; hypr-tablet-buttons reads ONLY the pad evdev node
  matched by name -- stylus and pad share one USB id, which is why keyd was
  rejected: it grabs by id and its docs call mouse support experimental --
  and injects the ExpressKey macros undo/redo/save/eraser through uinput via
  the 000325 udev rule, since Hyprland 0.56.2 has no tablet-button binds and
  input-remapper is AUR-only; the 2026-11-27 ghostty crash extended it
  twice: the pad is now ALSO hidden from libinput by a deployed udev rule --
  Wayland zwp_tablet_pad events are delivered by GTK4 to every session app
  built with each app's keyboard-focus surface, NULL in any unfocused app,
  and gdk_surface_handle_event derefs it unguarded, so one ExpressKey press
  segfaulted every unfocused GTK4 app incl. all ghostty terminals at once
  (GTK #8298, unfixed in 4.24.2; the rule is safe because no Wayland client
  ever consumed pad events usefully -- the daemon reads the raw evdev node,
  unaffected) -- and the focus guard became a per-app FOCUS_MAP: Xournal++
  keeps undo/redo/save/eraser, LibreWolf gets the Excalidraw set
  (undo/redo, hold-space-pan, pencil), since the hosted excalidraw instance
  is a taskbar tab inside LibreWolf and the class is the browser's, not the
  tab's
- `000588` nfs-utils -- NFS client mount helpers (pacman; util-linux 2.41+
  has a native NFS mount path that fails without /sbin/mount.nfs with
  "fsconfig() failed: NFS: mount program didn't pass remote address" --
  first hit running the homelab legacy extraction's read-only pulls from the
  truenas exports)
- `000591` homelab-watch -- off-cluster node-down watcher -> the ntfy
  homelab topic; debbie pings the 4 x86 nodes every 5 min via a systemd USER
  timer + lingering and pushes state changes to the phone -- born from
  framework vanish event #3; interim OPS-8 wiring until prometheus alert
  rules land
- `000592` thunar-archive -- the archive context menu (DEB-11 leg one):
  thunar-archive-plugin + xarchiver, both tier 1 pacman. The right-click
  Extract entries come from the plugin, which 000554's thunar never
  carried, and the plugin is INERT without a GUI backend it recognizes
  -- the CLI tools (unzip, 7z, bsdtar) don't count. xarchiver over
  file-roller: the lightest GTK frontend, no GNOME deps. Thunar loads
  plugins at startup only; a running instance needs `thunar -q` before
  the entries attach. Gate: right-click a .zip shows Extract Here, and
  it extracts in place
- `000593` launcher-dedupe -- one launcher entry per visible app: a
  NoDisplay=true shadow in `~/.local/share/applications` (which
  outranks /usr/share) hides the packaged `org.neovim.nvim.desktop`
  (pacman) while keeping its function -- the text/plain mime default
  resolves to the same Exec. The visible entry stays the repo's own
  Neovim.desktop (`000319`, wraps nvim in ghostty; the packaged one
  rides Terminal=true, which Wayland launchers handle badly).
  Quickshell's DesktopEntries is spec-compliant (ID-keyed,
  XDG_DATA_HOME wins, NoDisplay filtered), so one shadow per ID is
  the whole fix; the other near-duplicates (ledger-live,
  chromium-browser, rpi-imager) are same-ID pairs where ~/.local
  already wins -- single entries, no action. The orca-slicer shadow
  this migration first carried left the tree with the nix build's
  retirement: the flatpak exports the same desktop ID the shadow
  was hiding. Gate: the launcher lists Neovim exactly once, and it
  launches
- `000594` orca-slicer -- the flatpak tier, back by render test
  (DEB-13): `install_flatpak com.orcaslicer.OrcaSlicer`, the
  convergence migration the operator called for after the move-back
  left no migration producing the slicer. The nix experiment
  launched clean but never drew -- closure libglvnd+gbm only, no
  Mesa, the system EGL vendor inside a nix-glibc process fails
  GLAD init here; GLX died in widget construction; both tested
  live twice (the retirement entry in the roll-forward section
  holds the full story, packages.md the tier row). Configs are NOT
  sandboxed: the flatpak binds home, profiles live at
  ~/.config/OrcaSlicer and crossed both tier moves unchanged. Gate:
  the 3D plate RENDERS an imported model -- launching clean is not
  the gate, the nix era taught that

### Roll-forward, self-healing, fleet lockdown, repo hooks, nix-tier apps (`000600`-`000623`)

- `000600` rollforward -- runtime roll-forward (runtimes + caches only):
  pacman system upgrade (the roll-forward policy home -- install_pacman only
  installs-missing, so the full package upgrade lives here), nix flake
  update + nix profile upgrade + nix upgrade-nix, mise runtimes, pi update,
  tldr/fzf caches. Deliberately no language-ecosystem packages (no cargo
  crates, no npm -g, ...) -- those are per-project concerns owned by each
  project's lockfiles
- `000601` librewolf-media-codecs -- gst-libav: Firefox-family browsers
  reach H.264 + AAC decode through the system GStreamer set, which is
  incomplete without it; found via the jellyfin web console's
  VideoCodecNotSupported + manifestIncompatibleCodecsError trail. LibreWolf
  upstream builds ship without the patented codec decoders regardless --
  media playback belongs to a codec-capable browser
- `000602` retired-software -- minecraft launcher + weasis +
  android-udev/adbusers removed idempotently (operator demand audit
  2026-11-27; the install migrations were deleted from the tree,
  recoverable in git). The era's deliberate data keeps (minecraft
  assets under ~/.minecraft, weasis flatpak data) were REVERSED by a
  named purge act on 2026-12-18 under the refined removal ruling
  (convention 10: a pure removal leaves no trace) -- both directories
  are gone; no saves existed under ~/.minecraft/saves, so nothing
  user-created was destroyed.
  Guard fix (DEB-6): the removal loop tested `-e` alone, which is
  FALSE for a broken symlink -- the live desktop-entry link outlived
  its deleted repo file and made update-desktop-database warn on
  every run. The guard now also matches `-L`, so a re-run sweeps
  dangling links (the same trap _common.sh's unlink_stale exists for)
- `000603` librewolf-policies -- policies.json with ensure-semantics: the
  operator's curated posture (AI controls blocked, telemetry dead,
  HTTPS-only) was UNTRACKED and 000307's roll helper destroys the whole
  /opt/librewolf tree on every update -- this migration pins the content by
  sha256 and rewrites on drift, self-healing after rolls (runs after 000307
  lexicographically in the same pass)
- `000604` mason-venv-rebuild -- nvim's pip-based Mason packages (debugpy,
  clang-format, sqlfluff, sqlfmt, yamllint) live in venvs built from
  whatever `python3` resolves to (mise's python/latest on this fleet); when
  mise upgrades/prunes that version every venv dies and DAP exits 1
  (observed 2026-12-10, mise pruned 3.14.7). Every run compares each venv's
  pyvenv.cfg major.minor against the interpreter it actually runs; on
  mismatch it clears the package dirs + dangling bin/ symlinks and reinstalls
  via headless `:MasonInstall` that WAITS for every install to close
  (quitting nvim mid-install aborts it, and mason v2 re-attempts all missing
  ensure_installed packages at every startup -- a killed install just becomes
  the next session's churn)
- `000605` scanner-sane -- Canon CanoScan LiDE 300 support: sane +
  simple-scan (pacman extra). sane ships the pixma backend (LiDE 300 = USB
  04a9:1913, no vendor Linux driver exists) and the udev uaccess rules that
  grant the seat session the device node -- no group edits. Workflow is
  scan-to-PDF then drop into the homelab paperless-ngx consume folder;
  paperless OCRs server-side, so no local OCR stack. First-use check:
  `scanimage -L` must list `pixma:04A9:1913` before any GUI; 300 dpi before
  the first scan
- `000606` playwright-mcp -- Playwright MCP (extension mode) enablement:
  ungoogled-chromium cannot use the Chrome Web Store by design, but the
  playwright MCP `--extension` flow needs the CWS-distributed Playwright
  Extension -- so this latest-tracks NeverDecaf's chromium-web-store
  extension (the standard ungoogled CWS enabler; GitHub API, 000307's
  roll-forward pattern; crx downloaded, CRX3 header stripped, unpacked) into
  ~/.local/share/chromium-extensions/chromium-web-store, where the tracked
  chromium-flags.conf loads it via --load-extension (verified live: its
  service worker registers; only branded Chrome removed that flag, v137)
  plus --extension-mime-request-handling=always-prompt-for-install, and
  creates ~/.config/playwright-mcp (0700) for the operator's extension
  token. The pi side is tracked files: mcp.json gained the playwright
  server (npx @playwright/mcp@latest --extension, exposure direct) and
  000206's link_tree carries it + the linkedin-profile skill. Manual
  remainder (browser-side, never declarative): one-click "Add to Chrome"
  of the Playwright Extension, LinkedIn sign-in, optional token file
- `000607` pi-memory-backup -- ~/.pi/agent/memory.json is ~500 accumulated
  distilled facts and unbacked machine-local state; sync-pi-memory pushes a
  one-way dated snapshot (newest 30 kept) to /mnt/truenas/nate/PiAgent daily
  via a user timer. Deliberately not the shared sync-to-nas lib -- that is a
  bidirectional mirror with --delete + seed semantics, wrong for an
  irreplaceable single file; this is strictly local -> NAS, never pulled
  back, never deleted by mirror logic
- `000608` usbguard -- USBGuard device authorization (fleet lockdown):
  block-by-default, with the initial ruleset generated from every device
  attached at first run (the WD19 dock chain, keyboard, tablet, scanner,
  fingerprint reader) BEFORE the service starts -- an empty policy refuses
  to enable; never regenerated over the operator's curated rules.conf
  (machine-local by design -- the reproducible part is the tracked daemon
  conf + the generator); TWO live-caught traps, 2026-12-15: the package
  SHIPS AN EMPTY rules.conf (tmpfiles-armed at install), so only a non-empty
  file (test -s) may read as curated -- existence alone would arm the daemon
  on an empty block-default policy, every device dark; and AuditBackend
  accepts exactly FileAudit|LinuxAudit (man 5), never "auditd", which
  aborts startup. Rescue hatch in the conf header:
  systemd.mask=usbguard-daemon.service on the kernel cmdline boots with
  USBGuard inert
- `000609` opensnitch -- application firewall (fleet lockdown): the tracked
  daemon config is the upstream package file with exactly ONE key flipped
  (DefaultAction deny -- strict from day one, the operator's call);
  InterceptUnknown stays false deliberately (true prompts kernel-originated
  traffic like the NFS automount, and with no UI connected the prompt times
  out into a deny); 11 seeded rules cover the pre-login no-UI window
  (dhcp/dns/ntp/tailscaled) plus pacman/ssh/mount.nfs and the ntfy alert
  path; QueueBypass stays true so a dead daemon fails open; opensnitch-ui
  rides the Hyprland autostart
- `000610` aide -- AIDE file integrity baseline (fleet lockdown): aide via
  the nix tier (Arch dropped aide to AUR-only), v0.19 database_in syntax;
  the root system unit runs the nix-profile binary because only root can
  read /boot and /root; baseline taken in-migration after 000608/000609
  deploy their configs, timer armed only when the db exists; check failures
  alert the phone via an OnFailure ntfy unit, which 000609's curl rule
  permits. Same-block tracked-file edits: auditd persistence/dropper rules
  (000082 redeploys) and sysctl micro-adds (000070 redeploys)
- `000612` security-dashboard -- the `sec` one-screen security snapshot
  (fleet lockdown): every layer's live state on one unprivileged screen --
  kernel + Secure Boot, the sysctl pins (drift-checks each against its
  pinned value), ufw, usbguard policy + notifier, opensnitch, auditd, the
  aide and rkhunter timers, the ntfy alert leg. Root-requiring checks
  (ausearch/auditctl/aide) move to a footer of hints so the command never
  prompts and works over ssh. Exit status 0/1/2 = all green / something
  down / unknown, so a bar module or timer can consume it later. Fail-soft:
  a component not yet installed reports absent, not error. Pairs with `usb`
  (USBGuard) and opensnitch-ui (the GUI)
- `000613` sbctl -- Secure Boot staging (fleet lockdown's last step):
  installs sbctl, creates the keys once, signs AND REGISTERS (-s) every EFI
  binary the firmware loads -- fallback loaders, systemd-boot, every UKI --
  so sbctl's pacman hook keeps them signed across kernel/bootloader updates.
  The operator's enrollment landed 2026-12-18 (firmware Setup Mode
  trip, then `sbctl enroll-keys -m`): Secure Boot is enabled with
  Microsoft's vendor keys kept, so the pacman hook's re-signing is
  live protection across kernel and bootloader updates. The documented
  recovery stays Clear-keys in firmware (no brick: the keys live in
  clearable EFI variables). aide.conf gained
  per-boot churn exclusions in the same pass (random-seed, .updated,
  ld.so.cache, gpg sockets, root caches -- reviewed after the first live
  check flagged only those; the malicious variants stay watched)
- `000614` gai-ipv4-preference -- IPv4 preference for dual-stack
  destinations (/etc/gai.conf) + the nix substitution verdict: the Proton
  exit tunnel kills concurrent flows (parallel curl ranges die
  per-connection while single-stream completes the identical URL) AND its
  IPv6 path hangs outright. nix is the only parallel downloader in the
  house, so only its upgrades died. ALL local levers exhausted by
  experiment -- firewall exonerated (stopped-daemon test failed
  identically), IPv6 exonerated (v4-only still failed), the daemon
  exonerated (the exact failing nars prefetch cleanly through it),
  http-connections inert for substitution fetches, max-parallel nonexistent
  as a setting. Final verdict: the warning carries its cause on every run
  (000600 fix), affected packages stay pinned at working versions, and the
  real fix is router/tunnel work -- filed in the homelab issues register,
  network-block territory. The gai.conf preference itself is permanent by
  operator decision (2026-12-18, ADR-001), not a rollback candidate; the open
  question narrows to nix.conf's http-connections cap
- `000615` erlang-ls-build -- erlang_ls built FOR mason, on the OTP it was
  made for: mason's erlang-ls pins tag 1.1.0, whose dep tree (katana_code
  2.1.1, redbug) predates OTP 29's hard deprecations -- every install
  attempt died mid-build, editor and headless alike, with the real error
  only surfacing once the editor's recipe was reproduced by hand (rebar3
  escriptize in a clean clone). Suppression whack-a-mole was abandoned at a
  semantic (unsuppressible) float-pattern error; the fix builds 1.1.0 with
  the flake-pinned beam27 rebar3 (OTP 27 toolchain) and places the escript
  in mason's own layout -- dir presence is what ensure_install checks, so
  the retries and the editor error stop. The escript then RUNS on system
  OTP 29 (BEAM forward-compat, live-verified). Standing rule: never click
  erlang-ls install in mason's UI -- the migration owns the package; a
  future registry bump past OTP-29 compat means delete the dir and hand it
  back to mason
- `000616` nvim-rollforward -- nvim's own roll-forward legs, completing the
  four-layer update model: plugins (lazy.nvim, pinned by a NOW-TRACKED
  lazy-lock.json) + the mason tool registry (via the SYNCHRONOUS
  registry.refresh() API -- the :MasonUpdate command does not exist in a
  fresh headless instance, E492, because mason lazy-loads; and the
  registry.update callback API has a signature trap). lazy-lock.json +
  lazyvim.json are versioned real files with live symlinks, ADOPTING live
  content when fresher before linking (temp-rename writers replace
  symlinks, the herdr lesson). Lazy sync runs streamed and capped ('+Lazy!
  sync' +qa, the documented headless form), exit codes judged for real
  (piping nvim into tail once turned a command error into a false
  success). The lockfile diff is the changelog -- commit it as
  housekeeping. The disable-news-alert spec is DELETED: LazyVim's news
  alerts re-enabled, updates now announce their own breaking changes.
  erlang-ls stays safe: sync never touches mason packages, refresh never
  reinstalls
- `000617` repo-hooks -- the erledigen tooling port, wired as machine state:
  git core.hooksPath -> .githooks so every commit cites its story (the
  commit-msg hook, the plain-bash form of erledigen's commitlint ADR-017);
  rides a migration because hooksPath is machine-local git config. The
  port's lint gate caught a real bug on its FIRST run:
  usbguard-notifier.service had StartLimitIntervalSec/StartLimitBurst in
  [Service] (systemd silently ignores unknown section keys -- the same class
  as the OnFailure lesson) -- the restart backstop never armed until the
  lint flagged it
- `000618` ledger-live -- the Ledger hardware-wallet companion app
  (Nano S Plus) via the nix tier: AUR-only in the Arch world (policy
  excludes it), Ledger's own CDN is not a tier-2 source, nixpkgs wraps
  Ledger's own AppImage (flake pin 4.32.0). The device leg is Ledger's
  canonical udev rule (root/etc/udev/rules.d/20-ledger.rules, uaccess;
  no group membership) -- without it the app cannot see the wallet.
  The launcher leg: nix profile does NOT expose a package's desktop
  entries to the session, so a tracked desktop entry links into
  ~/.local/share/applications (the 000546 pattern), pointing through
  the stable ~/.nix-profile symlink, never a /nix/store path. USBGuard
  still gates the first plug: the Nano arrives BLOCKED and needs a
  one-time `usb` -> allow-device --permanent blessing, after which the
  uaccess rule owns access. Gate: `ledger-live` opens and recognizes a
  plugged, blessed Nano.
- `000619` usbguard-prompt -- the actionable USBGuard surface (fleet
  lockdown, DEB-7): a login-time user daemon runs
  `usbguard watch --exec` and spawns the tracked handler per IPC
  event; a blocked insert becomes the shell's CENTERED decision panel
  (UsbguardPrompt.qml, its own overlay -- not a notification; the
  toast variant clipped its three buttons) with the device's name,
  vendor:product and serial. Esc, Enter and a scrim click all decide
  "keep"; only an explicit Allow button allows, permanently or for
  the session, and the confirmations banner through the notification
  layer. Two 0.3.2 CLI traps shaped the plumbing (both in
  hyprland.md): string args to an IpcHandler function never get
  their parser slot, and a function named "show" collides with the
  ipc show subcommand -- so the request rides a spool file (atomic
  tmp+mv) and the call is the argument-less `usbguard drain`, with
  the critical toast as the dead-shell fallback. Boot-flood Present
  events and Update churn are silent by design. Retires the
  lockdown-era notifier (its install migration left the tree with this
  story, git history holds it): banners (allowed inserts, removals)
  moved here; `usb` fish stays as the CLI fallback. Gate verified
  live, all three steps: fake-env insert -> panel -> keep blocked;
  Nano replug -> removed + allowed banners; Nano's permanent rule
  removed by hand -> replug -> real panel -> "Allow permanently"
  click -> rule restored (same device hash), device allowed.
  RETIRED then RESTORED by 000620 (DEB-8): dd163ac first retired the
  legs for the GUI's own decision flow, the live comparison changed
  the operator's mind within the hour, and 000620's final shape
  restored them verbatim from 4537c8f -- one reversal, honestly
  earned. RETIRED FOR GOOD 2026-12-28 (DEB-9): the fork's own popup
  won the live drive, and the panel -- watcher, handler, QML pair,
  the shell.qml wiring -- left the tree with the story; 000619's
  superseded shape sweeps every machine's live legs and keeps only
  the passive-notifier retirement (its sweep legs, top of the
  body). The GUI owns decisions
- `000620` usbguard-gui -- the USBGuardGUI fork as the USB
  boundary's DECISION SURFACE (fleet lockdown, DEB-8 -> DEB-9 v1):
  built FROM PINNED SOURCE, never a live upstream pull -- the git
  submodule sources/USBGuardGUI, audit-gated: the pin moves only
  after commit audit, which is why setup.sh's 10b auto-roll EXEMPTS
  it. The v1 pin move (2026-12-28): v0.2.1 -> the fork's opensnitch
  tip 9034aab, this project's own nine commits on a clean upstream
  base, the ONE move the drift gate waited for. First audit pass on
  record (v0.2.1): zero process spawns, zero network code, zero
  unsafe, no HTTP-client crate, dev-only build.rs -- the fork's own
  commits carried the same bar (coverage 96.6%, all gates green).
  `cargo install --path . --locked` via mise cargo, the 000540
  stamp-rebuild pattern; icons + GSettings schema deploy from the
  pinned checkout (symbolic ink lightened for the dark bar).
  The v1 shape: the fork's OWN popup owns insert decisions --
  undecorated and floating (the windows.lua rule), three explicit
  choices plus Not now, no preselected default, HID confirmation,
  hold-until-unlock, prompts only for UNDECIDED devices (a
  rule-governed replug is silent) -- and the fork REMOVED the
  notification decision path outright, so there is no
  notify-inserted key to turn off, ever again. The GUI is RESIDENT
  via a tracked autostart entry, byte-identical to the app's own
  (src/ui/autostart.rs), so the popup exists before the first
  insert; the manager window stays on demand from the launcher.
  The system leg: usbguard-dbus enabled (the one new root daemon).
  Polkit: the fork ships a passwordless rule (root/etc/polkit-1/
  rules.d/70-usbguard-gui.rules -- local active wheel, mutations
  YES), the operator's explicit OpenSnitch-parity directive on the
  DEB-9 record: the retired panel already decided passwordlessly
  via wheel IPC, so the blast radius does not grow. Migrations
  never run privileged -- the migration's note names the one
  hand-install command; without it every decision costs a
  hyprpolkitagent password. Gate (verified live twice): --diagnose
  connected; an undecided insert presents the popup, a click closes
  it; the Mokin full decision wrote the rules passwordless; a
  rule-governed replug silent.
- `000621` cve-gate -- the nightly CVE signal (fleet lockdown,
  DEB-10): arch-audit via pacman (official extra repo) maps the Arch
  security tracker's TRIAGED feed against pacman -Q -- the best
  tier-1 signal available, not omniscience, stated plainly in
  packages.md. /usr/local/sbin/cve-check runs from a nightly 03:10
  timer (after aide's 02:40 slot, Persistent for missed runs) and
  phones the ntfy topic on CRITICAL ONLY -- HIGH sits in the sec
  row, because tracker lag on HIGH trains the operator to ignore
  the phone. Root curl rides the existing opensnitch seed rule 008
  (the aide-alert pattern). Non-fatal by design: the gate is a
  signal channel, not a boundary. Gate: the sec cves row, the
  armed timer, and a hand-run of the script printing counts and
  sending nothing when no CRITICAL is present
- `000623` arduino-cli -- the Nano toolchain (the 8-bit computer's
  real-hardware leg): arduino-cli + arduino-language-server from [extra]
  (the IDE is AUR-only, policy-excluded; the CLI is the same engine the
  IDE runs underneath; the LS is the neovim leg, its binary the
  migration's, not mason's -- nvim/lua/plugins/arduino.lua consumes it),
  the arduino:avr core (bundled avrdude + avr-gcc, so no extra packages),
  and uucp group membership for serial-port access (the 000325 pattern).
  arduino-fwuploader is deliberately absent (WINC/NINA companion WiFi
  firmware; the classic Nano has no companion module). First plug-in
  rides the USBGuard prompt (`usb` -> allow --permanent, the 000618
  lesson); old-bootloader clones need cpu=atmega328old.
- `000622` usbguard-fork -- the USBGuardGUI fork's drift gate
  (DEB-9): upstream declined the owned decision popup (#94,
  2026-12-25) and the operator disagreed -- the decision surface
  must be owned by the application, the OpenSnitch model -- so the
  fork is the delivery path (main mirrors upstream via 10a, all
  work on the `opensnitch` branch, the pin audit-gated as 000620
  set it). ~/.local/bin/usbguard-fork-drift is the standing report
  before any pull: mirror, upstream-ahead (with the
  both-sides-changed conflict-risk files), and pin lag (the v1
  move landed 2026-12-28 -- the pin IS the opensnitch tip 9034aab;
  a future lag means audit-then-move, never a blind bump). The
  fork's direction is explicit in its
  FORK.md: the popup becomes the ONLY insert decision surface, the
  notification decision path is removed, and prompts fire only for
  undecided devices -- the 000619 noise doctrine, now the fork's.
  Gate: the drift report's ok lines and any named pin lag,
  identical on a second run.
- `orca-slicer` -- RETIRED to the flatpak (2026-12-23, the move-back
  the render test forced): the flatpak-to-nix move's gate was
  "launches clean" -- and it did, but launching is not rendering, and
  the first render test since the move failed. The nix closure is
  libglvnd+gbm only, no Mesa of its own, so the EGL dispatcher leans
  on the system vendor inside a nix-glibc process, and that fails on
  this machine (the LocalSend class): Wayland/EGL dies in GLAD
  loader init, X11/GLX dies earlier still, in GL canvas widget
  construction -- both paths tested live, twice. Flathub's sandboxed
  GL is the tier that works and its 2.5.4 is current again; the
  install migration and its desktop file left the tree (git history
  holds them), configs stayed put under ~/.config/OrcaSlicer (the
  flatpak binds home), and the launcher-dedupe shadow carrying the
  same desktop ID left with them -- it would have hidden the
  flatpak's own export. The upstream AppImage (system GL, the
  stronger tier) is the untested future option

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
   **update this doc** -- add the entry under its concern's notes, fix the
   count line, and keep every reference real (`tools/lint.sh` checks all
   three: count, phantom references, coverage); `git add` + commit with a
   clear message and a story footer; remind the user to re-run
   `./migrate.sh` on other machines (or note that the change replicates via
   the existing link helpers).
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
10. **One piece of software per migration: install it, update it,
    idempotently.** The migration is that software's lifetime owner at
    its tier -- it installs when missing and rolls forward on every
    re-run (pacman rides 000600's -Syu, nix rides the profile upgrade,
    source builds ride the stamp rebuild), so a migration's shape is
    one software piece and its full update path, never more. Never an
    undo, a move, or a removal: retiring or moving software is a
    DIRECT ACT outside the migration tree, and the act names its intent
    -- a pure REMOVAL leaves nothing behind (package, configs, data: no
    trace), a MOVE keeps configs so the new tier picks them up; deleting
    data on ambiguity is the one default this repo will not ship. With
    either intent: delete the old install migration from the tree so
    fresh machines never get it, and record the act in the docs. Every
    migration then says exactly one thing: this software exists at its
    tier and works -- on this run and on every re-run after it. The
    2026-12-18 operator ruling (install/update, per the same-day
    correction), proven the same day: the flatpak-to-nix pass first shipped as one move migration, got
    reshaped into per-app setup migrations plus direct acts, and the
    reshape caught the evidence (two of three nix builds did not work
    here) before it ever landed.
11. **Never a link onto itself: link_file and link_dir refuse a dest
    that resolves back to the source.** A hand-made dir symlink
    inside a link_tree'd destination (the live
    ~/.pi/agent/extensions/lib, 2026-12-29) makes every link_tree
    dest path resolve straight into the repo -- link_file's
    identical-content branch then rm'd the tracked source file and
    left a symlink pointing at its own path, which pi's next start
    read as a broken extension. The helpers now treat a dest that
    IS the source as already linked and skip (and link_tree's walk
    variable is function-local, so a caller's own $src survives the
    call). The sanctioned dir-as-unit link is link_dir in a
    migration; a hand dir symlink inside a link_tree'd tree remains
    legal but inert -- its files ride the dir link, link_tree skips
    what resolves home. The proof reruns from tools/selftest.sh
    section 4, the defect's exact shape.

The rule ledger -- every rule this repo has learned, with its enforcer
and its proof commit -- lives in [RULEBOOK.md](../../RULEBOOK.md) at
the repo root, where `tools/rulebook.sh` owns it. (It was born at the
bottom of this file and moved to the root by DEB-4, the template
adoption.)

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
on the preflight (`git submodule update --init --recursive --depth 1`).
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
`/etc/crypttab`, `/etc/mkinitcpio.conf`, `/etc/hosts`, and the boot config
`/boot/limine/limine.conf`.

**No manual remainder, no deferred software:** the fleet-lockdown
block (USBGuard 000608, OpenSnitch 000609, AIDE 000610, `sec` 000612,
sbctl 000613) is deployed and live, and the one step that waited on
the operator -- Secure Boot enrollment -- landed 2026-12-18: the
firmware was tripped to Setup Mode and the sbctl keys enrolled with
Microsoft's vendor keys kept, verified live (`sbctl status`: Enabled,
Setup Mode Disabled). Nothing on this machine waits on a physical
step. (The lockdown-era notifier is retired by 000619; its install
migration left the tree with that story, git history holds it, and it
is no longer part of the live surface.)
