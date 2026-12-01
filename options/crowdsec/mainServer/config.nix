{ config, lib, ... }:
let
  topCfg = config.custom.crowdsec;
  cfg = config.custom.crowdsec.mainServer;
in
lib.mkIf (topCfg.enable && cfg.enable) {

  services.crowdsec = {
    enable = true;
    autoUpdateService = true;

    hub = cfg.hub;

    settings = {
      acquisitions = cfg.acquisitions ++ [
        {
          source = "appsec";
          appsec_configs =
            cfg.appsec ++ (map (x: x.name) (builtins.filter (e: e.enable && e.type == "appsec") topCfg.rules));
          listen_addr = "127.0.0.1:${toString cfg.listen.appsecPort}";
          labels.type = "appsec";
        }
      ];

      config.api.server.listen_uri = "127.0.0.1:${toString cfg.listen.apiPort}";
    };
  };

  services.crowdsec-nginx-bouncer = lib.mkIf (cfg.bouncers.nginx.enable) {
    enable = true;
    apiUrl = "http://127.0.0.1:${toString cfg.listen.apiPort}";
    appsecUrl = "http://127.0.0.1:${toString cfg.listen.appsecPort}";
  };

  services.crowdsec-firewall-bouncer = lib.mkIf (cfg.bouncers.firewall.enable) {
    enable = true;

    registerBouncer = {
      enable = true;
    };
  };

  systemd.services.crowdsec-post = {
    wantedBy = [ "multi-user.target" ];
    after = [ "crowdsec.service" ];
    script =
      let
        cscli = "/run/current-system/sw/bin/cscli";
        allowlist = "allowed";
      in
      ''
        ${cscli} allowlists delete ${allowlist} || true
        ${cscli} allowlists create ${allowlist} -d "allowed IPs"
        ${cscli} allowlists add ${allowlist} ${lib.concatStringsSep " " cfg.ipWhitelist}
      '';
  };

  users.users.crowdsec = {
    extraGroups = [ "nginx" ];
  };

  systemd.services."nginx" = rec {
    wantedBy = [ "network.target" ];

    requires = [ "crowdsec-nginx-bouncer-register.service" ];
    after = requires;
  };

  systemd.services."crowdsec-nginx-bouncer-register.service" = rec {
    wantedBy = [ "network-online.target" ];
    requires = [ "crowdsec.target" ];

    after = requires;
    before = [ "nginx.service" ];
  };
}
