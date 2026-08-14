{pkgs, ...}:
{
    environment.systemPackages = with pkgs; [
        # VPN
        amnezia-vpn
    ];
    
    # systemd.services.amnezia-vpn = {
    #    description = "Amnezia VPN Service";
    #    wantedBy = [ "multi-user.target" ];
    #    after = [ "network.target" ];
    #
    #    serviceConfig = {
    #        ExecStart = "${pkgs.amnezia-vpn}/bin/AmneziaVPN-service";
    #        Restart = "always";
    #    };
    #};
}