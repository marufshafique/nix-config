{ pkgs, ... }:
{
  imports = [
    /etc/nixos/hardware-configuration.nix
    ./modules/nixos
    ./services
  ];
  environment.systemPackages = with pkgs; [
    cacert
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Scoped hidraw access for gaming/keyboard tooling (was blanket
  # KERNEL=="hidraw*", MODE="0666" on all 8+ hidraw nodes incl. MSI MYSTIC
  # LIGHT + USB audio - world-writable + udev churn on every boot).
  # MCHOSE G3 V2 = 3837:418c/4245, ZMK Corne = 1d50:615e.
  services.udev.extraRules = ''
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3837", MODE="0666"
    SUBSYSTEM=="hidraw", ATTRS{idVendor}=="1d50", ATTRS{idProduct}=="615e", MODE="0666"
  '';

  services.ollama = {
    enable = true;
    package = pkgs.ollama-vulkan;
  };

  services.postgresql.enable = true;

  programs.nix-ld.enable = true;

  services.tailscale = {
    enable = true;
  };

  nixpkgs.config.allowUnfree = true;

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.droid-sans-mono
      noto-fonts
      lohit-fonts.bengali
    ];

    fontconfig.defaultFonts = {
      sansSerif = [
        "Noto Sans Bengali"
        "DejaVu Sans"
      ];
      serif = [
        "Noto Serif Bengali"
        "DejaVu Serif"
      ];
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
