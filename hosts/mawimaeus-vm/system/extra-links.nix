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
    "d ${home}/.config/autostart 0755 - - -"
    "d ${home}/.local/share/applications 0755 - - -"
    "z ${home}/.config/dotfiles.safe/ssh/id_ed25519 0400 - - -"
  ]
  ++ lib'.tmpfilesLinks_f home (
    [
      {
        link = ".config/autostart/ssh-add.sh.desktop";
        dest = "${dotfiles}/scripts/ssh-agent/ssh-add.sh.desktop";
      }
      {
        link = ".ssh/config";
        dest = "${dotfiles}.safe/ssh/config";
      }
      {
        link = ".ssh/id_ed25519";
        dest = "${dotfiles}.safe/ssh/id_ed25519";
      }
      {
        link = ".ssh/id_ed25519.pub";
        dest = "${dotfiles}.safe/ssh/id_ed25519.pub";
      }
      {
        link = ".local/share/applications/ff2nix.desktop";
        dest = "${dotfiles}.safe/apps/ff2nix.desktop";
      }
    ]
    ++ (map lib'.autostartApplication_f [
      "org.kde.yakuake.desktop"
      "aw-qt.desktop"
    ])
  );
}
