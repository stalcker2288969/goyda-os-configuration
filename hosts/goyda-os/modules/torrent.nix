{ pkgs, ... }:
{
    environment.systemPackages = with pkgs; [
        transmission_4-gtk
    ];

    services.transmission = {
        enable = true; # Включает службу
        package = pkgs.transmission_4;
        openFirewall = true; # Открывает порты для закачки в брандмауэре
        settings = {
            rpc-bind-address = "0.0.0.0"; # Доступ со всех устройств в локальной сети
            rpc-whitelist = "127.0.0.1,192.168.1.*"; # Разрешенные IP (замените на свою подсеть)
        };
    };
}