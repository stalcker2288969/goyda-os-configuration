{ homeStateVersion, user, desctop, ... }: {
  imports = [
    ./modules
    ./home-packages.nix
    ./${desctop}
  ];

  # Home Manager has its own package-set configuration for Stylix overlays.
  nixpkgs.config.allowUnfree = true;

  home = {
    username = user;
    homeDirectory = "/home/${user}";
    stateVersion = homeStateVersion;
  };
}
