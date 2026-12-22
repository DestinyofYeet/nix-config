{
  pkgs,
  flake,
  config,
  inputs,
  secretStore,
  lib,
  ...
}:
let
  mkVM = lib.custom.vm.getMkVm {
    inherit pkgs flake config;
    gateway = "192.168.3.1";
    dns = [
      "192.168.3.1"
      "9.9.9.9"
    ];
  };

  secrets = secretStore.getServerSecrets "teapot";
in
{

  age.secrets = {
    # need to create root/persistent folder manually manually
    ha-host-key = {
      file = secrets.getSecret "vm-ha-hostkey-ed25519";
      path = "${config.microvm.stateDir}/ha-vm/root/persistent/hostkey";
      symlink = false;
    };

    ha-host-key-rsa = {
      file = secrets.getSecret "vm-ha-hostkey-rsa";
      path = "${config.microvm.stateDir}/ha-vm/root/persistent/hostkey-rsa";
      symlink = false;
    };
  };

  # microvm = {
  #   vms = lib.mkMerge [
  #     (mkVM "ha-vm" {
  #       ip = "192.168.3.10";
  #       mac = "02:00:00:00:00:04";
  #       config = {
  #         networking.hostName = "teapot-ha-vm";
  #         imports = [
  #           ./baseline
  #           ./ha-vm
  #           inputs.agenix.nixosModules.default
  #           ../../../baseline/nebula.nix
  #           ../../../options/capabilities/options.nix
  #           ../../parts/ha-vm
  #           ../../parts/netbird-client
  #           ../../../options/netbird-client
  #         ];

  #         services.nginx.enable = true;

  #         capabilities = {
  #           hardware.headless.enable = true;
  #         };
  #       };
  #     })
  #   ];
  # };
}
