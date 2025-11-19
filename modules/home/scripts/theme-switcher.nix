{ config, lib, pkgs, ... }:

{
  options.modules.home.scripts.theme-switcher.enable = lib.mkEnableOption "Dark/Light theme switcher scripts";

  config = lib.mkIf config.modules.home.scripts.theme-switcher.enable {
    home.packages = [
      (pkgs.writeShellScriptBin "dark" ''
        #!/usr/bin/env bash
        set -euo pipefail

        THEME_GTK="Catppuccin-Mocha-Compact-Mauve-Dark"
        ICON_THEME="Papirus-Dark"

        # Update GTK 3.0 settings
        GTK3_CONFIG="$HOME/.config/gtk-3.0/settings.ini"
        if [[ -f "$GTK3_CONFIG" ]]; then
          ${pkgs.gnused}/bin/sed -i "s/^gtk-theme-name=.*/gtk-theme-name=$THEME_GTK/" "$GTK3_CONFIG"
          ${pkgs.gnused}/bin/sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=$ICON_THEME/" "$GTK3_CONFIG"

          # Add or update dark preference
          if grep -q "^gtk-application-prefer-dark-theme=" "$GTK3_CONFIG"; then
            ${pkgs.gnused}/bin/sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=true/" "$GTK3_CONFIG"
          else
            echo "gtk-application-prefer-dark-theme=true" >> "$GTK3_CONFIG"
          fi
        fi

        # Update GTK 4.0 settings
        GTK4_CONFIG="$HOME/.config/gtk-4.0/settings.ini"
        if [[ -f "$GTK4_CONFIG" ]]; then
          ${pkgs.gnused}/bin/sed -i "s/^gtk-theme-name=.*/gtk-theme-name=$THEME_GTK/" "$GTK4_CONFIG"
          ${pkgs.gnused}/bin/sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=$ICON_THEME/" "$GTK4_CONFIG"

          # Add or update dark preference
          if grep -q "^gtk-application-prefer-dark-theme=" "$GTK4_CONFIG"; then
            ${pkgs.gnused}/bin/sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=true/" "$GTK4_CONFIG"
          else
            echo "gtk-application-prefer-dark-theme=true" >> "$GTK4_CONFIG"
          fi
        fi

        # Update Obsidian theme (per-vault setting)
        OBSIDIAN_VAULT="$HOME/Documents/code/everything"
        OBSIDIAN_APPEARANCE="$OBSIDIAN_VAULT/.obsidian/appearance.json"
        if [[ -f "$OBSIDIAN_APPEARANCE" ]]; then
          # Use jq to set theme to "obsidian" (dark theme)
          TEMP_FILE=$(mktemp)
          ${pkgs.jq}/bin/jq '. + {"theme": "obsidian"}' "$OBSIDIAN_APPEARANCE" > "$TEMP_FILE"
          mv "$TEMP_FILE" "$OBSIDIAN_APPEARANCE"
        elif [[ -d "$OBSIDIAN_VAULT/.obsidian" ]]; then
          # Create appearance.json if it doesn't exist
          echo '{"theme":"obsidian"}' > "$OBSIDIAN_APPEARANCE"
        fi

        # Try using gsettings if available (for apps that prefer it)
        if command -v gsettings >/dev/null 2>&1; then
          gsettings set org.gnome.desktop.interface gtk-theme "$THEME_GTK" 2>/dev/null || true
          gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME" 2>/dev/null || true
          gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
        fi

        notify-send "Theme" "Switched to Dark mode\nFirefox/Obsidian may need restart" -i preferences-desktop-theme 2>/dev/null || true
        echo "Switched to dark mode (Catppuccin Mocha)"
        echo "  Note: Firefox and Obsidian may need to be restarted to pick up changes"
      '')
      (pkgs.writeShellScriptBin "light" ''
        #!/usr/bin/env bash
        set -euo pipefail

        THEME_GTK="Catppuccin-Latte-Compact-Mauve-Light"
        ICON_THEME="Papirus"

        # Update GTK 3.0 settings
        GTK3_CONFIG="$HOME/.config/gtk-3.0/settings.ini"
        if [[ -f "$GTK3_CONFIG" ]]; then
          ${pkgs.gnused}/bin/sed -i "s/^gtk-theme-name=.*/gtk-theme-name=$THEME_GTK/" "$GTK3_CONFIG"
          ${pkgs.gnused}/bin/sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=$ICON_THEME/" "$GTK3_CONFIG"

          # Add or update dark preference (set to false for light mode)
          if grep -q "^gtk-application-prefer-dark-theme=" "$GTK3_CONFIG"; then
            ${pkgs.gnused}/bin/sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=false/" "$GTK3_CONFIG"
          else
            echo "gtk-application-prefer-dark-theme=false" >> "$GTK3_CONFIG"
          fi
        fi

        # Update GTK 4.0 settings
        GTK4_CONFIG="$HOME/.config/gtk-4.0/settings.ini"
        if [[ -f "$GTK4_CONFIG" ]]; then
          ${pkgs.gnused}/bin/sed -i "s/^gtk-theme-name=.*/gtk-theme-name=$THEME_GTK/" "$GTK4_CONFIG"
          ${pkgs.gnused}/bin/sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=$ICON_THEME/" "$GTK4_CONFIG"

          # Add or update dark preference (set to false for light mode)
          if grep -q "^gtk-application-prefer-dark-theme=" "$GTK4_CONFIG"; then
            ${pkgs.gnused}/bin/sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=false/" "$GTK4_CONFIG"
          else
            echo "gtk-application-prefer-dark-theme=false" >> "$GTK4_CONFIG"
          fi
        fi

        # Update Obsidian theme (per-vault setting)
        OBSIDIAN_VAULT="$HOME/Documents/code/everything"
        OBSIDIAN_APPEARANCE="$OBSIDIAN_VAULT/.obsidian/appearance.json"
        if [[ -f "$OBSIDIAN_APPEARANCE" ]]; then
          # Use jq to set theme to "moonstone" (light theme)
          TEMP_FILE=$(mktemp)
          ${pkgs.jq}/bin/jq '. + {"theme": "moonstone"}' "$OBSIDIAN_APPEARANCE" > "$TEMP_FILE"
          mv "$TEMP_FILE" "$OBSIDIAN_APPEARANCE"
        elif [[ -d "$OBSIDIAN_VAULT/.obsidian" ]]; then
          # Create appearance.json if it doesn't exist
          echo '{"theme":"moonstone"}' > "$OBSIDIAN_APPEARANCE"
        fi

        # Try using gsettings if available (for apps that prefer it)
        if command -v gsettings >/dev/null 2>&1; then
          gsettings set org.gnome.desktop.interface gtk-theme "$THEME_GTK" 2>/dev/null || true
          gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME" 2>/dev/null || true
          gsettings set org.gnome.desktop.interface color-scheme default 2>/dev/null || true
        fi

        notify-send "Theme" "Switched to Light mode\nFirefox/Obsidian may need restart" -i preferences-desktop-theme 2>/dev/null || true
        echo "Switched to light mode (Catppuccin Latte)"
        echo "  Note: Firefox and Obsidian may need to be restarted to pick up changes"
      '')
    ];
  };
}
