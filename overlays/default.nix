{ config, pkgs, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      yt-dlp = prev.yt-dlp.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./files/yt-dlp-enhance.patch ];
      });
    })
  ];
  # ++ (import ./kde.nix args)
}
