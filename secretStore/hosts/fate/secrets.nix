{ keys, ... }@inputs:
let
  authed = keys.authed ++ [
    keys.hosts.fate.hostKey
  ];
in
{
  "wireguard-proxy.age".publicKeys = authed;
}
