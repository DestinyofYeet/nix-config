{ inputs, ... }:
{
  imports = [
    ../../baseline
    ./configuration.nix
    ./acls.nix
    ../parts/netbird-client
  ];
}
