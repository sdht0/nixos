{
  hostData,
  ...
}:
{
  power.ups = {
    enable = true;
    mode = "netserver";

    ups.cyberpower = {
      driver = "usbhid-ups";
      port = "auto";
      description = "CyberPower CP1500PFCLCDa";
      directives = [
        "vendorid = 0764"
        "productid = 0601"
        "pollinterval = 5"
        "ignorelb"
        "override.battery.charge.low = 20"
        "override.battery.runtime.low = 300"
      ];
    };

    upsd.listen = [
      {
        address = "127.0.0.1";
        port = 3493;
      }
      {
        address = "192.168.88.200";
        port = 3493;
      }
    ];

    users = {
      upsmon = {
        passwordFile = "${hostData.secretsDir}/nut-upsmon.key";
        upsmon = "primary";
      };
      haos = {
        passwordFile = "${hostData.secretsDir}/nut-haos.key";
        upsmon = "secondary";
      };
    };

    upsmon.monitor.cyberpower = {
      system = "cyberpower@localhost";
      powerValue = 1;
      user = "upsmon";
      type = "primary";
    };
  };

  # Ensure br0 has 192.168.88.200 before upsd binds to it
  systemd.services.upsd = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  };
}
