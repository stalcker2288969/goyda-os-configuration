{ pkgs, ... }: {

  home.packages = with pkgs; [
    protonup-qt # Графическая утилита для установки GE-Proton (очень рекомендую)
    mangohud    # Оверлей с FPS и температурами (активируется флагом MANGOHUD=1 в Steam)
  ];

  # Настройки окружения для игр внутри Wayland
  home.sessionVariables = {
    # Заставляет игры на движке Source (CS2, Dota) лучше работать под Wayland
    SDL_VIDEODRIVER = "wayland,x11";
  };
}