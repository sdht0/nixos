{
  pkgs,
  hostData,
  ...
}:
{
  systemd.timers."update-netflow-geoip" = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "monthly";
      Persistent = true;
      Unit = "update-netflow-geoip.service";
    };
  };

  systemd.services."update-netflow-geoip" = {
    path = with pkgs; [
      coreutils
      curl
      python3
    ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash /opt/mnt/xScripts/docker/netflow/update-geoip.sh";
      User = hostData.users.mainuser.username;
    };
  };
}
