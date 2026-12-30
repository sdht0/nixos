{ lib }:
rec {
  deepMerge_f = list: builtins.foldl' (merged: new: lib.recursiveUpdate merged new) { } list;

  # Creates systemd-tmpfiles L+ symlink rules from a list [{ link = ...; dest = ...; } ...]
  tmpfilesLinks_f =
    homeDirectory: list:
    map (
      { link, dest }:
      let
        src = if lib.hasPrefix "/" link then link else "${homeDirectory}/${link}";
        target = if lib.hasPrefix "/" dest then dest else "${homeDirectory}/${dest}";
      in
      "L+ ${src} - - - - ${target}"
    ) list;

  autostartApplication_f = app: {
    link = ".config/autostart/${app}";
    dest = "/run/current-system/sw/share/applications/${app}";
  };

  extraScript_f = name: text: {
    "extra-setup/${name}".text = ''
      toRun() {
        ${text}
      }
    '';
  };

  filesInDir_f = dir: lib.optionalAttrs (builtins.pathExists dir) (builtins.readDir dir);

  nixFilesInDir_f =
    dir:
    lib.attrsets.mapAttrsToList (name: _: dir + "/${name}") (
      lib.filterAttrs (n: _: lib.hasSuffix ".nix" n) (filesInDir_f dir)
    );

  hostsInDir_f = dir: lib.filterAttrs (host: _: builtins.pathExists (dir + "/${host}/host-data.nix")) (lib.optionalAttrs (builtins.pathExists dir) (builtins.readDir dir));
}
