# Repack the vendor's official x86_64 Linux release instead of reconstructing
# its private API build configuration. Adapted from terrentii/amnezia_vpn_nix
# (MIT; see LICENSE in this directory). No installer or updater is executed.
{
  lib, stdenv, fetchurl, autoPatchelfHook, makeWrapper, patchelf, _7zz, python3,
  glib, dbus, fontconfig, freetype, libglvnd, libdrm, libgbm, zlib, zstd, brotli,
  harfbuzz, libkrb5, libxkbcommon, gtk3, gdk-pixbuf, pango, cairo, atk,
  libx11, libxcb, libxcb-util, libxcb-image, libxcb-keysyms, libxcb-render-util,
  libxcb-wm, libxcb-cursor, libxext, libxrender, libxi, libxrandr, libxfixes,
  libxcursor, libsm, libice, libsecret, openssl, cups, alsa-lib, libpulseaudio,
  iproute2, iptables, procps, gawk, coreutils, gnugrep, gnused, bash,
  wireguard-tools, amneziawg-tools,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "amnezia-vpn-official";
  version = "5.1.1.10";

  src = fetchurl {
    url = "https://github.com/amnezia-vpn/amnezia-client/releases/download/${finalAttrs.version}/AmneziaVPN_${finalAttrs.version}_linux_x64.run";
    # SHA-256 published by GitHub on the official release asset (2026-11-19).
    hash = "sha256-NwRtnrMYjWnRiwOOEqOLHTLf4JCitXIdxwLw4mzZcCY=";
  };

  nativeBuildInputs = [ autoPatchelfHook makeWrapper patchelf _7zz python3 ];
  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    glib dbus fontconfig freetype libglvnd libdrm libgbm zlib zstd brotli
    harfbuzz libkrb5 libxkbcommon gtk3 gdk-pixbuf pango cairo atk
    libx11 libxcb libxcb-util libxcb-image libxcb-keysyms libxcb-render-util
    libxcb-wm libxcb-cursor libxext libxrender libxi libxrandr libxfixes
    libxcursor libsm libice libsecret openssl cups alsa-lib libpulseaudio
  ];

  unpackPhase = ''
    runHook preUnpack
    mkdir -p archives AmneziaVPN
    python3 ${./extract-archives.py} "$src" archives
    for archive in archives/*.7z; do
      7zz x -y -bso0 -bsp0 -oAmneziaVPN "$archive"
    done
    for entry in bin/AmneziaVPN bin/AmneziaVPN-service bin/qt.conf lib plugins qml translations AmneziaVPN.desktop AmneziaVPN.service AmneziaVPN.png; do
      if [ ! -e "AmneziaVPN/$entry" ]; then
        echo "Official installer layout changed: missing $entry" >&2
        exit 1
      fi
    done
    sourceRoot=AmneziaVPN
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;
  # Keep the vendor's bundled Qt isolated, and avoid rewriting Go ELF RUNPATHs.
  dontWrapQtApps = true;
  dontAutoPatchelf = true;
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    payload="$out/share/amnezia-vpn"
    mkdir -p "$payload" "$out/bin"
    cp -a bin lib plugins qml translations "$payload/"
    chmod -R u+w "$payload"
    chmod +x "$payload/bin/AmneziaVPN" "$payload/bin/AmneziaVPN-service"
    patchShebangs "$payload/bin"

    # The executable directory is significant: both the GUI and daemon locate
    # the official helper binaries and data relative to /proc/self/exe.
    for prog in AmneziaVPN AmneziaVPN-service; do
      makeWrapper "$payload/bin/$prog" "$out/bin/$prog" \
        --unset QT_PLUGIN_PATH \
        --unset QT_QPA_PLATFORMTHEME \
        --unset QML2_IMPORT_PATH \
        --unset QML_IMPORT_PATH \
        --prefix PATH : "${lib.makeBinPath [ bash coreutils gnugrep gnused gawk iproute2 iptables procps wireguard-tools amneziawg-tools ]}:$payload/bin" \
        --prefix XDG_DATA_DIRS : "$out/share" \
        --set QT_QPA_PLATFORM xcb
    done

    install -Dm444 AmneziaVPN.png "$out/share/icons/hicolor/512x512/apps/AmneziaVPN.png"
    install -Dm444 AmneziaVPN.desktop "$out/share/applications/AmneziaVPN.desktop"
    substituteInPlace "$out/share/applications/AmneziaVPN.desktop" \
      --replace-fail 'Icon=/usr/share/pixmaps/AmneziaVPN.png' 'Icon=AmneziaVPN'

    install -Dm444 AmneziaVPN.service "$out/lib/systemd/system/AmneziaVPN.service"
    substituteInPlace "$out/lib/systemd/system/AmneziaVPN.service" \
      --replace-fail 'ExecStart=/opt/AmneziaVPN/bin/AmneziaVPN-service' "ExecStart=$out/bin/AmneziaVPN-service"
    runHook postInstall
  '';

  postFixup = ''
    payload="$out/share/amnezia-vpn"
    addAutoPatchelfSearchPath "$payload/lib"
    # A full patchelf of the Go daemons can make them crash before main().
    # Patch only the ELF interpreter of dynamic Go executables; static ones
    # need nothing. Patch the bundled Qt binaries/plugins and OpenVPN normally.
    paths=("$payload/lib" "$payload/plugins" "$payload/qml" "$payload/bin/AmneziaVPN" "$payload/bin/AmneziaVPN-service")
    if [ -f "$payload/bin/openvpn" ]; then paths+=("$payload/bin/openvpn"); fi
    autoPatchelf -- "''${paths[@]}"
    for helper in amneziawg-go tun2socks; do
      binary="$payload/bin/$helper"
      if [ -f "$binary" ] && patchelf --print-interpreter "$binary" >/dev/null 2>&1; then
        patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" "$binary"
      fi
    done
  '';

  meta = {
    description = "AmneziaVPN client from the official Linux release";
    homepage = "https://github.com/amnezia-vpn/amnezia-client";
    license = lib.licenses.gpl3Only;
    mainProgram = "AmneziaVPN";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
