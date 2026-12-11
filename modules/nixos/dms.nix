{ ... }:
{
  # DMS from flake github:duxlabs-dev/dux-shell (not nixpkgs).
  programs.dank-material-shell = {
    enable = true;

    systemd = {
      enable = false;
      restartIfChanged = true;
    };

    enableSystemMonitoring = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = true;
  };

  # The shell is started by niri below (spawn-at-startup), restricted
  # to niri by nature. The systemd user service stays disabled so two
  # shells never run at once.

  # Login screen matching DMS aesthetic (nixpkgs, renamed upstream:
  # services.displayManager.dms-greeter -> services.displayManager.dux-greeter).
  # Compositor selection lives in ../niri/system.nix.
  services.displayManager.dux-greeter = {
    enable = true;
  };

  # Greeter input permissions: /dev/input/event* are root:input 660 with no
  # logind ACL until the seat activates. dms-greeter was only in `video`,
  # so niri could render (password field visible) while libinput couldn't
  # open keyboards/mice yet. Adding `input` closes that race.
  users.users.dms-greeter.extraGroups = [ "input" ];

  # File indexer powering DMS launcher file results.
  # Not provided by the dms flake, still comes from nixpkgs
  # (renamed upstream: programs.dsearch -> programs.dux-search).
  programs.dux-search = {
    enable = true;

    systemd = {
      enable = true;
    };
  };
}
