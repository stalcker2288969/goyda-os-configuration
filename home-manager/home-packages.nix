{ pkgs, ... }: {
  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    # Desktop apps
    anki
    imv
    mpv
    obs-studio
    obsidian
    pavucontrol
    teams-for-linux
    discord
    telegram-desktop
    prismlauncher
    zed-editor
    qtox
    #unityhub
    #vesktop
    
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
    hyprpicker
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
    python311
    dotnetCorePackages.sdk_9_0-bin

    # Other
    bemoji
    nix-prefetch-scripts
  ];
}