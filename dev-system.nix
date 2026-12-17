_:

{
  # Docker, with permission to use it without sudo
  virtualisation.docker.enable = true;
  # Weekly prune of stopped containers, dangling images, and build cache (volumes are kept)
  virtualisation.docker.autoPrune.enable = true;
  users.users.lord2ve.extraGroups = [ "docker" ];

  # Run Electron apps (VS Code) natively on Wayland, so text is not blurry
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
