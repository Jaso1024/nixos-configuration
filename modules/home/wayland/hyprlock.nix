{ config, lib, pkgs, ... }:

{
  options.modules.home.wayland.hyprlock.enable = lib.mkEnableOption "Hyprlock screen locker";

  config = lib.mkIf config.modules.home.wayland.hyprlock.enable {
    xdg.configFile."hypr/hyprlock.conf".text = ''
      general {
        hide_cursor = true
        grace = 2
        no_fade_in = true
      }

      background {
        # Completely black screen
        color = rgba(0,0,0,1.0)
      }

      input-field {
        size = 360, 50
        outline_thickness = 1
        dots_size = 0            # hide dots; nothing visible while typing
        dots_spacing = 0.40
        dots_center = true
        outer_color = rgba(0,0,0,1.0)  # black border on black bg (invisible)
        inner_color = rgba(0,0,0,1.0)  # fully black field
        font_color  = rgba(0,0,0,1.0)  # typed chars invisible
        placeholder_text = ""
        rounding = 0
        shadow_size = 0
        position = 0, 0
        halign = center
        valign = center
      }
    '';
  };
}
