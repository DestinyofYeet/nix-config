{ inputs, ... }: {
  imports = [
    inputs.crowdsec-nginx-bouncer.nixosModules.default
    ./client
    ./mainServer
    ./options.nix
  ];
}
