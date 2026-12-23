{
  description = "lord2ve NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # AI coding tools, updated daily. It keeps its own nixpkgs so the
    # prebuilt packages from the Numtide cache match exactly.
    llm-agents.url = "github:numtide/llm-agents.nix";
    # ChatGPT account proxy for Pi. Its Nix flake exists only in 1.25 betas.
    codex-lb.url = "github:Soju06/codex-lb/v1.25.0-beta.9";
    # One color palette and font set for the apps that opt in.
    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Secrets encrypted in Git, decrypted to /run/secrets at activation.
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      llm-agents,
      codex-lb,
      stylix,
      sops-nix,
      ...
    }:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        modules = [
          ./system/configuration.nix
          sops-nix.nixosModules.sops
          # `nixos-version --configuration-revision` shows the commit that built this generation.
          { system.configurationRevision = self.rev or self.dirtyRev or null; }
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              aiPackages = llm-agents.packages.x86_64-linux;
              codexLbPackage = codex-lb.packages.x86_64-linux.default;
            };
            home-manager.sharedModules = [ stylix.homeModules.stylix ];
            home-manager.users.lord2ve = import ./home/home.nix;
          }
        ];
      };
    };
}
