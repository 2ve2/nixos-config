{ lib, pkgs, ... }:

let
  # Text and code files open in VS Code instead of a browser or Vim
  textTypes = [
    "text/plain"
    "text/markdown"
    "text/x-markdown"
    "text/csv"
    "text/x-log"
    "text/css"
    "text/javascript"
    "application/javascript"
    "application/json"
    "application/xml"
    "text/xml"
    "application/yaml"
    "application/x-yaml"
    "text/yaml"
    "application/toml"
    "application/sql"
    "text/x-patch"
    "application/x-shellscript"
    "text/x-shellscript"
    "text/x-python"
    "text/x-python3"
    "text/x-csrc"
    "text/x-chdr"
    "text/x-c++src"
    "text/x-c++hdr"
    "text/x-go"
    "text/rust"
    "text/x-rust"
    "text/x-makefile"
    "text/x-nix"
  ];
in
{
  # Open web links with Brave
  xdg.mimeApps = {
    enable = true;
    defaultApplications = lib.genAttrs textTypes (_: "code.desktop") // {
      "text/html" = "brave-browser.desktop";
      "x-scheme-handler/http" = "brave-browser.desktop";
      "x-scheme-handler/https" = "brave-browser.desktop";
    };
  };

  home.packages = with pkgs; [
    google-chrome
    telegram-desktop
    vesktop
    sqlitebrowser
    postman
    obs-studio
    blender
    httptoolkit
  ];
}
