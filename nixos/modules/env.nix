{
  # Extend the normal system PATH instead of replacing it in a DM session.
  environment.localBinInPath = true;
  environment.sessionVariables = {
    TERMINAL = "kitty";
    EDITOR = "code";
  };
}
