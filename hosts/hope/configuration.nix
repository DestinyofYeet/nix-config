{ lib, ... }: {

  system.stateVersion = "26.05";
  networking = {
    hostName = "hope";
    networkmanager.enable = true;
  };

  console.keyMap = "de";

  services.smartd.enable = lib.mkForce false;
}
