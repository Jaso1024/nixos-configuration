{ config, pkgs, lib, ... }:

{
  home.username = "jaso1024";
  home.homeDirectory = "/home/jaso1024";

  # Common CLI + UI tools
  home.packages = with pkgs; [
    git ripgrep fd jq htop btop tree unzip zip
    wl-clipboard
    fuzzel grim slurp cliphist xfce.thunar swaybg blueman networkmanagerapplet zoom-us codex pavucontrol uv signal-desktop swaynotificationcenter libnotify spotify upower wasistlos
    keepassxc
    ttyper
    nerd-fonts.jetbrains-mono comic-mono
    # libsForQt5.kdenlive  # example GUI app; uncomment if wanted
  ] ++ [
    (pkgs.writeShellScriptBin "toggle-btop" ''
      #!/usr/bin/env bash
      set -euo pipefail
      # Look for kitty window titled exactly "btop"
      addr=$(hyprctl -j clients | jq -r '.[] | select(.class=="kitty" and .title=="btop") | .address' | head -n1)
      if [[ -n "''${addr}" ]]; then
        # Close that specific window if supported; otherwise focus+killactive
        if hyprctl dispatch closewindow address:''${addr} 2>/dev/null; then
          exit 0
        else
          hyprctl dispatch focuswindow address:''${addr} || true
          hyprctl dispatch killactive
        fi
      else
        kitty -T btop -e btop &
      fi
    '')
    (pkgs.writeShellScriptBin "toggle-fuzzel" ''
      #!/usr/bin/env bash
      set -euo pipefail
      if pgrep -x fuzzel >/dev/null; then
        pkill -x fuzzel
      else
        nohup fuzzel >/dev/null 2>&1 &
      fi
    '')
    (pkgs.writeShellScriptBin "nrs" ''
      #!/usr/bin/env bash
      set -euo pipefail
      cd "$HOME/nixos"
      exec sudo nixos-rebuild switch --flake .#nixos --show-trace
    '')
    (pkgs.writeShellScriptBin "typr" ''
      #!/usr/bin/env bash
      exec ttyper "$@"
    '')
    (pkgs.writeShellScriptBin "screenshot-clip" ''
      #!/usr/bin/env bash
      set -euo pipefail
      if grim -g "$(slurp)" - | wl-copy; then
        notify-send "Screenshot" "Selection copied to clipboard" -i camera
      else
        notify-send -u critical "Screenshot failed" "Could not capture selection"
      fi
    '')
    (pkgs.writeShellScriptBin "battery-notifier" ''
      #!/usr/bin/env bash
      set -euo pipefail
      # Read battery info
      bat=$(upower -e | grep -m1 battery || true)
      [ -z "''${bat:-}" ] && exit 0
      info=$(upower -i "$bat")
      percent=$(printf '%s\n' "$info" | awk -F': *' '/percentage/ {gsub(/%/,"",$2); print int($2)}')
      state=$(printf '%s\n' "$info" | awk -F': *' '/state/ {print $2}')
      on_ac=$(printf '%s\n' "$info" | awk -F': *' '/online/ {print $2}' | tail -n1)

      cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/battery-notifier"
      mkdir -p "$cache_dir"
      last_file="$cache_dir/last.state"
      last=""
      [ -f "$last_file" ] && last=$(cat "$last_file")

      notify=false
      level="normal"
      msg=""
      icon=""

      # Only notify when discharging on battery and below 10%
      if [ "$state" = "discharging" ] && [ "$on_ac" != "yes" ] && [ "''${percent}" -lt 10 ]; then
        notify=true
        if [ "''${percent}" -le 5 ]; then
          level="critical"; msg="Critical battery (''${percent}%). Plug in now."; icon="battery-caution"
        else
          level="critical"; msg="Low battery (''${percent}%)."; icon="battery-low"
        fi
      fi

      current_key="''${state}:''${percent}:''${on_ac}"
      # Notify only when crossing thresholds or state changes
      if [ "$current_key" != "$last" ] && [ "$notify" = true ]; then
        notify-send -u "$level" "Battery" "$msg" -i "$icon"
        printf '%s' "$current_key" > "$last_file"
      fi
    '')
  ];

  # Kitty terminal defaults
  programs.kitty = {
    enable = true;
    # Use Monokai Pro (Filter Spectrum) by including it directly from kitty-themes
    extraConfig = ''
      include ${pkgs.kitty-themes}/share/kitty-themes/themes/Monokai_Pro_(Filter_Spectrum).conf
    '';
    font = { name = "Comic Mono"; size = 12; };
    settings = {
      shell = "zsh";
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      cursor_shape = "block";           # Use a block cursor by default
      # Neovide-like smooth cursor trail (Kitty >= 0.37)
      cursor_trail = 12;                  # ms the cursor must be still before a trail anim
      cursor_trail_decay = "0.10 0.30";   # faster .. slower fade (seconds)
      cursor_trail_start_threshold = 2;   # cells cursor must jump before starting trail
      # cursor_trail_color = "none";     # or e.g. "#89b4fa" to color the trail
    };
  };

  # Prefer kitty when apps need a terminal; default browser to Firefox
  home.sessionVariables.TERMINAL = "kitty";
  home.sessionVariables.BROWSER = "firefox";

  # Zsh with some sane defaults
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    oh-my-zsh = {
      enable = true;
      theme = "agnoster";
      # Keep plugins to ones that don't require extra setup
      plugins = [ "git" "sudo" ];
    };
    history.size = 10000;
    history.ignoreDups = true;
    history.share = true;
    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
      nrs = "(cd ~/nixos && sudo nixos-rebuild switch --flake .#nixos --show-trace)";
      wip = "git add . && git commit -m 'wip' && git push";
      cl = "clear";
      gs = "git status";
    };
  };

  # fzf with zsh integration (replaces oh-my-zsh's fzf plugin)
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultOptions = [ "--height 40%" "--layout=reverse" ];
  };

  # Starship prompt with time + battery
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$time$battery$all";
      line_break = { disabled = true; };
      time = {
        disabled = false;
        time_format = "%I:%M %p"; # 12h (e.g., 10:34 PM)
        style = "bold blue";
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
          { threshold = 20; style = "bold red"; }
          { threshold = 50; style = "bold yellow"; }
          { threshold = 100; style = "bold green"; }
        ];
      };
    };
  };

  # Neovim basic enable (plugins can be added later)
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    plugins = with pkgs.vimPlugins; [
      nvim-tree-lua
      nvim-web-devicons
      telescope-nvim
      plenary-nvim
    ];
    extraLuaConfig = ''
      -- Leader as Space
      vim.g.mapleader = ' '

      -- Hide the default intro screen text
      vim.opt.shortmess:append('I')

      -- NvimTree (file explorer) setup and keybind
      require('nvim-tree').setup({
        view = { width = 32 },
        renderer = { icons = { show = { git = false } } },
        hijack_cursor = true,
        respect_buf_cwd = true,
        sync_root_with_cwd = true,
      })
      vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { silent = true, desc = 'Toggle file explorer' })

      -- Telescope basic finders (optional but handy)
      local telescope = require('telescope')
      telescope.setup({ defaults = { mappings = { i = { ["<esc>"] = require('telescope.actions').close } } } })
      vim.keymap.set('n', '<leader>ff', require('telescope.builtin').find_files, { desc = 'Find files' })
      vim.keymap.set('n', '<leader>fg', require('telescope.builtin').live_grep, { desc = 'Live grep' })
    '';
  };

  # Hyprland user-level config: Alt as mod, Caps->Ctrl, a few sane binds
  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    settings = {
      # Global modifier: use Alt instead of Super
      "$mod" = "ALT";

      # Input: ensure Caps works as Control in Wayland session
      input = {
        kb_options = "caps:ctrl_modifier";
      };

      # Basic binds using Alt as the mod
      bind = [
        "$mod, Return, exec, kitty"
        "$mod, Q, killactive"
        "$mod, W, killactive"
        "$mod, E, exec, thunar"
        "$mod, B, exec, blueman-manager"
        "$mod, N, exec, nm-connection-editor"
        "$mod, M, exec, pavucontrol"
        "$mod SHIFT, W, exec, wasistlos"
        "$mod SHIFT, D, exec, swaync-client -t -sw"
        "$mod, T, exec, kitty"
        "$mod, F, fullscreen, 1"
        "$mod, V, togglefloating"
        "$mod, C, exec, cliphist list | fuzzel --dmenu | wl-copy"
        "$mod, Space, exec, toggle-fuzzel"
        "$mod, P, exec, screenshot-clip"
        "$mod SHIFT, S, exec, screenshot-clip"
        "$mod SHIFT, R, exec, hyprctl reload"
        "$mod, I, exec, toggle-btop"

        # Workspace switching Alt+1..9
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
        "$mod, 5, workspace, 5"
        "$mod, 6, workspace, 6"
        "$mod, 7, workspace, 7"
        "$mod, 8, workspace, 8"
        "$mod, 9, workspace, 9"

        # Move active window to workspace Alt+Shift+1..9
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, 4, movetoworkspace, 4"
        "$mod SHIFT, 5, movetoworkspace, 5"
        "$mod SHIFT, 6, movetoworkspace, 6"
        "$mod SHIFT, 7, movetoworkspace, 7"
        "$mod SHIFT, 8, movetoworkspace, 8"
        "$mod SHIFT, 9, movetoworkspace, 9"

        # Focus move with H/J/K/L and arrow keys
        "$mod, H, movefocus, l"
        "$mod, L, movefocus, r"
        "$mod, K, movefocus, u"
        "$mod, J, movefocus, d"
        "$mod, left, movefocus, l"
        "$mod, right, movefocus, r"
        "$mod, up, movefocus, u"
        "$mod, down, movefocus, d"

        # Move window with Alt+Shift+H/J/K/L
        "$mod SHIFT, H, movewindow, l"
        "$mod SHIFT, L, movewindow, r"
        "$mod SHIFT, K, movewindow, u"
        "$mod SHIFT, J, movewindow, d"

        # Resize with Alt+Ctrl + H/J/K/L
        "$mod CTRL, H, resizeactive, -40 0"
        "$mod CTRL, L, resizeactive, 40 0"
        "$mod CTRL, K, resizeactive, 0 -40"
        "$mod CTRL, J, resizeactive, 0 40"
      ];

      # Mouse bindings: Alt + Left drag to move; Alt + Right drag to resize
      bindm = [
        "$mod, mouse:272, movewindow"   # BTN_LEFT
        "$mod, mouse:273, resizewindow" # BTN_RIGHT
      ];

      # Borders & gaps: refined gradient (mauve → sky)
      general = {
        gaps_out = 6;
        border_size = 3;
        "col.active_border" = "rgba(cba6f7ee) rgba(89dcebee) 45deg";
        "col.inactive_border" = "rgba(6c7086cc)";
      };

      # Float/size the btop window launched via kitty -T btop
      windowrulev2 = [
        "float,title:^(btop)$,class:^(kitty)$"
        "center,title:^(btop)$,class:^(kitty)$"
        "size 1000 650,title:^(btop)$,class:^(kitty)$"
        "float,title:^(typr)$,class:^(kitty)$"
        "center,title:^(typr)$,class:^(kitty)$"
        "size 1000 600,title:^(typr)$,class:^(kitty)$"
      ];

      # No bindl entries needed for workspaces; handled above
      
      # Set a custom background (solid color) using swaybg
      exec-once = [
        "swaybg -c '#1e1e2e'"
        "swaync"
        "keepassxc --start-in-tray"
      ];
    };
  };

  # Battery notifier as a user systemd timer
  systemd.user.services.battery-notifier = {
    Unit.Description = "Battery notifier";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.writeShellScript "run-battery-notifier" ''exec battery-notifier''}";
    };
    Install.WantedBy = [ "default.target" ];
  };
  systemd.user.timers.battery-notifier = {
    Unit.Description = "Run battery notifier periodically";
    Timer = {
      OnBootSec = "1m";
      OnUnitActiveSec = "2m";
      Unit = "battery-notifier.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # Sway Notification Center configuration
  xdg.configFile."swaync/config.json".text = ''
    {
      "position": "top-right",
      "layer": "top",
      "timeout": 5000,
      "timeout-low": 3000,
      "timeout-critical": 0,
      "fit-to-screen": true,
      "notification-icons": true,
      "widgets": ["title","notifications","buttons"],
      "widget-config": {
        "title": { "text": "Notifications", "clear-all-button": true },
        "buttons": { "dnd": true, "dismiss-all": true }
      }
    }
  '';
  xdg.configFile."swaync/style.css".text = ''
    * { font-family: "Comic Mono", monospace; }
    .notification { background: rgba(30,30,46,0.95); color: #e0def4; border-radius: 8px; border: 1px solid #6e6a86; }
    .notification.critical { border-color: #f38ba8; }
    .widget-title { background: rgba(30,30,46,0.98); }
    .widget-buttons button { background: #2a2a35; color: #e0def4; border-radius: 6px; }
  '';

  # Catppuccin cursors — Latte (light) with Mauve accent
  home.pointerCursor = {
    name = "Catppuccin-Latte-Mauve-Cursors";
    package = pkgs.catppuccin-cursors.latteMauve;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Ensure Hyprland honors HYPRCURSOR/XCURSOR variables
  home.sessionVariables = {
    XCURSOR_THEME = "Catppuccin-Latte-Mauve-Cursors";
    XCURSOR_SIZE = "24";
    HYPRCURSOR_THEME = "Catppuccin-Latte-Mauve";
    HYPRCURSOR_SIZE = "24";
  };

  # Fuzzel launcher configuration
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=12";
        terminal = "kitty";
        layer = "overlay";
      };
      colors = {
        background = "1e1e2eee";
        text = "e0def4ff";
        match = "9ccfd8ff";
        selection = "2a2a35ff";
        selection-text = "e0def4ff";
        border = "6e6a86ff";
      };
    };
  };

  # Fonts commonly used in terminals/UI
  fonts.fontconfig.enable = true;

  # Ensure XDG dirs exist
  xdg.enable = true;
  # Chill btop look: TTY-like colors, simple block graphs, slower refresh
  xdg.configFile."btop/btop.conf".text = ''
    # btop.conf — managed by Home Manager
    # A calmer, htop-like look
    color_theme = "TTY"
    theme_background = False
    truecolor = True
    rounded_corners = False
    graph_symbol = "block"
    proc_gradient = False
    update_ms = 1500
  '';

  # Default handlers for opening links and HTML
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "firefox.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
      "x-scheme-handler/ftp" = [ "firefox.desktop" ];
      "application/x-keepass2" = [ "org.keepassxc.KeePassXC.desktop" ];
    };
  };

  # Required by Home Manager
  home.stateVersion = "24.11";
}
