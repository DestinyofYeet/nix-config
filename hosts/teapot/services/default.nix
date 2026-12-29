{ lib, ... }:
{
  imports = [
    ./acme.nix
    ../../parts/ha-haproxy
    ../../parts/idp/cert.nix
    ./sshd.nix
    ./nginx.nix
    ./fail2ban.nix
    # ./netdata.nix
    # ./docker.nix
    # ./ghost.nix
    # ./mailserver_simple_nixos.nix
    ./matrix.nix
    ./coturn.nix
    # ./hydra.nix
    ./nix-serve.nix
    ./taskchampion-server.nix
    # ./home-proxy.nix
    ./postgresql.nix
    ./forgejo.nix
    ./nix-search.nix
    ./ntfy.nix
    ./mealie.nix
    # ./minecraft-server.nix
    ./atuin.nix
    ./strichliste-demo.nix
    # ./github-runner.nix
    ./mastdodon.nix
    ./livekit.nix
    ../../parts/vaultwarden/config.nix
    ../../parts/idp/config.nix
    (import ../../parts/uptime.nix "uptime.ole.blue")
    ./syncthing.nix
    ./virtualisation.nix
    (import ../../parts/gatus/gatus.nix {
      domain = "status.ole.blue";
      filter = [
        "cache.ole.blue"
        "ole.blue-anubis"
        "task-sync.services.nb.ole.blue"
      ];
    })
    ./molly.nix
    ./anubis.nix
    ./homepage.nix
    ./stalwart.nix
    ./bulwark.nix
    ./crowdsec.nix
  ];

  services.smartd.enable = lib.mkForce false;
}
