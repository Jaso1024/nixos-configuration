{ config, lib, pkgs, ... }:

{
  options.modules.home.notifications.swaync.enable = lib.mkEnableOption "Sway Notification Center";

  config = lib.mkIf config.modules.home.notifications.swaync.enable {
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
  };
}
