{ pkgs, ... }:

# Services and apps the niri session uses that the GNOME desktop used to
# provide. GDM stays as the login screen; the GNOME session and its other
# apps are gone.
{
  services.displayManager.defaultSession = "niri";

  # The GDM login screen runs GNOME Shell, so keep the parts it needs exactly
  # as the GNOME desktop set them: settings-daemon units and mutter's udev rules.
  services.gnome.gnome-settings-daemon.enable = true;
  services.udev.packages = [ pkgs.mutter ];

  # libinput's udev rules (touchpad quirks) and the user-dirs login service
  services.libinput.enable = true;
  systemd.packages = with pkgs; [
    xdg-user-dirs
    xdg-user-dirs-gtk
  ];

  # Passwords for Brave/VS Code, and the SSH agent that signs Git commits
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = true;
  programs.seahorse.enable = true;

  # Nautilus: trash, USB/phone mounts, search, previews, thumbnails
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.gnome.localsearch.enable = true;
  services.gnome.tinysparql.enable = true;
  services.gnome.sushi.enable = true;

  # Battery and power profiles (Noctalia), Thunderbolt, network printer discovery
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.hardware.bolt.enable = true;
  services.avahi.enable = true;
  services.system-config-printer.enable = true;

  # Accessibility bus and TLS for GTK apps
  services.gnome.at-spi2-core.enable = true;
  services.gnome.glib-networking.enable = true;

  # No location agent runs under niri; keep apps from getting location silently
  services.geoclue2.enableDemoAgent = false;

  programs.gnome-disks.enable = true;

  fonts.packages = [ pkgs.adwaita-fonts ];

  # Themes, icons, and backgrounds are found under /share
  environment.pathsToLink = [ "/share" ];

  environment.systemPackages = with pkgs; [
    # Apps
    nautilus
    loupe
    papers
    showtime
    decibels
    gnome-calculator
    gnome-text-editor
    gnome-system-monitor
    gnome-control-center

    # Desktop support
    adwaita-icon-theme
    glycin-thumbnailer
    gst-thumbnailers
    glib # gsettings
    gtk3.out # gtk-launch
    gnome-menus
    xdg-user-dirs
    xdg-user-dirs-gtk
    sound-theme-freedesktop
  ];
}
