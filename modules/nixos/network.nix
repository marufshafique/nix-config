{ ... }:
{
  networking.hostName = "nixos"; # Define your hostname.

  networking.enableIPv6 = true;
  networking.networkmanager.enable = true;

  networking.tempAddresses = "disabled";

  networking.nameservers = [
    "1.1.1.1"
    "8.8.8.8"
  ];

  networking.firewall = {
    enable = true;
    checkReversePath = false;
    trustedInterfaces = [ "docker0" ];
    # Extra safety net: Force NixOS to let iptables handle forward actions
    # NOTE: interface is wlp16s0 on this machine (enp15s0 is down). The old
    # second rule referenced nonexistent `wlan0`, so the RELATED,ESTABLISHED
    # return path never matched - fixed to wlp16s0.
    extraCommands = ''
      iptables -A FORWARD -i docker0 -o wlp16s0 -j ACCEPT
      iptables -A FORWARD -i wlp16s0 -o docker0 -m state --state RELATED,ESTABLISHED -j ACCEPT
    '';
  };

  networking.nat = {
    enable = true;
    internalInterfaces = [ "docker0" ];
    externalInterface = "wlp16s0";
  };
}
