{ inputs, lib, user, desctop, homeStateVersion, themeSettings, recovery, ... }: {
  imports = [ inputs.home-manager.nixosModules.default ];

  # A rebuild must activate the Lua config too, rather than leave a separate
  # Home Manager generation on the old Hyprland configuration.
  home-manager = {
    # Stylix defines Home Manager nixpkgs options. Keep them enabled, while
    # both NixOS and Home Manager still use the same locked nixpkgs revision.
    useGlobalPkgs = false;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs user desctop homeStateVersion themeSettings; };
    users = lib.optionalAttrs (!recovery) {
      ${user} = import ../../home-manager/home.nix;
    };
  };
}
