{
  description = "GoydaOS system configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Used only for the newer Rider recipe, not an independent runtime stack.
    nixpkgs-master.url = "github:nixos/nixpkgs/master";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }@inputs:
  let
    system = "x86_64-linux";
    homeStateVersion = "25.05"; 
    user = "stalcker"; 
    desctop = "hyprland"; 
    themeSettings = {
      wallpaper = ./assets/wallpapers/tahu26.jpg;
      lockWallpaper = ./assets/wallpapers/tahu26.jpg;
    };
    hostname = "goyda-os";
    stateVersion = "25.05";

    # Keep these two state versions; they are data compatibility settings,
    # not the nixpkgs/Home Manager package versions.
    makeSystem = { recovery ? false, amneziaSource ? "official" }: nixpkgs.lib.nixosSystem {
      system = system;

      specialArgs = {
        inherit
          inputs
          stateVersion
          homeStateVersion
          hostname
          user
          desctop
          recovery
          themeSettings;
      };


      modules = [
        ./hosts/${hostname}/configuration.nix
        { goyda.amnezia.source = amneziaSource; }
      ] ++ nixpkgs.lib.optional recovery ({ lib, ... }: {
        # This output can be built even if the VPN or Home Manager fails.
        programs.amnezia-vpn.enable = lib.mkForce false;
        programs.steam.enable = lib.mkForce false;
        services.transmission.enable = lib.mkForce false;
        services.displayManager.defaultSession = lib.mkForce "xfce";
      });
    };

  in {
    nixosConfigurations = {
      goyda-os = makeSystem { };
      goyda-os-vpn-fallback = makeSystem { amneziaSource = "nixpkgs"; };
      goyda-os-recovery = makeSystem { recovery = true; };
    };

    packages.${system}.amnezia-vpn-official =
      nixpkgs.legacyPackages.${system}.callPackage ./hosts/goyda-os/packages/amnezia-vpn-official { };

    # Kept for independent evaluation; on this NixOS host use nixos-rebuild,
    # which activates Home Manager together with the system.
    homeConfigurations.${user} = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };

      extraSpecialArgs = {
          inherit
            inputs
            homeStateVersion
            user
            desctop
            themeSettings;
      };

      modules = [
        ./home-manager/home.nix
      ];
    };
  };
}
