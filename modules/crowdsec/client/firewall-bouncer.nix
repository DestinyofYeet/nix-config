{ lib, config, ... }:
let
  topCfg = config.custom.crowdsec;
  clientCfg = config.custom.crowdsec.client;
  cfg = config.custom.crowdsec.client.bouncers.firewall;

in
lib.mkIf (topCfg.enable && clientCfg.enable && cfg.enable) {
  services.crowdsec-firewall-bouncer = {
    enable = true;

    registerBouncer.enable = false;

    settings = {
      api_url = clientCfg.mainHost.apiUrl;
    };

    secrets.apiKeyPath = cfg.apiKeyPath;
  };
}
