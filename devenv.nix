{
  pkgs,
  ...
}:

# The guards' runtime, hash-locked (DEB-4, the template's v2
# doctrine): every tool the lint gate, the rulebook, and the
# self-test invoke comes from the pinned nixpkgs (devenv.lock),
# never from the machine -- so a guard run from the operator's
# shell, an agent session, or a bare CI step is bit-for-bit the
# same one this file pins. The flake at the repo root stays the
# machine's front end; this file is the repo's own toolchain.
#
# The guard tasks are the front door:
#   devenv tasks run guard:lint          # the full lint gate
#   devenv tasks run guard:rulebook-check
#   devenv tasks run guard:selftest      # every guard fired, then clean
{
  packages = [
    pkgs.bashInteractive
    pkgs.coreutils
    pkgs.gnugrep
    pkgs.gnused
    pkgs.gawk
    pkgs.git
    # the json-validity check's interpreter
    pkgs.python3
    # the unit-verify check: systemdMinimal lacks systemd-analyze;
    # full systemd carries it (the homelab's devenv carries the
    # same package for the same reason)
    pkgs.systemd
  ];

  tasks = {
    "guard:lint" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/lint.sh";
    };
    "guard:rulebook-check" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/rulebook.sh check";
    };
    "guard:selftest" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/selftest.sh";
    };
  };

  # Entering the shell is the one-time setup: it wires the git
  # hooks (the repo carries its own .githooks, so devenv's hook
  # module stays off) and puts the pinned tools on PATH. Migration
  # 000617 wires the same hooksPath on the operator's machine; the
  # two agree, so this is idempotent there.
  enterShell = ''
    git config core.hooksPath .githooks
  '';
}
