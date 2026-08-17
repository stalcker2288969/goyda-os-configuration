{ pkgs, ... }: {

  # 1. Обязательно разрешаем несвободные пакеты (Steam закрытый)
  nixpkgs.config.allowUnfree = true;

  # 2. Включаем системный модуль Steam
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    remotePlay.openFirewall = true; # Открывает порты для Remote Play
    dedicatedServer.openFirewall = true; # Открывает порты для локальных серверов
    localNetworkGameTransfers.openFirewall = true; # Быстрая скачка игр с ПК на ПК в локалке
  };

  # 3. Гарантируем поддержку 32-битных игр (критично для старых тайтлов)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
