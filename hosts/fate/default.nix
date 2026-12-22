{ ... }: {
  imports = [
    ./configuration.nix
    ../parts/ha-vm/services
    ../parts/netbird-client
    ../../baseline
    ./services
    ./hardware.nix
  ];

}
