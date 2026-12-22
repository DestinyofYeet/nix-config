{ ... }: {
  imports = [
    ./configuration.nix
    ../parts/ha-vm/services
    ../../baseline
    ./services
    ./hardware.nix
    ../parts/netbird-client
  ];

}
