{
  config,
  secretStore,
  pkgs,
  ...
}:
let
  secrets = secretStore.getHostSecrets "common";
  teapotSecrets = secretStore.getHostSecrets "teapot";
in
{
  age.secrets = {
    admin-hash.file = secrets.getSecret "bulwark-admin-hash";
    session-secret.file = secrets.getSecret "bulwark-session-secret-key";
    bulwark-oidc-secret.file = teapotSecrets.getSecret "bulwark-oidc-secret";
  };

  services.bulwark = {
    enable = true;
    port = 8961;
    hostname = "localhost";
    package = pkgs.callPackage ../../../options/pkgs/bulwark.nix { };

    admin = {
      passwordHashFile = config.age.secrets.admin-hash.path;
    };

    settings = {
      appName = "Webmail";
      jmapServerUrl = "https://mail.ole.blue";
      oauth = {
        enabled = true;
        only = true;
        issuerUrl = "https://idp.ole.blue/application/o/mail/";
        clientId = "S7njab22U6dOpMfUh704YTtT5TAFF5A5KP5BxA3M";
        clientSecretFile = config.age.secrets.bulwark-oidc-secret.path;
        scopes = "openid email profile urn:stalwart:oauth:scope:security urn:stalwart:oauth:scope:settings";
      };

      sessionSecretFile = config.age.secrets.session-secret.path;
      settingsSyncEnabled = true;
      stalwartFeaturesEnabled = true;
    };
  };

  services.nginx.virtualHosts =
    let
      cfg = config.services.bulwark;
    in
    {
      "webmail.ole.blue" = {
        enableACME = true;
        forceSSL = true;

        locations = {
          "/".proxyPass = "http://${cfg.hostname}:${toString cfg.port}";
        };
      };
    };
}
