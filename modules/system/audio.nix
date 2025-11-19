{ config, lib, pkgs, ... }:

{
  options.modules.system.audio.enable = lib.mkEnableOption "PipeWire audio system";

  config = lib.mkIf config.modules.system.audio.enable {
    # Enable sound with pipewire
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };
}
