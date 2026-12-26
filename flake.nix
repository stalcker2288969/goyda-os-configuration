{
  description = "GoydaOS system configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Used only for the newer Rider recipe, not an independent runtime stack.
    nixpkgs-master.url = "github:nixos/nixpkgs/master";
    # Anki 26.11 on the current unstable revision fails its offline wheel
    # resolution. Keep the previously working Anki closure until it is fixed.
    nixpkgs-anki.url = "github:nixos/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6";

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
      wallpaper = ./assets/wallpapers/space-mocha.png;
      cursor = {
        name = "catppuccin-macchiato-dark-cursors";
        size = 24;
      };
    };
    stateVersion = "25.05";
    desktopHost = {
      hostname = "goyda-os";
      hardwareConfig = ./hosts/goyda-os/hardware-configuration.nix;
      monitorConfig = ./hosts/goyda-os/monitors.lua;
    };

    # Keep these two state versions; they are data compatibility settings,
    # not the nixpkgs/Home Manager package versions.
    makeSystem = {
      hostname,
      hardwareConfig,
      monitorConfig ? null,
      recovery ? false,
      amneziaSource ? "official",
    }: nixpkgs.lib.nixosSystem {
      system = system;

      specialArgs = {
        inherit
          inputs
          stateVersion
          homeStateVersion
          hostname
          user
          desctop
          recovery;
        themeSettings = themeSettings // { inherit monitorConfig; };
      };


      modules = [
        ./hosts/goyda-os/configuration.nix
        hardwareConfig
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
      goyda-os = makeSystem desktopHost;
      goyda-os-vpn-fallback = makeSystem (desktopHost // { amneziaSource = "nixpkgs"; });
      goyda-os-recovery = makeSystem (desktopHost // { recovery = true; });

      # Additional x86_64 UEFI devices can use the same desktop by supplying
      # their hostname and generated hardwareConfig. Monitor rules are optional.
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
