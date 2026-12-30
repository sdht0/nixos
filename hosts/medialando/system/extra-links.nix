{
  hostData,
  lib',
  ...
}:
let
  user = hostData.users.mainuser.username;
  home = "/home/${user}";
  dotfiles = ".config/dotfiles";
in
{
  systemd.user.tmpfiles.users.${user}.rules = [
    "d ${home}/.ssh 0700 - - -"
  ]
  ++ lib'.tmpfilesLinks_f home [
    {
      link = ".ssh/authorized_hosts";
      dest = "${dotfiles}.safe/ssh/authorized_hosts";
    }
  ];
}
