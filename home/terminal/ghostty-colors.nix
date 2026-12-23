{ config, ... }:
let
  # Midnight Ink palette from Stylix (home/desktop/theme.nix).
  c = config.lib.stylix.colors.withHashtag;
in
{
  # Midnight Ink colors for Ghostty, matching Niri and Noctalia.
  programs.ghostty.settings = {
    background = c.base00;
    foreground = c.base05;
    "cursor-color" = c.base05;
    "selection-background" = c.base02;
    "selection-foreground" = c.base05;
    palette = [
      "0=${c.base00}"
      "1=${c.base08}"
      "2=${c.base0B}"
      "3=${c.base0A}"
      "4=${c.base0D}"
      "5=${c.base0E}"
      "6=${c.base0C}"
      "7=${c.base05}"
      "8=${c.base03}"
      "9=${c.base08}"
      "10=${c.base0B}"
      "11=${c.base0A}"
      "12=${c.base0D}"
      "13=${c.base0E}"
      "14=${c.base0C}"
      "15=${c.base07}"
    ];
  };
}
