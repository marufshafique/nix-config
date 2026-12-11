{ pkgs, ... }:
{
  # Printing (also provides cups-pk-helper for the dms system check).
  services.printing.enable = true;

  # Enable service firmware updates
  services.fwupd.enable = true;
  services.fstrim.enable = true;

  # Fingerprint reader daemon. DISABLED: no fingerprint HW on this machine
  # (lsusb shows no Validity/Synaptics/Elan/Goodix device), and fprintd
  # was stalling D-Bus/PAM for ~30s right when the greeter starts
  # (22:03:21 start -> 22:03:52 deactivate), overlapping the frozen
  # keyboard/mouse window. Re-enable only if you add a reader + enroll.
  services.fprintd.enable = false;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  # hardware.graphics.driSupport32Bit = true;

  hardware.bluetooth = {
    enable = true;
    # Was powerOnBoot=true + Experimental + FastConnectable. The MediaTek
    # MT7922 BT (0e8d:0616, same USB bus as KB/mouse) took ~20.5s for
    # "Device setup" on the frozen boot, pinning systemd-rfkill at 26s
    # and bluetoothd start right through the greeter window. Keep
    # powerOnBoot=false so the greeter never waits for the controller;
    # bluetooth-autopower.service below powers it on after graphical.target.
    powerOnBoot = false;
  };

  # Delayed Bluetooth power-on: runs after graphical.target so the login
  # prompt never blocks on the controller, but BT is already on by the
  # time you reach the desktop (no manual toggle needed). Retries while
  # the adapter finishes initializing.
  systemd.services.bluetooth-autopower = {
    description = "Power on Bluetooth controller after boot";
    after = [
      "bluetooth.service"
      "graphical.target"
    ];
    wants = [ "bluetooth.service" ];
    wantedBy = [ "graphical.target" ];
    path = [ pkgs.bluez ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      for i in $(seq 1 15); do
        bluetoothctl show | grep -q 'Powered: yes' && exit 0
        bluetoothctl power on
        sleep 2
      done
      bluetoothctl show | grep -q 'Powered: yes'
    '';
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

  # Explicit libinput (replaces deprecated services.xserver.libinput).
  # Ensures udev hwdb/quirks apply to the MCHOSE + ZMK Corne devices behind
  # the ASM107x/GenesysLogic hub chain before the greeter's niri starts.
  services.libinput.enable = true;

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

  # Auto update DISABLED: the daily timer fires at boot when the machine was
  # off at midnight, so `nixos-rebuild`-style builds compete for NVMe/CPU
  # with greetd + niri + podman-penpot right at the login prompt.
  # Update manually (`nixos-rebuild switch --flake ...`) or re-enable with
  # dates = "02:00" on an always-on machine.
  system.autoUpgrade = {
    enable = false;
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
