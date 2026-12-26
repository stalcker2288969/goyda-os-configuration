{ pkgs, inputs, ... }:
let
  # Keep the verified latest .NET SDKs in a single environment. The old
  # .NET 8/9 release lines are past support; do not allow insecure packages.
  dotnet = with pkgs.dotnetCorePackages; combinePackages [ sdk_10_0-bin sdk_11_0-bin ];
  # The locked unstable Rider 2026.2.4 is marked vulnerable. The already
  # locked master recipe provides 2026.3.2 without the insecure override.
  # Use this recipe with the main pkgs dependencies (not master's entire pkgs).
  rider = pkgs.callPackage (inputs.nixpkgs-master.outPath + "/pkgs/by-name/ri/rider/package.nix") { };
  anki = inputs.nixpkgs-anki.legacyPackages.${pkgs.stdenv.hostPlatform.system}.anki;
in {

  home.packages = with pkgs; [
    ollama
    codex

    # Desktop apps
    anki
    imv
    mpv
    obs-studio
    obsidian
    pavucontrol
    teams-for-linux
    #wpsoffice
    #discord
    telegram-desktop
    prismlauncher
    #zed-editor
    qtox
    #unityhub
    #vesktop

     # .NET / Rider Development
    #rider
    dotnet
    mono

    # CLI utils
    bc
    tree
    tty-clock
    bottom
    fastfetch
    eza
    bat
    fd
    jq
    zoxide
    yazi
    duf
    dust
    procs
    lazygit
    tealdeer
    hyperfine
    brightnessctl
    cliphist
    ffmpeg
    ffmpegthumbnailer
    fzf
    git-graph
    grimblast
    ntfs3g
    mediainfo
    microfetch
    playerctl
    ripgrep
    showmethekey
    silicon
    udisks
    ueberzugpp
    unzip
    w3m
    wget
    wl-clipboard
    wtype
    yt-dlp
    zip

    # Coding stuff
    openjdk21
    nodejs

    #jetbrains.pycharm
    python311

    # Other
    bemoji
    nix-prefetch-scripts
  ];

  programs.btop = {
    enable = true;
    settings = {
      update_ms = 1000;
      theme_background = false;
    };
  };

  # Важные переменные окружения
  home.sessionVariables = {
    DOTNET_ROOT = "${dotnet}/share/dotnet";
  };
}
