{ config, lib, pkgs, themeSettings, ... }:

let
  wallpapers = ../../../assets/wallpapers;
  defaultInGallery = wallpapers + "/${builtins.baseNameOf themeSettings.wallpaper}";
  defaultWallpaper =
    if themeSettings.wallpaper == defaultInGallery
    then "${wallpapers}/${builtins.baseNameOf themeSettings.wallpaper}"
    else "${themeSettings.wallpaper}";

  python = pkgs.python3.withPackages (ps: with ps; [
    pygobject3
    pillow
    psutil
  ]);

  orbit = pkgs.stdenvNoCC.mkDerivation {
    pname = "goyda-orbit";
    version = "1.1";
    src = ./.;
    nativeBuildInputs = with pkgs; [ makeWrapper wrapGAppsHook4 gobject-introspection ];
    buildInputs = with pkgs; [ gtk4 gdk-pixbuf ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/goyda-orbit" "$out/bin"
      install -m644 orbit.py telemetry.py wallpaper.py ui.py orbit.css "$out/share/goyda-orbit/"
      makeWrapper ${python}/bin/python3 "$out/bin/goyda-orbit" \
        --add-flags "$out/share/goyda-orbit/orbit.py" \
        --set-default GOYDA_WALLPAPERS "${wallpapers}" \
        --set-default GOYDA_DEFAULT_WALLPAPER "${defaultWallpaper}" \
        --set-default GOYDA_STATE_DIR "${config.xdg.stateHome}/goyda-orbit" \
        --prefix PATH : ${lib.makeBinPath (with pkgs; [
          systemd wireplumber brightnessctl libnotify swaynotificationcenter
          kitty fuzzel pavucontrol networkmanagerapplet blueman
          btop bottom duf procs yazi
        ])}
      runHook postInstall
    '';
  };
in {
  home.packages = [ orbit ];

  home.activation.orbitWallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${orbit}/bin/goyda-orbit wallpaper-init
  '';

  # Restore the default if the persistent selection has been removed.
  systemd.user.services.hyprpaper.Service.ExecStartPre = [
    "${orbit}/bin/goyda-orbit wallpaper-init"
  ];
}
