{
  hostData,
  pkgs,
  ...
}:
{
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "usbhid"
    "uas"
    "sd_mod"
  ];
  boot.kernelParams = [
    # Disable IOMMU translation for performance/stability with large memory maps
    "iommu=pt"

    # TTM settings
    # 26214400 pages * 4KB/page = ~100GB
    # 15728640 pages * 4KB/page = ~60GB
    "ttm.pages_limit=26214400"
    "ttm.page_pool_size=15728640"

    # Prevent USB autosuspend from dropping TerraMaster ZFS DAS enclosure
    "usbcore.autosuspend=-1"
  ];

  # Keep TerraMaster ASM107x hub (174c:2074) and TDAS drive bridges (0480:a006) awake
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="174c", ATTR{idProduct}=="2074", ATTR{power/control}="on"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0480", ATTR{idProduct}=="a006", ATTR{power/control}="on"
  '';
  boot.initrd.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  boot.kernelPackages = pkgs.linuxPackages_6_18;
  boot.zfs.package = pkgs.zfs_2_4;

  boot.initrd.secrets."${hostData.zfsKeyFile}" = hostData.zfsKeyFile;

  fileSystems."/boot" = {
    device = "/dev/disk/by-partlabel/BOOT";
    fsType = "vfat";
    options = [
      "fmask=0177"
      "dmask=0077"
    ];
  };
  fileSystems."/" = {
    device = "zroot/nixos";
    fsType = "zfs";
    options = [ "zfsutil" ];
  };
  fileSystems."/home" = {
    device = "zroot/home";
    fsType = "zfs";
    options = [ "zfsutil" ];
  };
  swapDevices = [ ];

  system.stateVersion = "25.05";
}
