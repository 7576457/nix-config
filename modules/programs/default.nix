{
  imports = [ /home/hehs/Ski/nix/module.nix ];
  programs = {
    firefox.enable = true;
    git = {
      enable = true;
      config = {
        init.defaultBranch = "main";
        core.pager = "delta";
        interactive.diffFilter = "delta --color-only";
        delta.navigate = true;
      };
    };
    obs-studio = {
      enable = true;
      enableVirtualCamera = true;
    };
    niri.enable = true;
    waybar.enable = true;
    dconf.enable = true;
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
    };
    gamemode.enable = true;
    bash.promptInit = ''
      source ${./branch-info.sh}
      PROMPT_COLOR="1;31m"
      ((UID)) && PROMPT_COLOR="1;32m"
      PS1='$(__git_line)\n\[\e['"$PROMPT_COLOR"'\][\u@\h:\w]\$\[\e[0m\] '
    '';
    ski.enable = true;
  };
}

