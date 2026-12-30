{ lib, ... }:
{
  services.earlyoom.enable = true;
  systemd.oomd.enable = false;

  zramSwap = {
    enable = lib.mkDefault false;
    algorithm = "zstd";
    memoryPercent = 25;
  };
}
