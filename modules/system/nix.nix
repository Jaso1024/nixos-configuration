{ config, lib, pkgs, ... }:

{
  options.modules.system.nix.enable = lib.mkEnableOption "Nix package manager configuration";

  config = lib.mkIf config.modules.system.nix.enable {
    # Nix settings
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      sandbox = true;
      warn-dirty = true;
      allow-import-from-derivation = false;
    };

    nixpkgs.config.allowUnfree = true;
  };
}
