{ config, lib, pkgs, ... }:

{
  options.modules.home.shell.zsh.enable = lib.mkEnableOption "Zsh shell configuration";

  config = lib.mkIf config.modules.home.shell.zsh.enable {
    programs.zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      oh-my-zsh = {
        enable = true;
        theme = "agnoster";
        plugins = [ "git" "sudo" ];
      };
      history.size = 10000;
      history.ignoreDups = true;
      history.share = true;
      shellAliases = {
        ll = "ls -alF";
        la = "ls -A";
        l = "ls -CF";
        ns = "nix develop -c zsh";
	nsp = "nix-shell -p";
        ns-legacy = "nix-shell";
        nrs = "(cd ~/nixos && sudo nixos-rebuild switch --flake .#nixos --show-trace)";
        wip = "git add . && git commit -m 'wip' && git push";
        cl = "clear";
        gs = "git status";
        neo = "fastfetch";
        operge = "systemctl --user restart obsidian-purge-untitled.service";
        ccd = "claude --dangerously-skip-permissions";
	y = "yazi";
      };
    };

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultOptions = [ "--height 40%" "--layout=reverse" ];
    };

    programs.gh = {
      enable = true;
    };
  };
}
