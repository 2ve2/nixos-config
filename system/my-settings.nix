{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.android_sdk.accept_license = true;
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    zstd
    openssl
    curl
    glib
    libxml2
    libxslt
    icu
  ];

  boot.loader.systemd-boot.configurationLimit = 10;
  # Editing kernel parameters at the boot menu would allow a root shell
  boot.loader.systemd-boot.editor = false;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  zramSwap.enable = true;
  # Kill the app under heaviest memory pressure instead of freezing the desktop.
  systemd.oomd.enableUserSlices = true;

  # Retry stalled downloads automatically instead of hanging
  nix.settings.connect-timeout = 10;
  nix.settings.stalled-download-timeout = 300;
  nix.settings.download-attempts = 5;

  # Weekly store cleanup: keep two weeks of generations for rollback.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    pciutils
  ];

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = true;
    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };
}
