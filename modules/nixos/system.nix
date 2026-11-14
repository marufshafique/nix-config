{ ... }:
{
  # Printing (also provides cups-pk-helper for the dms system check).
  services.printing.enable = true;

  # Enable service firmware updates
  services.fwupd.enable = true;
  services.fstrim.enable = true;

  # Fingerprint reader daemon (dms system check). Enroll with: fprintd-enroll
  services.fprintd.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  # hardware.graphics.driSupport32Bit = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
        FastConnectable = true;
      };
    };
  };

  # Allow trusted user to use it nix env
  nix.settings.trusted-users = [
    "root"
    "@wheel"
  ];

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  security = {
    pki = {
      # enb = true;
      certificates = [ ];
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Dhaka";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Disable idle-triggered suspend: logind default IdleAction is already
  # "ignore" (verified via busctl), but pin it explicitly so idle never
  # suspends the machine. Manual suspend (power menu) still works.
  # Note: screen lock / monitor-off was driven by swayidle in
  # modules/niri/config.kdl (now commented out), not by logind.
  services.logind.settings.Login.IdleAction = "ignore";

  # Enable auto update
  system.autoUpgrade = {
    enable = true;
    allowReboot = false;
    dates = "daily";
  };

  # Collect gerbase every 10 days
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 10d";
  };

  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };

}
