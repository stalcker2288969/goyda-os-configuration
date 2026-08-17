{ pkgs, ... }:

{
  home.packages = with pkgs; [
    nwg-dock-hyprland
  ];

  xdg.configFile."nwg-dock-hyprland/style.css".text = ''
    window {
      background: rgba(30, 30, 46, 0.6);
      border-radius: 10px;
      border-style: solid;
      border-width: 0px;
      border-color: #f4b8e4;
      padding: 0px;
    }

    #box {
      padding: 1px;
      margin-left: 2px;
      margin-right: 2px;
      margin-bottom: 0px;
      margin-top: 0px;

      border-radius: 6px;
      border-bottom-right-radius: 12px;
      border-bottom-left-radius: 12px;
    }

    #active {
      border-radius: 6px;
      background: rgba(102, 99, 116, 0.5);
    }

    button,
    image {
      background: none;
      border-style: none;
      box-shadow: none;
      color: #e64553;

      min-width: 18px;
      min-height: 18px;
    }

    button {
      padding: 0px;
      margin-left: 0px;
      margin-right: 0px;

      color: #e64553;
      font-size: 8px;
    }

    button:hover {
      border-radius: 4px;
      background-color: rgba(204, 208, 218, 0.9);
    }

    button:focus {
      box-shadow: none;
    }
  '';

  xdg.configFile."nwg-dock-hyprland/pinned.json".text = ''
    [
      "telegramdesktop.desktop",
      "zed.desktop",
      "code.desktop",
      "firefox.desktop"
    ]
  '';
}