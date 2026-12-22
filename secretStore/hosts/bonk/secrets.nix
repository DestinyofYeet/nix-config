{ keys, ... }@inputs:
let
  authed = keys.authed ++ [ keys.hosts.bonk.hostKey ];
in
{
  "nextcloud-root-pw.age".publicKeys = authed;

  "vm-ha-hostkey-ed25519.age".publicKeys = authed;
  "vm-ha-hostkey-rsa.age".publicKeys = authed;

  "nix-notify-github.age".publicKeys = authed;
  "nix-notify-email.age".publicKeys = authed;

  "netbird-datastore-key.age".publicKeys = authed;
  "netbird-turn-secret-key.age".publicKeys = authed;
  "netbird-relay-key.age".publicKeys = authed;
}
