{ config, lib, pkgs, ... }:

{
  options.modules.home.development.rust.enable = lib.mkEnableOption "Rust development tools";

  config = lib.mkIf config.modules.home.development.rust.enable {
    home.packages = [ pkgs.rustup ];

    home.sessionPath = [ "$HOME/.cargo/bin" ];
  };
}
