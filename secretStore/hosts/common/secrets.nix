{ keys, ... }@inputs:
let
  authed = keys.authed ++ [
    keys.hosts.nix-server.hostKey
    keys.hosts.teapot.hostKey
    keys.hosts.bonk.hostKey
    keys.hosts.nix-server.vms.ha-vm.hostKey
    keys.hosts.teapot.vms.ha-vm.hostKey
    keys.hosts.bonk.vms.ha-vm.hostKey
    keys.hosts.hope.hostKey
    keys.hosts.fate.hostKey
    keys.hosts.main.hostKey
    keys.hosts.wattson.hostKey
  ];
in
{
  "cloudflare-api-env.age".publicKeys = authed;
  "cloudflare-api-token.age".publicKeys = authed;

  "authentik-env.age".publicKeys = authed;
  "authentik-ldap-env.age".publicKeys = authed;
  "authentik-db-pass.age".publicKeys = authed;

  "ha-vm-patroni-replication-pw.age".publicKeys = authed;
  "ha-vm-patroni-superuser-pw.age".publicKeys = authed;

  "vaultwarden-env.age".publicKeys = authed;
  "vaultwarden-private-key.age".publicKeys = authed;
  "vaultwarden-sync-key.age".publicKeys = authed;

  "gatus-env.age".publicKeys = authed;

  "bulwark-admin-hash.age".publicKeys = authed;
  "bulwark-session-secret-key.age".publicKeys = authed;
  "stalwart-prometheus-pw.age".publicKeys = authed;

  "netbird-setup-key.age".publicKeys = authed;
}
