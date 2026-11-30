{
  config,
  pkgs,
  lib,
  ...
}:
{
  virtualisation.oci-containers.containers."firefly-iii-fints-importer" = {
    image = "benkl/firefly-iii-fints-importer:2026-05-23";
    volumes = [
      "${
        lib.custom.settings.${config.networking.hostName}.paths.configs
      }/firefly-iii-fints-importer:/data/configurations"
    ];
    ports = [ "7070:8080" ];
  };

  systemd.services."import-firefly-data" = {
    serviceConfig = {
      Type = "oneshot";
    };

    script =
      let
        to = "ole@ole.blue";
      in
      ''
        output=$(${pkgs.curl}/bin/curl -X GET "http://localhost:7070/?automate=true&config=targobank.json")
        {
          echo "To: ${to}"
          echo "Subject: Imported Firefly-III data"
          echo "MIME-Version: 1.0"
          echo "Content-Type: text/html; charset=UTF-8"
          echo "Content-Transfer-Encoding: 8bit"
          echo ""

          echo $output
        } | ${pkgs.msmtp}/bin/msmtp -a firefly ${to} --set-to-header=on
      '';
  };

  systemd.timers."import-firefly-data" = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 1:00:00";
      Unit = "import-firefly-data.service";
    };
  };

  services.nginx.virtualHosts."firefly-importer.local.ole.blue" =
    lib.custom.settings.${config.networking.hostName}.nginx-local-ssl
    // {
      locations."/" = {
        proxyPass = "http://localhost:7070";
      };
    };
}
