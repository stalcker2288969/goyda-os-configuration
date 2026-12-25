{ config, lib, pkgs, ... }:
let
  cfg = config.goyda.amnezia;
  official = pkgs.callPackage ../packages/amnezia-vpn-official { };
  # nixpkgs#474746: a trailing escaped newline in the AGW PEM keys can
  # cause errors 1100/1103. Keep a source-built alternative for recovery.
  sourceFallback = pkgs.amnezia-vpn.overrideAttrs (old: {
    preConfigure = (old.preConfigure or "") + ''
      if [ -n "''${PROD_AGW_PUBLIC_KEY:-}" ]; then
        export PROD_AGW_PUBLIC_KEY="$(printf '%s' "$PROD_AGW_PUBLIC_KEY" | sed 's/[\\]n$//')"
      fi
      if [ -n "''${DEV_AGW_PUBLIC_KEY:-}" ]; then
        export DEV_AGW_PUBLIC_KEY="$(printf '%s' "$DEV_AGW_PUBLIC_KEY" | sed 's/[\\]n$//')"
      fi
    '';
    qtWrapperArgs = (old.qtWrapperArgs or [ ]) ++ [ "--set" "QT_QPA_PLATFORM" "xcb" ];
  });
in {
  options.goyda.amnezia.source = lib.mkOption {
    type = lib.types.enum [ "official" "nixpkgs" ];
    default = "official";
    description = "Use the latest official binary or the patched nixpkgs build.";
  };

  config = lib.mkMerge [
    {
      programs.amnezia-vpn = {
        enable = lib.mkDefault true;
        package = if cfg.source == "official" then official else sourceFallback;
      };
    }
    (lib.mkIf config.programs.amnezia-vpn.enable {
      # The NixOS module registers the package's AmneziaVPN.service,
      # systemd-resolved and wantedBy=multi-user.target. No manual sudo needed.
      systemd.services.AmneziaVPN = {
        wantedBy = [ "multi-user.target" ];
        after = [ "NetworkManager.service" "systemd-resolved.service" ];
        # systemd-resolved exposes the resolvconf compatibility command here.
        path = [ config.systemd.package ] ++ (with pkgs; [ wireguard-tools amneziawg-tools coreutils gnused gnugrep ]);
      };
      # The vendor GUI looks for wg-quick in /usr/{sbin,bin}, not on PATH.
      # L (without +) never replaces a pre-existing file.
      systemd.tmpfiles.rules = lib.optionals (cfg.source == "official") [
        "L /usr/bin/wg-quick - - - - ${lib.getExe' pkgs.wireguard-tools "wg-quick"}"
        "L /usr/bin/awg-quick - - - - ${lib.getExe' pkgs.amneziawg-tools "awg-quick"}"
      ];
    })
  ];
}
