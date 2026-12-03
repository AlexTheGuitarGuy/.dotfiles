{
  lib,
  config,
  pkgs,
  inputs,
  ...
}: {
  options.dotfiles.spotify.enable = lib.mkEnableOption "Spotify patched with SpotX";

  config = lib.mkIf config.dotfiles.spotify.enable {
    home.packages = [(inputs.spotx-nix.overlays.default pkgs pkgs).spotify-spotx];
  };
}
