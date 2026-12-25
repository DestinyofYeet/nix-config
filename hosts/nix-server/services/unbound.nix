{ config, pkgs, lib, ... }:

let
  root-domain = "nix-server.infra.wg";
  ip = "192.168.1.1";

  nebulaIp = (import ../../../custom/nebula/machines.nix).${config.networking.hostName}.ip;

  # Addresses unbound serves DNS on. Deliberately not 0.0.0.0: that would also
  # grab 127.0.0.53:53, which systemd-resolved's stub needs (resolved routes
  # nb.ole.blue to netbird and everything else to unbound on 127.0.0.1).
  # nb0 is left out too, netbird runs its own resolver there.
  listen-addresses = [
    "127.0.0.1"
    "::1"
    ip # enp42s0, home LAN
    "192.168.3.1" # microvm-bridge
    nebulaIp # nebula.yeet
    "10.100.0.4" # wg0
    "172.17.0.1" # docker0
  ];
  build-subdomains =
    build-domain: build-ip: sub-domains:
    (map (sub-domain: (wrap-string "${sub-domain}.${build-domain}. IN A ${build-ip}")) sub-domains);

  wrap-string = string: ''"${string}"'';

  zone-file = pkgs.writeText "local.ole.blue.zone" ''
    $TTL 86400

    @  IN  SOA ns.local.ole.blue ole@uwuwhatsthis.de. (
      2024100501   ; YYYYMMDDNN Serial
      3600         ; Refresh
      1800         ; Retry
      1209600      ; Expire
      86400        ; Minimum TTL
    ) IN NS ns.local.ole.blue.

    ns.local.ole.blue.   IN A ${ip}
    local.ole.blue.      IN A ${ip}
    *.local.ole.blue.    IN A ${ip}
  '';
in
{
  services.unbound = {
    user = "nginx";
    enable = true;
    checkconf = true;
    resolveLocalQueries = true;

    # localControlSocketPath = "/run/unbound/unbound.ctl";

    settings = {
      server = {
        interface = lib.concatMap (addr: [
          "${addr}@53"
          "${addr}@853"
        ]) listen-addresses;

        # bind even if an interface (nebula, wg0, docker0) isn't up yet
        ip-freebind = true;
        access-control = [
          "0.0.0.0/0 allow"
          "::0/0 allow"
          "127.0.0.1/0 allow"
        ];

        tls-service-key = "/var/lib/acme/local.ole.blue/key.pem";
        tls-service-pem = "/var/lib/acme/local.ole.blue/fullchain.pem";

        # https-port = "8853";

        harden-glue = true;
        harden-dnssec-stripped = true;
        use-caps-for-id = false;
        prefetch = true;
        edns-buffer-size = 1232;

        # Custom settings
        hide-identity = true;
        hide-version = true;

        # no quotes
        local-zone = [ "${root-domain}. static" ];

        # needs quotes
        local-data = [
          ''"${root-domain}. IN A ${ip}"''
        ]
        # ++ build-subdomains "nix-server.infra.wg" "${ip}" [
        #   "jellyfin"
        #   "firefly"
        #   "cache"
        #   "hydra"
        #   "qbittorrent"
        #   "sonarr"
        #   "prowlarr"
        #   "navidrome"
        #   "syncthing"
        # ];
        ;
      };

      # I want the unbound server to have a local storage of the zone data incase the internet goes out
      auth-zone = [
        {
          name = wrap-string "local.ole.blue";
          zonefile = wrap-string "${zone-file}";
        }
      ];

      forward-zone = [
        {
          name = ".";
          forward-addr = [
            # 853 for tls
            "9.9.9.9@853"
            "8.8.8.8@853"
            "1.1.1.1@853"
          ];
          forward-tls-upstream = true;
        }
      ];
    };
  };
}
