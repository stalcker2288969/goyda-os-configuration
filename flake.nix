{
  description = "GoydaOS system configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:nixos/nixpkgs/master";
    
    apple-fonts.url = "github:Lyndeno/apple-fonts.nix";
 
    caffyne-shell.url = "github:caffyne-org/caffyne-shell";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, apple-fonts, caffyne-shell, ... }@inputs:
  let
    system = "x86_64-linux";
    homeStateVersion = "25.05"; 
    user = "stalcker"; 
    desctop = "hyprland"; 
    themeSettings = {
      wallpaper = ./assets/wallpapers/tahu26.jpg;
      lockWallpaper = ./assets/wallpapers/tahu26.jpg;
    };
    hosts = [
    
      { hostname = "goyda-os"; stateVersion = "25.05"; }
    ];

    makeSystem = { hostname, stateVersion }: nixpkgs.lib.nixosSystem {
      system = system;

      specialArgs = {
        inherit
          inputs
          stateVersion
          hostname
          user
          desctop
          themeSettings;
      };


      modules = [
        ./hosts/${hostname}/configuration.nix
      ];
    };

  in {
    nixosConfigurations = nixpkgs.lib.foldl' (configs: host:
      configs // {
        "${host.hostname}" = makeSystem {
          inherit (host) hostname stateVersion;
        };
      }) {} hosts;

    homeConfigurations.${user} = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.${system};

      extraSpecialArgs = {
          inherit
            inputs
            homeStateVersion
            user
            desctop
            caffyne-shell
            themeSettings;
      };

      modules = [
        ./home-manager/home.nix
      ];
    };
  };
}