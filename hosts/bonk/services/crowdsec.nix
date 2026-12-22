{
  lib,
  config,
  ...
}:
let
  vpnMachines = import ../../../custom/nebula/machines.nix;
in
{
  custom.crowdsec = {
    enable = true;

    mainServer = {
      enable = true;

      listen = {
        apiPort = 5896;
        appsecPort = 7442;
      };

      ipWhitelist = [
        "127.0.0.1/8"
        "192.168.3.1/24"
        "172.27.255.1/24"
        "172.30.0.0/16" # netbird vpn space
        "45.137.68.119/25" # bonk
        "5.83.152.153" # teapot
        "91.132.144.172" # hope
        "85.202.163.101" # fate
      ];

      hub.collections = [
        "crowdsecurity/linux"
        "crowdsecurity/nginx"
        "crowdsecurity/iptables"
        "crowdsecurity/sshd"
        "crowdsecurity/http-dos"
        "crowdsecurity/appsec-generic-rules"
        "crowdsecurity/appsec-virtual-patching"

        # only listens, does not take action
        # change to appsec-crs-inbandd
        "crowdsecurity/appsec-crs-inband"

        # allow legitimate nextcloud traffic
        # without this you get banned in 3 clicks
        "crowdsecurity/appsec-crs-exclusion-plugin-nextcloud"
      ];

      acquisitions = [
        {
          source = "journalctl";
          journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
          labels.type = "syslog";
        }
        {
          source = "file";
          filenames = [
            "/var/log/nginx/*.log"
          ];

          labels.type = "nginx";
        }
      ];

      appsec = [
        "crowdsecurity/appsec-default"

        # only listens, does not take action until 5+ triggers
        # change to crs-inbound
        "crowdsecurity/crs-inband"

        # "custom/git-exclusions"
      ];

      bouncers = {
        nginx.enable = true;
        firewall.enable = true;
      };
    };
  };

  # services.crowdsec = {
  #   enable = true;
  #   autoUpdateService = true;

  #   hub = {
  #     # find new here: https://app.crowdsec.net/hub/collections
  #     collections = [
  #       "crowdsecurity/linux"
  #       "crowdsecurity/nginx"
  #       "crowdsecurity/iptables"
  #       "crowdsecurity/sshd"
  #       "crowdsecurity/http-dos"
  #       "crowdsecurity/appsec-generic-rules"
  #       "crowdsecurity/appsec-virtual-patching"

  #       # only listens, does not take action
  #       # change to appsec-crs-inbound
  #       "crowdsecurity/appsec-crs"

  #       # allow legitimate nextcloud traffic
  #       # without this you get banned in 3 clicks
  #       "crowdsecurity/appsec-crs-exclusion-plugin-nextcloud"
  #     ];
  #   };

  #   settings = {
  #     acquisitions = [
  #       {
  #         source = "journalctl";
  #         journalctl_filter = [ "_SYSTEMD_UNIT=sshd.service" ];
  #         labels.type = "syslog";
  #       }
  #       {
  #         source = "file";
  #         filenames = [
  #           "/var/log/nginx/*.log"
  #         ];

  #         labels.type = "nginx";
  #       }
  #       {
  #         source = "appsec";

  #         # need to be added to hub.collections
  #         appsec_configs = [
  #           "crowdsecurity/appsec-default"

  #           # only listens, does not take action until 5+ triggers
  #           # change to crs-inbound
  #           "crowdsecurity/crs"

  #           # "custom/git-exclusions"
  #         ];
  #         listen_addr = "127.0.0.1:${appsecPort}";
  #         labels.type = "appsec";
  #       }
  #     ];

  #     config = {
  #       api = {
  #         server = {
  #           # in /var/lib/crowdsec/local_api_credentials.yaml is local config :'(
  #           listen_uri = "127.0.0.1:${apiPort}";
  #         };
  #       };
  #     };
  #   };
  # };

  networking.firewall.extraCommands =
    let
      apiPort = toString config.custom.crowdsec.mainServer.listen.apiPort;
    in
    ''
      iptables -t nat -D PREROUTING -i nebula.yeet -j VPN_REDIRECT 2>/dev/null || true
      iptables -t nat -F VPN_REDIRECT 2>/dev/null || true
      iptables -t nat -X VPN_REDIRECT 2>/dev/null || true

      iptables -t nat -N VPN_REDIRECT
      iptables -t nat -A VPN_REDIRECT \
          -d ${vpnMachines.${config.networking.hostName}.ip} \
          -p tcp --dport ${apiPort} \
          -j DNAT --to-destination 127.0.0.1:${apiPort}
      iptables -t nat -A PREROUTING \
          -i nebula.yeet \
          -j VPN_REDIRECT
    '';

  boot.kernel.sysctl."net.ipv4.conf.all.route_localnet" = 1;

  # environment.etc."crowdsec/appsec-configs/custom-git-exclusions.yaml".text = ''
  #   name: custom/git-exclusions

  #   outofband:
  #     pre_eval:
  #       - filter: req.URL.Path.endsWith("/git-upload-pack")
  #         apply:
  #           - RemoveOutBandRuleByID(901340)
  # '';

}
