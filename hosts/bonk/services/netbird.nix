{ config, secretStore, ... }:
let
  domain = "netbird.ole.blue";

  inherit (config.services.netbird.server) management signal;
  ws = port: {
    proxyPass = "http://127.0.0.1:${toString port}";
    proxyWebsockets = true;
  };

  clientId = "cgWQpt6tSIBZDRgPnSyllisZoezrUxAA6Ro3PEL4";
  issuer = "https://idp.ole.blue/application/o/netbird";

  secrets = secretStore.getHostSecrets "bonk";
in
{
  age.secrets = {
    netbird-datastore-key.file = secrets.getSecret "netbird-datastore-key";
    netbird-turn-secret-key.file = secrets.getSecret "netbird-turn-secret-key";
    netbird-relay-key.file = secrets.getSecret "netbird-relay-key";
  };

  services.netbird.server = {
    enable = true;
    enableNginx = true;
    inherit domain;

    dashboard.settings = {
      AUTH_AUTHORITY = issuer;
      AUTH_CLIENT_ID = clientId;
      AUTH_AUDIENCE = clientId;
      AUTH_REDIRECT_URI = "/nb-auth";
      AUTH_SILENT_REDIRECT_URI = "/nb-silent-auth";
      AUTH_SUPPORTED_SCOPES = "openid profile email offline_access";
    };

    management = {
      oidcConfigEndpoint = "${issuer}/.well-known/openid-configuration";
      turnDomain = domain; # also used for the STUN address
      settings = {
        HttpConfig = {
          AuthAudience = clientId;
          AuthUserIDClaim = "sub";
        };
        DataStoreEncryptionKey._secret = config.age.secrets.netbird-datastore-key.path;
        TURNConfig = {
          Turns = [ ];
          Secret._secret = config.age.secrets.netbird-turn-secret-key.path;
        };
        Relay = {
          Addresses = [ "rels://${domain}:443" ];
          CredentialsTTL = "24h";
          Secret._secret = config.age.secrets.netbird-relay-key.path;
        };
        PKCEAuthorizationFlow.ProviderConfig = {
          ClientID = clientId;
          Audience = clientId;
          UseIDToken = true;
        };
      };
    };
  };

  services.netbird.relay = {
    enable = true;
    openFirewall = true; # STUN only, UDP 3478
    authSecretFile = config.age.secrets.netbird-relay-key.path;
    settings = {
      listen-address = "127.0.0.1:33080";
      exposed-address = "rels://${domain}:443";
      enable-stun = true;
    };
  };

  services.nginx.virtualHosts.${domain} = {
    enableACME = true;
    forceSSL = true;
    locations = {
      "/relay" = ws 33080;
      "/ws-proxy/management" = ws management.port;
      "/ws-proxy/signal" = ws signal.port;
    };
  };
}
