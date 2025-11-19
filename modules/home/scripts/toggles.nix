{ config, lib, pkgs, ... }:

{
  options.modules.home.scripts.toggles.enable = lib.mkEnableOption "Toggle utility scripts";

  config = lib.mkIf config.modules.home.scripts.toggles.enable {
    home.packages = [
      (pkgs.writeShellScriptBin "toggle-btop" ''
        #!/usr/bin/env bash
        set -euo pipefail
        addr=$(hyprctl -j clients | jq -r '.[] | select(.class=="kitty" and .title=="btop") | .address' | head -n1)
        if [[ -n "''${addr}" ]]; then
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
      (pkgs.writeShellScriptBin "toggle-yazi" ''
        #!/usr/bin/env bash
	set -euo pipefail
	addr=$(hyprctl -j clients | jq -r '.[] | select(.class=="kitty" and .title=="yazi") | .address' | head -n1)
	if [[ -n "''${addr}" ]]; then
	  if hyprctl dispatch closewindow address:''${addr} 2>/dev/null; then
	    exit 0
	  else
	    hyprctl dispatch focuswindow address:''${addr} || true
	    hyprctl dispatch killactive
	  fi
	else
	  kitty -T yazi -e yazi &
	fi
      '')
      (pkgs.writeShellScriptBin "toggle-obsidian-note" ''
        #!/usr/bin/env bash
        set -euo pipefail
        addr=$(hyprctl -j clients | jq -r '.[] | select(.class=="obsidian") | .address' | head -n1)
        if [[ -n "''${addr}" ]]; then
          if hyprctl dispatch closewindow address:''${addr} 2>/dev/null; then
            exit 0
          else
            hyprctl dispatch focuswindow address:''${addr} || true
            hyprctl dispatch killactive
          fi
        else
          if command -v xdg-open >/dev/null 2>&1; then
            xdg-open 'obsidian://new' >/dev/null 2>&1 &
          elif command -v obsidian >/dev/null 2>&1; then
            obsidian 'obsidian://new' >/dev/null 2>&1 &
          else
            obsidian >/dev/null 2>&1 &
          fi
        fi
      '')
      (pkgs.writeShellScriptBin "toggle-blue" ''
        #!/usr/bin/env bash
        set -euo pipefail
        lat="''${WLSUNSET_LAT:-40.7128}"
        lon="''${WLSUNSET_LON:--74.0060}"
        tnight="''${WLSUNSET_TEMP_NIGHT:-5600}"
        tday="''${WLSUNSET_TEMP_DAY:-6500}"

        if pgrep -x wlsunset >/dev/null; then
          pkill -x wlsunset || true
          notify-send "Blue light" "Filter OFF" -i display-brightness-symbolic 2>/dev/null || true
        else
          nohup wlsunset -l "''${lat}" -L "''${lon}" -t "''${tnight}" -T "''${tday}" >/dev/null 2>&1 &
          notify-send "Blue light" "Filter ON (''${tnight}K night)" -i display-brightness-symbolic 2>/dev/null || true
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
      (pkgs.writeShellScriptBin "battery-notifier" ''
        #!/usr/bin/env bash
        set -euo pipefail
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

        if [ "$state" = "discharging" ] && [ "$on_ac" != "yes" ] && [ "''${percent}" -lt 10 ]; then
          notify=true
          if [ "''${percent}" -le 5 ]; then
            level="critical"; msg="Critical battery (''${percent}%). Plug in now."; icon="battery-caution"
          else
            level="critical"; msg="Low battery (''${percent}%)."; icon="battery-low"
          fi
        fi

        current_key="''${state}:''${percent}:''${on_ac}"
        if [ "$current_key" != "$last" ] && [ "$notify" = true ]; then
          notify-send -u "$level" "Battery" "$msg" -i "$icon"
          printf '%s' "$current_key" > "$last_file"
        fi
      '')
    ];
  };
}
