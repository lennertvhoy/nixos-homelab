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
    settings = {
      user.name = "ff";
      user.email = "ff@localhost";
    };
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
  ];

  home.stateVersion = "26.05";
}
