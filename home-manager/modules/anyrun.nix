{ pkgs, ... }:

{
  programs.anyrun = {
    enable = true;

    config = {
      plugins = [
        "applications"
        "shell"
      ];

      x = { fraction = 0.5; };
      y = { fraction = 0.3; };
      width = { absolute = 460; };
      hideIcons = false;
      ignoreExclusiveZones = false;
      layer = "overlay";
      hidePluginInfo = true;
      closeOnClick = true;
      showResultsImmediately = false;
      maxEntries = 8;
    };

    extraConfigFiles = {
      "applications.ron".text = ''
        Config(
          desktop_actions: false,
          max_entries: 8,
        )
      '';

      "shell.ron".text = ''
        Config(
          prefix: ">"
        )
      '';
    };
    
  };
}
