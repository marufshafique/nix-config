# System-level niri setup. Home-level bits (config.kdl, helper
# packages) live in ./default.nix, imported via modules/default.nix.
{ pkgs, ... }:
{
  # Niri Wayland compositor.
  programs.niri = {
    enable = true;
  };

  # xwayland-satellite in the system PATH so the *greeter* niri session
  # (user dms-greeter, no home.packages) doesn't log
  # "error spawning xwayland-satellite ... No such file or directory"
  # and waste startup time retrying. Harmless for the password field
  # (native Wayland), but silences the 22:03:21 warning.
  environment.systemPackages = with pkgs; [
    xwayland-satellite
  ];

  # Niri specific environment variables.
  # Kept in sync with cursor block in ./config.kdl (Bibata-Modern-Ice/24).
  environment.variables.MOZ_ENABLE_WAYLAND = "1";
  environment.variables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };

  # Login screen launches the niri session.
  services.displayManager.dux-greeter.compositor.name = "niri";
}
