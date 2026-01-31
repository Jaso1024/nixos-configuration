{ config, lib, pkgs, ... }:

let
  # Override codex to version 0.63.0
  codex-latest = pkgs.codex.overrideAttrs (finalAttrs: previousAttrs: rec {
    version = "0.63.0";
    src = pkgs.fetchFromGitHub {
      owner = "openai";
      repo = "codex";
      rev = "rust-v${version}";
      hash = "sha256-CWISGlSpS0A2yuXNC11L+5iT5Z9heHqkcIGQDJoUWFE=";
    };
    cargoHash = "sha256-S6KCJ/b2fY8ydCoR+BfhEV4bbcgwQ6V0xHA9Mbl87jo=";
    cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
      inherit src;
      sourceRoot = "source/codex-rs";
      hash = "sha256-S6KCJ/b2fY8ydCoR+BfhEV4bbcgwQ6V0xHA9Mbl87jo=";
    };
  });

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

  # Override claude-code to version 2.0.51
  claude-code-latest = pkgs.claude-code.overrideAttrs (finalAttrs: previousAttrs: rec {
    version = "2.0.51";
    src = pkgs.fetchzip {
      url = "https://registry.npmjs.org/@anthropic-ai/claude-code/-/claude-code-${version}.tgz";
      hash = "sha256-rfJZaACY+Kbm+0lWOPwAfl/x2yFxskLKZpJJhqlccSY=";
    };
    npmDepsHash = "sha256-/5Qh99vAcTiFz6FrzJgm26RserqxVjLYqOOx5q5hkgc=";
  });
in
{
  options.modules.home.development.ai-tools.enable = lib.mkEnableOption "AI development tools";

  config = lib.mkIf config.modules.home.development.ai-tools.enable {
    home.packages = [
      codex-latest
      gemini-cli-latest
      claude-code-latest
    ];
  };
}
