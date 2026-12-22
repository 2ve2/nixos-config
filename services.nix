{ pkgs, ... }:

{
  # Microphone noise removal: adds a "Noise Canceling source" input device
  services.pipewire.extraConfig.pipewire."99-input-denoising" = {
    "context.modules" = [
      {
        name = "libpipewire-module-filter-chain";
        args = {
          "node.description" = "Noise Canceling source";
          "media.name" = "Noise Canceling source";
          "filter.graph" = {
            nodes = [
              {
                type = "ladspa";
                name = "rnnoise";
                plugin = "${pkgs.rnnoise-plugin}/lib/ladspa/librnnoise_ladspa.so";
                label = "noise_suppressor_mono";
                control = {
                  "VAD Threshold (%)" = 50.0;
                  "VAD Grace Period (ms)" = 200;
                  "Retroactive VAD Grace (ms)" = 0;
                };
              }
            ];
          };
          "capture.props" = {
            "node.name" = "capture.rnnoise_source";
            "node.passive" = true;
            "audio.rate" = 48000;
          };
          "playback.props" = {
            "node.name" = "rnnoise_source";
            "media.class" = "Audio/Source";
            "audio.rate" = 48000;
            # WirePlumber routes recordings through the filter for the selected mic.
            "filter.smart" = true;
          };
        };
      }
    ];
  };

  # Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Flatpak
  services.flatpak.enable = true;

  # LocalSend (opens its port in the firewall)
  programs.localsend.enable = true;

  # Tailscale; the operator flag allows `tailscale serve` without sudo
  services.tailscale.enable = true;
  services.tailscale.extraSetFlags = [ "--operator=lord2ve" ];
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Sunshine (screen streaming), started manually when needed.
  # Reachable only over Tailscale; Niri's screencopy needs no root capability.
  services.sunshine = {
    enable = true;
    autoStart = false;
    capSysAdmin = false;
    openFirewall = false;
    settings = {
      # Web UI from this machine only
      origin_web_ui_allowed = "pc";
      upnp = "disabled";
      # Reject unencrypted streams
      lan_encryption_mode = 2;
      wan_encryption_mode = 2;
    };
  };

  # Disk health monitoring and firmware updates
  services.smartd.enable = true;
  services.fwupd.enable = true;

  # Tor Browser + just
  environment.systemPackages = with pkgs; [
    tor-browser
    just
  ];
}
