{ config, pkgs, ... }:

{
  home.username = "ff";
  home.homeDirectory = "/home/ff";

  programs.home-manager.enable = true;

  # Shell conveniences matching the observed Fedora workflow.
  programs.bash = {
    enable = true;
    shellAliases = {
      # Listing
      ls = "eza";
      ll = "eza -la";
      la = "eza -a";
      lt = "eza --tree";

      # Navigation
      ".." = "cd ..";
      "..." = "cd ../..";

      # Cat / find
      cat = "bat";
      grep = "rg";
      find = "fd";
    };

    initExtra = ''
      # Add ~/.local/bin to PATH for user-installed tools.
      export PATH="$HOME/.local/bin:$PATH"
    '';
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.bat.enable = true;

  programs.eza = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.tmux = {
    enable = true;
    shortcut = "Space";
    baseIndex = 1;
    newSession = true;
    # Note: the Fedora host auto-attaches to a 'default' session on every
    # interactive shell. That behaviour is intentionally omitted here so the VM
    # remains predictable for manual review.
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "ff";
      user.email = "ff@localhost";
      init.defaultBranch = "main";
      core.editor = "nano";
      push.default = "simple";
      pull.rebase = false;
    };
    # programs.gh.enable below automatically configures gh as the Git
    # credential helper for github.com / gist.github.com; do not set it
    # manually here or Home Manager will conflict.
  };

  programs.gh.enable = true;

  home.packages = with pkgs; [
    # GUI editor/IDE observed on the host.
    vscode

    # Duplicate modern tools here so they are also in the user profile even if
    # the system module changes.
    ripgrep
    fd
    fzf
    bat
    eza
    zoxide
    delta
    lazygit
    zellij
    tmux
  ];

  home.stateVersion = "26.05";
}
