{ user, ... }: {
  programs.nh = {
    enable = true;
    # Keep known-good generations during recovery and migration.
    clean.enable = false;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/home/${user}/flake";
  };
}
