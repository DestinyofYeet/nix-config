{ config, secretStore, ... }:
let
  secrets = secretStore.getHostSecrets "fate";
in
{
  age.secrets = {
    wireguard-priv-key.file = secrets.getSecret "wireguard-proxy";
  };

  networking.wireguard = {
    enable = true;

    interfaces = {
      wg1 = {
        privateKeyFile = config.age.secrets.wireguard-priv-key.path;
        listenPort = 5895;
        ips = [ "10.100.0.1/32" ];
        peers = [
          {
            allowedIPs = [
              "10.100.0.2/32"
            ];
            publicKey = "szsENcR5QjJQhuToGheCGCNXiCJFW83rXrlBQL+6NmE=";
          }
        ];

      };
    };
  };

  networking.firewall.allowedUDPPorts = [ config.networking.wireguard.interfaces.wg1.listenPort ];
}
