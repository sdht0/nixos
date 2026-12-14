{ ... }:
{
  boot.kernelModules = [ "br_netfilter" ];
  boot.kernel.sysctl = {
    "net.bridge.bridge-nf-call-iptables" = 0;
    "net.bridge.bridge-nf-call-ip6tables" = 0;
    "net.bridge.bridge-nf-call-arptables" = 0;
  };

  networking.networkmanager.ensureProfiles.profiles = {
    br0 = {
      connection = {
        id = "br0";
        type = "bridge";
        interface-name = "br0";
        autoconnect = true;
      };
      bridge = {
        stp = false;
      };
      ipv4 = {
        method = "auto";
      };
      ipv6 = {
        method = "auto";
      };
    };

    br0-enp191s0 = {
      connection = {
        id = "br0-enp191s0";
        type = "ethernet";
        interface-name = "enp191s0";
        master = "br0";
        slave-type = "bridge";
        autoconnect = true;
        autoconnect-priority = 100;
      };
    };
  };
}
