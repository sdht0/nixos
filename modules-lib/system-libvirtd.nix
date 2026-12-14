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

/*
HAOS VM setup commands used on framimaeus:

  cd /opt/mnt/vms
  curl -fLO https://github.com/home-assistant/operating-system/releases/download/18.4/haos_ova-18.4.qcow2.xz
  xz -d haos_ova-18.4.qcow2.xz
  mv haos_ova-18.4.qcow2 haos.qcow2
  qemu-img resize haos.qcow2 64G

  virt-install \
    --connect qemu:///system \
    --name haos \
    --description 'Home Assistant OS' \
    --osinfo linux2022 \
    --ram 4096 \
    --vcpus 2 \
    --disk path=/opt/mnt/vms/haos.qcow2,bus=virtio \
    --network bridge=br0,model=virtio \
    --boot uefi \
    --graphics vnc,listen=127.0.0.1 \
    --noautoconsole \
    --import

Useful management commands:
  virsh --connect qemu:///system list --all
  virsh --connect qemu:///system start haos
  virsh --connect qemu:///system shutdown haos
  virsh --connect qemu:///system domifaddr haos --source arp
*/
