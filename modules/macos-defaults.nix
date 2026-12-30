{ config, ... }:
let
  user = config.system.primaryUser;
in
{
  # Disable ctrl-space / ctrl-opt-space (60/61, input source switching) so herdr
  # can claim them as its prefix. Merged with -dict-add rather than set through
  # CustomUserPreferences, which replaces the whole AppleSymbolicHotKeys
  # dictionary and wipes every other macOS shortcut (Mission Control etc.).
  system.activationScripts.postActivation.text = ''
    echo "disabling ctrl-space input source shortcuts for herdr..." >&2
    for key in 60 61; do
      launchctl asuser "$(id -u ${user})" sudo -u ${user} \
        defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys \
        -dict-add "$key" '<dict><key>enabled</key><false/></dict>'
    done
  '';

  system.defaults.dock.mru-spaces = false;

  # Separate Spaces per display, so every monitor gets its own menu bar.
  system.defaults.spaces.spans-displays = false;

  # Clicking a Dock icon jumps to the Space holding that app's windows.
  system.defaults.NSGlobalDomain.AppleSpacesSwitchOnActivate = true;

  system.defaults.universalaccess.reduceMotion = true;

  system.defaults.CustomUserPreferences."com.apple.dock" = {
    workspaces-swoosh-animation-off = true;
    expose-animation-duration = 0.0;
  };
}
