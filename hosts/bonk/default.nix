{ ... }:
{
  imports = [
    ./configuration.nix
    ../../baseline
    ../parts/netbird-client
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./networking.nix
    ./services
    ./vms
  ];
}
