{ config, lib, pkgs, ... }:

let
  # Override gemini-cli to version 0.17.1
  gemini-cli-latest = pkgs.gemini-cli.overrideAttrs (finalAttrs: previousAttrs:
    let
      version = "0.17.1";
      src = pkgs.fetchFromGitHub {
        owner = "google-gemini";
        repo = "gemini-cli";
        rev = "v${version}";
        hash = "sha256-zfORrAMVozHiUawWiy3TMT+pjEaRJ/DrHeDFPJiCp38=";
      };
    in rec {
      inherit version src;
      npmDepsHash = "sha256-dKaKRuHzvNJgi8LP4kKsb68O5k2MTqblQ+7cjYqLqs0=";
      npmDeps = pkgs.fetchNpmDeps {
        inherit src;
        hash = npmDepsHash;
      };
    }
  );

  claude-code-latest = pkgs.claude-code.overrideAttrs (finalAttrs: previousAttrs: rec {
    version = "2.1.27";
    src = pkgs.fetchzip {
      url = "https://registry.npmjs.org/@anthropic-ai/claude-code/-/claude-code-${version}.tgz";
      hash = "sha256-Y1LBBBXtr7vlGC1vDox3jW+6N+U5MgNpFKsl+BhpHgE=";
    };
    npmDepsHash = "sha256-/5Qh99vAcTiFz6FrzJgm26RserqxVjLYqOOx5q5hkgc=";
  });
in
{
  options.modules.home.development.ai-tools.enable = lib.mkEnableOption "AI development tools";

  config = lib.mkIf config.modules.home.development.ai-tools.enable {
    home.packages = [
      pkgs.codex
      gemini-cli-latest
      claude-code-latest
    ];
  };
}
