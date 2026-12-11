{
  description = "h-server configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, agenix, ... }: {
    nixosConfigurations.h-server = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./config/system.nix
        ./config/postgresql.nix
        ./config/gear.nix
        ./config/ai.nix
        ./config/open-webui.nix
        ./config/weather.nix
        ./config/hardware.nix
        ./config/immich.nix
        ./config/jellyfin.nix
        ./config/beszel.nix
        ./config/minecraft.nix
        ./config/opencloud.nix
        ./config/backup.nix
        ./config/syncthing.nix
        ./config/networking.nix
        ./config/radicale.nix
        # ./config/terraria.nix  # stopped for now, world kept in /var/lib/terraria
        ./config/vaultwarden.nix
        ./config/webdav.nix
        agenix.nixosModules.default
      ];
    };

    packages.x86_64-linux.agenix = agenix.packages.x86_64-linux.default;
  };
}
