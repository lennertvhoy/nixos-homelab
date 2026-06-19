{ config, pkgs, ... }:

{
  home.username = "ff";
  home.homeDirectory = "/home/ff";

  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -la";
    };
  };

  programs.git = {
    enable = true;
    userName = "ff";
    userEmail = "ff@localhost";
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
  ];

  home.stateVersion = "26.05";
}
