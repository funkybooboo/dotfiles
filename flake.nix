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
            # orca-slicer: RETIRED from this profile 2026-12-23, back to
            # Flathub by render test -- the nix closure is libglvnd+gbm
            # only (no Mesa of its own), the system EGL vendor inside a
            # nix-glibc process fails GLAD init here (the LocalSend
            # class), and the GLX path dies in widget construction.
            # Launching clean was never rendering; the trust-table row
            # flipped with the evidence. LocalSend and Heroic stay
            # flatpak on their own evidence (000582 core-dump;
            # /etc/zoneinfo bwrap path) -- Flathub's GL/runtime sandboxes
            # are the tier that WORKS for all three now.
            # espanso-wayland: text expander, Wayland build. Not in Arch's
            # official repos, and upstream's only Linux Wayland asset is a Debian
            # .deb, so tier 2 cannot serve Arch at all. AUR does carry
            # espanso-wayland 2.4.0, but AUR is excluded by policy, which leaves
            # nix as the first tier able to provide it.
            espanso-wayland;
          # devenv: the nix-based dev environment manager (000241).
          # nix tier by nature: it is a nix-world tool, and the
          # flake pin locks its version (rolls with the 000600 pin
          # pass). Serves the homelab repo's devenv adoption (OPS-76)
          # and the house template's devenv-first v2: tools and tasks
          # hash-locked, no install-time resolution from PyPI.
          #
          # Override to drop when nixpkgs issue #606560 closes:
          # nixpkgs PR #605333 switched the nix components to libgit2
          # 2.0, which removed git_status_foreach_ext, and devenv
          # 2.4.0's pinned cachix/nix 2.35 fork still calls it -- so
          # devenv (and with it 000600's `nix profile upgrade --all`)
          # stopped building against the new pin. Point only the
          # fork's libgit2 back at the 1.9 series (pkgs.libgit2, the
          # default, still on 1.9.7); everything else in the profile
          # keeps whatever libgit2 it asks for.
          devenv = (pkgs.devenv.override {
            nixVersions = pkgs.nixVersions // {
              nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (_: _: {
                libgit2 = pkgs.libgit2;
              });
            };
          });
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
