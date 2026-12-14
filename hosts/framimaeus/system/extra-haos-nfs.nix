{ hostData, ... }:
let
  uid = toString hostData.users.mainuser.uid;
  gid = toString hostData.users.mainuser.gid;
in
{
  services.nfs.server = {
    enable = true;
    exports = ''
      /opt/mnt/docker/haos 192.168.88.0/24(rw,sync,no_subtree_check,all_squash,anonuid=${uid},anongid=${gid})
    '';
  };
}
