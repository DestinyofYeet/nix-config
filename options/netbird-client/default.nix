{
  flake,
  lib,
  config,
  pkgs,
  secretStore,
  ...
}:
let
  inherit (lib) mkOption types mkEnableOption;
  cfg = config.custom.netbird-client;

  secrets = secretStore.getHostSecrets "common";

  bonk = flake.nixosConfigurations.bonk.config;
  server = bonk.services.netbird.server;

  # Clients take their packages from the same package set as the server
  # (bonk), so they always run the server's version.
  serverPkgs = bonk.custom.netbird.pkgs;
in
{
  options.custom.netbird.pkgs = mkOption {
    description = ''
      The package set the netbird server takes its packages from. Only bonk's
      value is used: every client follows it.
    '';
    type = types.raw;
    default = pkgs;
    defaultText = lib.literalExpression "pkgs";
  };

  options.custom.netbird-client = {
    enable = mkEnableOption "wether to enable the netbird client";

    kind = mkOption {
      description = "The kind of device the client runs on.";
      type = types.enum [
        "client"
        "server"
      ];
    };

    name = mkOption {
      description = "The name to use";
      default = "default";
    };

    port = mkOption {
      description = "The port to listen on";
      type = types.port;
      default = 51820;
    };

    interface = mkOption {
      description = "The name of the interface";
      type = types.str;
      default = "nb0";
    };

    user = mkOption {
      description = "The user to grant netbird access to";
      type = types.str;
      default = "ole";
    };
  };

  config = lib.mkIf (cfg.enable) {
    age.secrets = {
      netbird-setup-key.file = secrets.getSecret "netbird-setup-key";
    };

    users.users = lib.mkIf (cfg.kind == "client") {

      ${cfg.user}.extraGroups = [
        "netbird-${cfg.name}"
      ];
    };

    services.resolved.enable = true;

    services.netbird = {
      package = serverPkgs.netbird;
      ui.package = serverPkgs.netbird-ui;
    };

    services.netbird.clients.${cfg.name} = {
      inherit (cfg) port interface;

      environment.NB_MANAGEMENT_URL = "https://${server.domain}";

      login = {
        enable = true;
        setupKeyFile = config.age.secrets.netbird-setup-key.path;
      };
    };
  };
}
