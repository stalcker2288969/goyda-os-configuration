{ pkgs, ... }: {
  home.packages = with pkgs; [ nwg-dock-hyprland ];

  xdg.configFile."nwg-dock-hyprland/style.css".text = ''
    window {
      background: rgba(30, 30, 46, 0.6);
      border-radius: 10px; /* компактнее */
      border-style: solid;
      border-width: 0px;
      border-color: #f4b8e4;
    }

    #box {
      padding: 2px;              /* меньше внутренний отступ */
      margin-left: 4px;          /* компактнее */
      margin-right: 4px;
      margin-bottom: 0px;        /* прижать ближе к нижнему краю */
      margin-top: 0px;
      border-radius: 6px;        /* аккуратное скругление */
      border-bottom-right-radius: 12px;
      border-bottom-left-radius: 12px;
    }

    #active {
      border-radius: 6px;
      background: rgba(102, 99, 116, 0.5);
    }

    button, image {
      background: none;
      border-style: none;
      box-shadow: none;
      color: #e64553;
      min-width: 22px;   /* иконки стали меньше */
      min-height: 22px;
    }

    button {
      padding: 1px;            /* уменьшили кнопку */
      margin-left: 1px;
      margin-right: 1px;
      color: #e64553;
      font-size: 8px;          /* если где-то есть текст — он меньше */
    }

    button:hover {
      border-radius: 4px;
      background-color: rgba(204, 208, 218, 0.9);
    }

    button:focus {
      box-shadow: none;
    }
  '';

  # Закреплённые приложения
  xdg.configFile."nwg-dock-hyprland/pinned.json".text = ''
    [
      "telegramdesktop.desktop",
      "zed.desktop",
      "code.desktop",
      "firefox.desktop"
    ]
  '';
}
