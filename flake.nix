{
  description = "Dotfiles nix packages -- allows unfree, pinned nixpkgs revision";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      packages = forAll (system:
        let pkgs = pkgsFor system; in {
          inherit (pkgs)
            brave librewolf wayfreeze tdf timg nvimpager
            proton-pass-cli losslesscut cliamp lazyjournal lazysql
            calcure mermaid-cli bitwarden-cli pi-coding-agent vscode
            exercism codecrafters-cli opencode herdr
            # devenv: the nix-based dev environment manager (000241).
            # nix tier by nature: it is a nix-world tool, and the
            # flake pin locks its version (rolls with the 000600 pin
            # pass). Serves the homelab repo's devenv adoption (OPS-76)
            # and the house template's devenv-first v2: tools and tasks
            # hash-locked, no install-time resolution from PyPI.
            devenv
            # aide: the file integrity baseline (fleet lockdown block).
            # Not in Arch's official repos (AUR-only, excluded by policy),
            # so nix is the first tier that can serve it.
            aide
            # usbguard-prompt era note: usbguard-notifier (000611) was
            # RETIRED by migration 000619 -- the in-house prompt daemon
            # (root/home/.local/bin/usbguard-prompt + its user unit) owns
            # the USBGuard notification surface now, clickable buttons
            # included; the nix package and its flake entry are gone.
            digital
            # ungoogled-chromium: privacy-hardened chromium (Google
            # integration/updater/telemetry stripped). Arch's official repos
            # don't carry it (AUR only, excluded by policy), Flathub doesn't
            # carry it, and upstream's portable-linux assets run weeks stale
            # with no published checksums -- so nix is the first tier that
            # can serve it. Binary-cache hit dry-run-verified (166 MiB
            # fetched, nothing built); free, so hydra builds it continuously,
            # unlike unfree brave which every nix install compiles locally.
            # Same upstream release as Arch's chromium (000309).
            ungoogled-chromium
            # ledger-live-desktop: the Ledger hardware-wallet companion
            # app (operator's Nano S Plus). Not in Arch's official repos
            # (AUR-only, excluded by policy); Ledger distributes via its
            # own CDN, not GitHub release assets with published checksums,
            # so tier 2 cannot serve it and nix is the first legit tier.
            # nixpkgs wraps Ledger's own AppImage (MIT, 5 maintainers).
            # The device-side udev rules live in root/etc/udev/rules.d/
            # and the install migration is 000618-ledger-live.sh.
            ledger-live-desktop
            # orca-slicer: was Flathub, now the nix tier (000623, DEB-10's
            # trust-table pass -- the ONLY one of the three candidates
            # whose nix build works here: nixpkgs carries it at current,
            # PR-reviewed, hash-locked by this pin, cache-signed). LocalSend
            # and Heroic were tried the same day and STAYED flatpak on
            # evidence: LocalSend's Flutter binary dlopens the system
            # libEGL.so.1 inside a nix-glibc process and core-dumps
            # (eglGetPlatformDisplayEXT, the 000582 finding re-verified
            # 2026-12-18); Heroic's nix AppImage wrap bwraps a hard path
            # to /etc/zoneinfo, which Arch's tzdata does not provide.
            # Flathub's GL/runtime sandboxes are the tier that WORKS for
            # those two -- their trust-table rows say so.
            orca-slicer
            # espanso-wayland: text expander, Wayland build. Not in Arch's
            # official repos, and upstream's only Linux Wayland asset is a Debian
            # .deb, so tier 2 cannot serve Arch at all. AUR does carry
            # espanso-wayland 2.4.0, but AUR is excluded by policy, which leaves
            # nix as the first tier able to provide it.
            espanso-wayland;
            # rebar3 from the beam27 set: OTP 27's rebar3, for building
            # erlang_ls (mason's 1.1.0 predates OTP 29's hard deprecations
            # -- its dep tree simply does not compile on OTP 29; the built
            # escript then RUNS on the system OTP 29, BEAM forward-compat).
            # PINNED via flake.lock; used ephemerally via nix shell, never
            # profile-installed (a beam27 rebar3 on PATH would shadow
            # pacman's and break OTP-29-based rebar projects).
          rebar3_beam27 = pkgs.beam27Packages.rebar3;
        });
    };
}
