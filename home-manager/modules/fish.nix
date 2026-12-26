{
    xdg.configFile."fish/config.fish".text = ''
        if status --is-interactive
            microfetch
            zoxide init fish | source
        end
        function fish_greeting
            echo Welcome to GoydaOS!!
        end
    '';
}
