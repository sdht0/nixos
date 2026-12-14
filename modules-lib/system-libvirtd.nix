{
  lib,
  pkgs,
  hostData,
  ...
}:
{
  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore";
    onShutdown = "shutdown";
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    virt-manager
    virt-viewer
    libguestfs
  ];

  users.users = lib.optionalAttrs (hostData.users ? mainuser) {
    ${hostData.users.mainuser.username}.extraGroups = [ "libvirtd" ];
  };
}
