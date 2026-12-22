{ pkgs, ... }:

{
  # Steam with Proton-GE, GameMode and MangoHud
  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  programs.gamemode.enable = true;

  # Expose /dev/ntsync; GE-Proton uses it automatically for faster Windows sync
  boot.kernelModules = [ "ntsync" ];

  environment.systemPackages = [ pkgs.mangohud ];
}
