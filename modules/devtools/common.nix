{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    vim
    ripgrep
    fd
    fzf
    tree
    htop
    wget
    curl
  ];

  programs.bash.completion.enable = true;
}
