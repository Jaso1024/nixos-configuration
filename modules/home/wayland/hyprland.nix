{ config, lib, pkgs, ... }:

{
  options.modules.home.wayland.hyprland.enable = lib.mkEnableOption "Hyprland window manager";

  config = lib.mkIf config.modules.home.wayland.hyprland.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      xwayland.enable = true;
      settings = {
        xwayland = { force_zero_scaling = true; };
        monitor = [
          "eDP-1,preferred,auto,1.25"
          ",preferred,auto,1.25"
        ];
        "$mod" = "ALT";

        input = {
          kb_options = "caps:ctrl_modifier";
        };

        bind = [
          "$mod, Return, exec, kitty"
          "$mod, Q, killactive"
          "$mod, W, killactive"
          "$mod, E, exec, toggle-yazi"
          "$mod, B, exec, blueman-manager"
          "$mod, N, exec, nm-connection-editor"
          "$mod, M, exec, pavucontrol"
          "$mod SHIFT, W, exec, wasistlos"
          "$mod, T, exec, kitty"


	  "$mod, L, exec, hyprlock"
          "$mod, F, fullscreen, 1"
          "$mod, V, togglefloating"
          "$mod, C, exec, cliphist list | fuzzel --dmenu | wl-copy"
          "$mod, Space, exec, toggle-fuzzel"
          "$mod, P, exec, screenshot-clip"
          "$mod SHIFT, S, exec, screenshot-clip"
          "$mod SHIFT, R, exec, hyprctl reload"
          "$mod, I, exec, toggle-btop"
          "$mod, O, exec, toggle-obsidian-note"
          "$mod, U, exec, toggle-blue"

          "$mod, 1, workspace, 1"
          "$mod, 2, workspace, 2"
          "$mod, 3, workspace, 3"
          "$mod, 4, workspace, 4"
          "$mod, 5, workspace, 5"
          "$mod, 6, workspace, 6"
          "$mod, 7, workspace, 7"
          "$mod, 8, workspace, 8"
          "$mod, 9, workspace, 9"

          "$mod SHIFT, 1, movetoworkspace, 1"
          "$mod SHIFT, 2, movetoworkspace, 2"
          "$mod SHIFT, 3, movetoworkspace, 3"
          "$mod SHIFT, 4, movetoworkspace, 4"
          "$mod SHIFT, 5, movetoworkspace, 5"
          "$mod SHIFT, 6, movetoworkspace, 6"
          "$mod SHIFT, 7, movetoworkspace, 7"
          "$mod SHIFT, 8, movetoworkspace, 8"
          "$mod SHIFT, 9, movetoworkspace, 9"

          "$mod, H, movefocus, l"
          "$mod, K, movefocus, u"
          "$mod, J, movefocus, d"
          "$mod, left, movefocus, l"
          "$mod, right, movefocus, r"
          "$mod, up, movefocus, u"
          "$mod, down, movefocus, d"

          "$mod SHIFT, H, movewindow, l"
          "$mod SHIFT, L, movewindow, r"
          "$mod SHIFT, K, movewindow, u"
          "$mod SHIFT, J, movewindow, d"

          "$mod CTRL, H, resizeactive, -40 0"
          "$mod CTRL, L, resizeactive, 40 0"
          "$mod CTRL, K, resizeactive, 0 -40"
          "$mod CTRL, J, resizeactive, 0 40"

          ", XF86AudioMute,        exec, wpctl set-mute   @DEFAULT_AUDIO_SINK@ toggle"
          ", XF86AudioMicMute,     exec, wpctl set-mute   @DEFAULT_AUDIO_SOURCE@ toggle"
          ", XF86AudioPlay,        exec, playerctl play-pause"
          ", XF86AudioNext,        exec, playerctl next"
          ", XF86AudioPrev,        exec, playerctl previous"
        ];

        binde = [
          ", XF86MonBrightnessUp,   exec, brightnessctl set +5%"
          ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
          ", XF86AudioRaiseVolume,  exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioLowerVolume,  exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ];

        # Mouse bindings: Alt + Left drag to move; Alt + Right drag to resize
        bindm = [
          "$mod, mouse:272, movewindow"
          "$mod, mouse:273, resizewindow"
        ];

        # Borders & gaps: refined gradient (mauve -> sky)
        general = {
          gaps_out = 6;
          border_size = 3;
          "col.active_border" = "rgba(cba6f7ee) rgba(89dcebee) 45deg";
          "col.inactive_border" = "rgba(6c7086cc)";
        };

        windowrulev2 = [
          "float,title:^(btop)$,class:^(kitty)$"
          "center,title:^(btop)$,class:^(kitty)$"
          "size 1000 650,title:^(btop)$,class:^(kitty)$"
          "float,title:^(typr)$,class:^(kitty)$"
          "center,title:^(typr)$,class:^(kitty)$"
          "size 1000 600,title:^(typr)$,class:^(kitty)$"

	  "float,class:^(obsidian)$"
          "center,class:^(obsidian)$"
          "size 1000 700,class:^(obsidian)$"
        ];

        exec-once = [
          "sleep 1 && swaybg -i $HOME/nixos/bg.jpg -m fill"
          "keepassxc --start-in-tray"
          "hypridle"
        ];
      };
    };
  };
}
