{
  config,
  secretStore,
  ...
}:
let

  secrets = secretStore.getHostSecrets "teapot";
in
{
  age.secrets =
    let
      ownership = {
        owner = "crowdsec";
      };
    in
    {

      nginx-bouncer-key = {
        file = secrets.getSecret "crowdsec-nginx-bouncer-key";
      }
      // ownership;

      firewall-bouncer-key = {
        file = secrets.getSecret "crowdsec-firewall-bouncer-key";
      }
      // ownership;

    };

  # register with `cscli lapi register --machine <name> --url <vpnip>`
  # then go to mainHost and `cscli machines validate <name>`
  custom.crowdsec = {
    enable = true;
    client = {
      enable = true;

      mainHost = {
        name = "bonk";
      };

      bouncers = {
        nginx = {
          enable = true;

          apiKeyPath = config.age.secrets.nginx-bouncer-key.path;
        };

        firewall = {
          enable = true;

          apiKeyPath = config.age.secrets.firewall-bouncer-key.path;
        };
      };
    };
  };
}
