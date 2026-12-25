{ pkgs, ... }: {
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    ollama

    # Desktop apps
    anki
    imv
    mpv
    #obs-studio
    obsidian
    pavucontrol
    teams-for-linux
    wpsoffice
    #discord
    telegram-desktop
    prismlauncher
    #zed-editor
    qtox
    #unityhub
    #vesktop

     # .NET / Rider Development
    #jetbrains.rider
    (with dotnetCorePackages; combinePackages [
      sdk_8_0
      sdk_9_0
    ])
    mono

    # CLI utils
    bc
    tree
    bottom
    brightnessctl
    cliphist
    ffmpeg
    ffmpegthumbnailer
    fzf
    git-graph
    grimblast
    btop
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

  # Важные переменные окружения
  home.sessionVariables = {
    DOTNET_ROOT = "${with pkgs.dotnetCorePackages; combinePackages [ sdk_8_0 sdk_9_0 ]}/share/dotnet";
  };
}