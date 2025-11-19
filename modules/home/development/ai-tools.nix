{ config, lib, pkgs, ... }:

let
  # Override codex to version 0.58.0
  codex-latest = pkgs.codex.overrideAttrs (finalAttrs: previousAttrs: rec {
    version = "0.58.0";
    src = pkgs.fetchFromGitHub {
      owner = "openai";
      repo = "codex";
      rev = "rust-v${version}";
      hash = "sha256-CY9ai6Ia6bixACEIIWc85DqFDUf31zMnVJTqkVQArDs=";
    };
    cargoHash = "sha256-FqGgHzq9JhegpRQEpOGtTmdnfypOeIlE43SdWs1/ddM=";
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      sourceRoot = "source/codex-rs";
      hash = "sha256-FqGgHzq9JhegpRQEpOGtTmdnfypOeIlE43SdWs1/ddM=";
    };
  });
in
{
  options.modules.home.development.ai-tools.enable = lib.mkEnableOption "AI development tools";

  config = lib.mkIf config.modules.home.development.ai-tools.enable {
    home.packages = [ codex-latest ];
  };
}
