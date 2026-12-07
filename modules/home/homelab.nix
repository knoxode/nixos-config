{
  config,
  host,
  lib,
  pkgs,
  ...
}:
lib.mkIf (config.home.username == "shaiikura") {
  programs.ssh = {
    enable = true;
    matchBlocks = {
      ag = {
        hostname = "192.168.1.118";
        user = "root";
        identityFile = "${config.home.homeDirectory}/.ssh/id_homelab";
        identitiesOnly = true;
      };
      plex = {
        hostname = "192.168.1.21";
        user = "root";
        identityFile = "${config.home.homeDirectory}/.ssh/id_homelab";
        identitiesOnly = true;
      };
      prox = {
        hostname = "192.168.1.43";
        user = "root";
        identityFile = "${config.home.homeDirectory}/.ssh/id_homelab";
        identitiesOnly = true;
      };
      # Preserve the manually managed entry that home-manager now owns.
      "arc-login.arc.ox.ac.uk" = {
        hostname = "arc-login.arc.ox.ac.uk";
        user = "reub0524";
      };
    };
  };

  home.file = {
    ".ssh/id_homelab".source = config.lib.file.mkOutOfStoreSymlink "/run/secrets/homelab/ssh/${host}/id_ed25519";
    ".config/homelab/env".source = config.lib.file.mkOutOfStoreSymlink "/run/secrets/homelab/env/${host}";
  };

  # Read secrets per call instead of exporting them into every shell.
  home.packages = [
    (pkgs.writeShellScriptBin "cf-token" ''
      [ $# -gt 0 ] || { echo "usage: cf-token <command> [args...]" >&2; exit 2; }
      exec env CLOUDFLARE_API_TOKEN="$(cat /run/secrets/homelab/cloudflare/api_token)" "$@"
    '')
    (pkgs.writeShellScriptBin "gh-token" ''
      [ $# -gt 0 ] || { echo "usage: gh-token <command> [args...]" >&2; exit 2; }
      exec env GH_TOKEN="$(cat /run/secrets/homelab/github/${host}/token)" ${pkgs.gh}/bin/gh "$@"
    '')
  ];

  home.shellAliases = {
    ag = "ssh ag";
    plex = "ssh plex";
    prox = "ssh prox";
  };
}

