{
  config,
  pkgs,
  custom,
  ...
}:
{
  services.taskchampion-sync-server = {
    enable = true;
    # currently failing sqllite test
    # package = pkgs.callPackage ./pkgs/taskchampion.nix {};
  };

  services.nginx.virtualHosts."task-sync.services.nb.ole.blue" = {
    listenAddresses =
      let
        ips = config.custom.netbird-client.ip;
      in
      [
        ips.v4
        "[${ips.v6}]"
      ];
    locations."/".proxyPass =
      "http://127.0.0.1:${toString config.services.taskchampion-sync-server.port}";

  };
}
