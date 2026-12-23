{ pkgs, ... }:

# One palette for every app that opts in. Targets are enabled one by one;
# nothing is themed unless it is listed here.
{
  stylix = {
    enable = true;
    autoEnable = false;
    polarity = "dark";

    # GTK apps: adw-gtk3 plus a stylesheet from this palette. No Flatpak apps are installed.
    targets.gtk = {
      enable = true;
      flatpakSupport.enable = false;
    };

    # Keep the GTK font GTK already uses.
    fonts = {
      sansSerif = {
        package = pkgs.adwaita-fonts;
        name = "Adwaita Sans";
      };
      sizes.applications = 11;
    };

    # Midnight Ink, the colors niri, Noctalia, Starship, and Ghostty use.
    base16Scheme = {
      base00 = "0f0f0f";
      base01 = "191919";
      base02 = "252525";
      base03 = "808080";
      base04 = "a4a4a4";
      base05 = "e4e4e4";
      base06 = "f2f2f2";
      base07 = "ffffff";
      base08 = "f46e56";
      base09 = "f07fbf";
      base0A = "f5eb7f";
      base0B = "86d779";
      base0C = "0dbdbe";
      base0D = "358ee9";
      base0E = "d1b6ff";
      base0F = "f07fbf";
    };
  };
}
