{
  config,
  secretStore,
  ...
}:
let

  secrets = secretStore.getHostSecrets "teapot";
in
{
  age.secrets = {
    nginx-bouncer-key = {
      file = secrets.getSecret "crowdsec-nginx-bouncer-key";
      owner = "crowdsec";
    };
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

      nginx-bouncer = {
        enable = true;

        apiKeyPath = config.age.secrets.nginx-bouncer-key.path;
      };
    };
  };
}
