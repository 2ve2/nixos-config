_:

{
  home.username = "lord2ve";
  home.homeDirectory = "/home/lord2ve";
  home.stateVersion = "26.05";

  # Order matters only for the order of installed packages; keep it stable.
  imports = [
    ./terminal/terminal.nix
    ./apps/dev.nix
    ./apps/apps.nix
    ./ai/ai.nix
    ./ai/chrome-devtools
    ./terminal/git.nix
    ./desktop/cursor.nix
    ./terminal/ghostty.nix
    ./desktop/niri.nix
    ./desktop/noctalia.nix
    ./terminal/ghostty-colors.nix
    ./ai/agent-reach.nix
    ./ai/our-free-model.nix
    ./ai/open-design.nix
    ./ai/voice
    ./ai/pi.nix
    ./ai/codex-lb.nix
    ./apps/brave.nix
    ./terminal/zsh.nix
    ./apps/vscode-settings.nix
    ./apps/vscode-keyring.nix
    ./terminal/terminal-extras.nix
    ./terminal/starship.nix
    ./ai/skills.nix
    ./ai/agent-hooks
    ./desktop/theme.nix
  ];

  programs.bash = {
    enable = true;
    shellAliases = {
      rebuild = "nixos-rebuild switch --sudo --flake /home/lord2ve/nixos-config#nixos";
      update = "nix flake update --flake /home/lord2ve/nixos-config";
      nixconf = "cd /home/lord2ve/nixos-config";
      p = "pi --approve";
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "https";
  };

  dconf.settings = {
    # Use JetBrains Mono (with icons) in the terminal and code views
    "org/gnome/desktop/interface" = {
      monospace-font-name = "JetBrainsMono Nerd Font 11";
    };
  };
}
