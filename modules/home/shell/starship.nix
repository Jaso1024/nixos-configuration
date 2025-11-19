{ config, lib, pkgs, ... }:

{
  options.modules.home.shell.starship.enable = lib.mkEnableOption "Starship prompt";

  config = lib.mkIf config.modules.home.shell.starship.enable {
    programs.starship = {
      enable = true;
      settings = {
        add_newline = false;
        format = "$nix_shell$env_var$time$battery$directory$character";
        line_break = { disabled = true; };
        time = {
          disabled = false;
          time_format = "%I:%M %p";
          style = "blue";
          format = "[$time]($style) ";
        };
        battery = {
          disabled = false;
          full_symbol = "";
          charging_symbol = "";
          discharging_symbol = "";
          unknown_symbol = "";
          empty_symbol = "";
          format = "[$percentage]($style) ";
          display = [
            { threshold = 20; style = "red"; }
            { threshold = 50; style = "yellow"; }
            { threshold = 100; style = "green"; }
          ];
        };
        nix_shell = {
          disabled = false;
          format = "[(ns)]($style) ";
          style = "cyan";
        };
        env_var = {
          VIRTUAL_ENV = {
            format = "[(venv) ](yellow)";
          };
        };
        # Disable all language version indicators
        package = { disabled = true; };
        python = { disabled = true; };
        nodejs = { disabled = true; };
        rust = { disabled = true; };
        golang = { disabled = true; };
        java = { disabled = true; };
        ruby = { disabled = true; };
        php = { disabled = true; };
      };
    };
  };
}
