{
  lib,
  config,
  flake,
  ...
}:
let
  cfgTop = config.custom.crowdsec;
  cfg = config.custom.crowdsec.client;

  crowdsecConfig =
    flake.nixosConfigurations.${config.custom.crowdsec.client.mainHost.name}.config.services.crowdsec;

in
lib.mkIf (cfg.enable && cfgTop.enable) {

  services.crowdsec = {
    enable = true;
    autoUpdateService = true;

    hub = crowdsecConfig.hub;

    settings = {
      acquisitions = crowdsecConfig.settings.acquisitions;
      config.api.server.enable = false;
    };
  };
}
