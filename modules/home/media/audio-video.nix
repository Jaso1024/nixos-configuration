{ config, lib, pkgs, ... }:

{
  options.modules.home.media.audio-video.enable = lib.mkEnableOption "Audio and video applications";

  config = lib.mkIf config.modules.home.media.audio-video.enable {
    home.packages = [
      pkgs.spotify
      pkgs.steam
    ];
  };
}
