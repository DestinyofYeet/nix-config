{
  config,
  lib,
  pkgs,
  deluge-pkgs,
  ...
}:
{

  age.secrets = {
    airvpn-deluge = {
      file = ../secrets/airvpn-deluge.age;
      path = "/etc/wireguard/wg1.conf";
    };

    deluge-password-file = {
      file = ../secrets/deluge-password-file.age;
    };
  };

  services.deluge = {
    enable = true;
    web.enable = true;
    dataDir = "/mnt/data/configs/deluge";

    package = deluge-pkgs.deluge-2_x.override {

      # https://github.com/NixOS/nixpkgs/issues/540545
      python3Packages = deluge-pkgs.python3Packages.overrideScope (
        final: prev: {
          setuptools = prev.setuptools_80;
        }
      );
    };

    inherit (lib.custom.settings.${config.networking.hostName}) user group;
  };

  systemd.services.deluged.serviceConfig.NetworkNamespacePath = "/var/run/netns/deluge";

  systemd.services.deluged.serviceConfig.ExecStart =
    lib.mkForce "${config.services.deluge.package}/bin/deluged --do-not-daemonize --config /mnt/data/configs/deluge/.config/deluge --ui-interface 10.1.2.1";

  systemd.services.deluged.requires = [ "namespace-deluge.service" ];

  systemd.services.deluged.after = [ "namespace-deluge.service" ];

  customLibs.networkNamespaces = {
    enable = true;
    spaces = {
      deluge = {
        enable = true;
        upholdsServices = [
          "deluged.service"
          "delugeweb.service"
        ];
        networkIpIn = "10.1.2.1";
        networkIpOut = "10.1.2.2";
        wireguardConfigPath = config.age.secrets.airvpn-deluge.path;
        iptableChains = [
          "PREROUTING -p tcp --dport 58846 -j DNAT --to-destination 10.1.2.1:58846"
          # only NAT what goes into the namespace; an unrestricted MASQUERADE also
          # rewrites loopback traffic (e.g. 127.0.0.1 -> 127.0.0.53 shows up as
          # 192.168.3.1), which makes systemd-resolved's stub drop every query
          "POSTROUTING -o deluge-veth0 -j MASQUERADE"
        ];
      };
    };
  };

  services.nginx.virtualHosts = {
    "deluge.local.ole.blue" = lib.custom.settings.${config.networking.hostName}.nginx-local-ssl // {
      locations."/" = {
        proxyPass = "http://localhost:8112";

        extraConfig = ''
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;

          # Prevent gzip encoding issues
          proxy_set_header Accept-Encoding "";

          # If necessary, disable buffer to get immediate response from upstream
          proxy_buffering off;
        '';
      };
    };
  };

  services.prometheus.exporters.deluge = {
    enable = true;

    delugeHost = "10.1.2.1";

    delugePasswordFile = config.age.secrets.deluge-password-file.path;

    exportPerTorrentMetrics = true;
  };
}
