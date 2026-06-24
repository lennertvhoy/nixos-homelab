{ config, pkgs, lib, ... }:

let
  cfg = config.lennertnixos.profiles.developer;
in
{
  # Agent / AI-assisted development workflow parity.
  #
  # Goal: reproduce the runtimes and CLI tooling observed on the Fedora host
  # so that development and agent workflows behave the same on NixOS.  This
  # module intentionally does NOT ship proprietary auth tokens, browser
  # profiles, or hidden credentials.
  #
  # Host-specific AI/agent CLIs that cannot be installed declaratively (or
  # require manual authentication) are listed below for tracking purposes.
  #
  # Parity matrix:
  #   tool              | status
  #   ------------------+------------------------------------------
  #   nodejs            | installed_declaratively
  #   npm               | installed_declaratively
  #   python3           | installed_declaratively
  #   git               | installed_declaratively
  #   gh                | installed_declaratively
  #   rustc             | installed_declaratively
  #   cargo             | installed_declaratively
  #   Kimi Code         | manual_auth_required (proprietary, not in nixpkgs)
  #   OpenCode          | manual_auth_required (install via npm/pip, then auth)
  #   OpenClaw          | manual_auth_required (install via npm/pip, then auth)
  #   Codex CLI (OpenAI)| manual_auth_required (install via npm, then auth)
  #   Claude Code       | manual_auth_required (proprietary, auth required)
  #   Gemini CLI        | manual_auth_required (proprietary, auth required)
  #
  # Notes:
  #   - Kimi Code is not available in nixpkgs; install and authenticate
  #     through the vendor's official channels.
  #   - OpenCode, OpenClaw, and Codex CLI may be installable through npm or
  #     pip, but authentication tokens must be provided by the user at runtime.
  #   - Claude Code and Gemini CLI are proprietary tools that require
  #     per-user authentication and are not declared here.
  #   - No proprietary auth tokens are embedded in this repository.
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      # JavaScript / Node runtime (observed on Fedora host).
      # npm ships with the nodejs package.
      nodejs

      # Python runtime.
      python3

      # Version control and GitHub CLI.
      git
      gh

      # Rust toolchain.
      rustc
      cargo
    ];
  };
}
