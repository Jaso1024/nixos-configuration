{ config, lib, pkgs, ... }:

{
  options.modules.home.shell.cli-tools.enable = lib.mkEnableOption "CLI tools and utilities";

  config = lib.mkIf config.modules.home.shell.cli-tools.enable {
    home.packages = with pkgs; [
      git
      ripgrep
      fd
      jq
      htop
      btop
      fastfetch
      tree
      unzip
      zip
      trash-cli
      yazi
      ttyper
      wev
    ];
  };
}
