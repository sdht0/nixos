{ hostData, ... }:
{
  hardware.rtl-sdr.enable = true;
  users.users.${hostData.users.mainuser.username}.extraGroups = [ "plugdev" ];
}
