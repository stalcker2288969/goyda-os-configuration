{ inputs, pkgs, ... }:
{
  programs.amnezia-vpn = {
    enable = true;
    package = inputs.nixpkgs-master.legacyPackages.${pkgs.stdenv.hostPlatform.system}.amnezia-vpn;
  };
}
