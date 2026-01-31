{ config, lib, pkgs, ... }:

{
  options.modules.home.development.c-cpp.enable = lib.mkEnableOption "C/C++ development tools";

  config = lib.mkIf config.modules.home.development.c-cpp.enable {
    home.packages = with pkgs; [
      gcc
      clang-tools  
      cmake
      gnumake
      gdb
      pkg-config
      autoconf
      automake
      libtool
    ];
  };
}
