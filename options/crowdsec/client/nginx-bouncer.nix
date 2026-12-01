{
  rlib,
  config,
  pkgs,
  lib,
  ...
}:
let
  cfgTop = config.custom.crowdsec;
  clientCfg = cfgTop.client;
  cfg = clientCfg.bouncers.nginx;
  luaCs = config.services.crowdsec-nginx-bouncer.package;

  appsecUrl = "http://127.0.0.1:${toString clientCfg.appsecPort}";

  crowdsecUser = config.systemd.services.crowdsec.serviceConfig.User;
  crowdsecGroup = config.systemd.services.crowdsec.serviceConfig.Group;

  bouncerConfTemplate = pkgs.replaceVars ./bouncer.conf {
    apiUrl = clientCfg.mainHost.apiUrl;
    appsecUrl = appsecUrl;
    banTemplate = "${luaCs}/templates/ban.html";
  };
in
lib.mkIf (cfg.enable && clientCfg.enable && cfgTop.enable) {
  users.users.crowdsec.extraGroups = [ "nginx" ];

  services.crowdsec-nginx-bouncer = {
    enable = true;
    apiUrl = clientCfg.mainHost.apiUrl;
    appsecUrl = appsecUrl;

    registerBouncer.enable = false;
  };

  systemd.tmpfiles.rules = [
    "a+ /var/lib/crowdsec - - - - u:nginx:--x"
    "a+ /var/lib/crowdsec/nginx-bouncer.conf - - - - u:nginx:r"
  ];

  systemd.services."crowdsec-nginx-bouncer-register" = rec {
    wantedBy = [ "multi-user.target" ];
    after = [ "crowdsec.service" ];
    requires = after;
    before = [ "nginx.service" ];

    serviceConfig = {
      Type = "oneshot";
      User = crowdsecUser;
      Group = crowdsecGroup;
      SupplementaryGroups = [ "nginx" ];
    };

    script = ''
      KEYPATH=$(cat ${cfg.apiKeyPath})
      cat ${bouncerConfTemplate} | ${lib.getExe pkgs.gnused} "s#__API_KEY__#$KEYPATH#g" > "${config.services.crowdsec-nginx-bouncer.configPath}"
      chown ${crowdsecUser}:nginx ${config.services.crowdsec-nginx-bouncer.configPath}
      chmod 0640 ${config.services.crowdsec-nginx-bouncer.configPath}
    '';
  };

}
