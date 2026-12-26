{
  secretStore,
  config,
  lib,
  pkgs,
  ...
}:
let
  machines = import ../../../../custom/nebula/machines.nix;

  # Members of the Patroni/etcd cluster, by name in machines.nix.
  haNodes = [
    "nix-server-ha-vm"
    # "bonk-ha-vm"
    "teapot-ha-vm"
    "hope"
    "fate"
  ];

  nodeIp = name: machines.${name}.ip;

  cidr = "172.27.255.0/24";

  commonSecrets = secretStore.getServerSecrets "common";
in
{
  age.secrets =
    let
      ownership = {
        owner = "patroni";
        group = "patroni";
      };
    in
    {
      patroni-superuser-pw = {
        file = commonSecrets.getSecret "ha-vm-patroni-superuser-pw";
      }
      // ownership;

      patroni-replicationuser-pw = {
        file = commonSecrets.getSecret "ha-vm-patroni-replication-pw";
      }
      // ownership;
    };

  # libpq enables TCP keepalives but uses the kernel timers (default: first
  # probe after 2h). A half-open connection to the leader (e.g. after a nebula
  # hiccup) then hangs Patroni's HA loop or the walreceiver for hours.
  boot.kernel.sysctl = {
    "net.ipv4.tcp_keepalive_time" = 60;
    "net.ipv4.tcp_keepalive_intvl" = 10;
    "net.ipv4.tcp_keepalive_probes" = 6;
  };

  services.patroni = {
    enable = true;

    softwareWatchdog = true;

    name = config.networking.hostName;

    postgresqlPackage = pkgs.postgresql_18;

    nodeIp = nodeIp config.networking.hostName;
    otherNodesIps = map nodeIp (lib.filter (n: n != config.networking.hostName) haNodes);

    scope = "haCluster";

    environmentFiles = {
      PATRONI_REPLICATION_PASSWORD = config.age.secrets.patroni-replicationuser-pw.path;
      PATRONI_SUPERUSER_PASSWORD = config.age.secrets.patroni-superuser-pw.path;
    };

    settings = {
      etcd3 = {
        hosts = map (n: "${nodeIp n}:2379") haNodes;
      };

      bootstrap = {
        dcs = {
          ttl = 30;
          loop_wait = 10;
          retry_timeout = 10;
          maximum_lag_on_failover = 1048576;
          check_timeline = true;

          # Patroni takes these from the DCS and ignores them in the local
          # postgresql.parameters. bootstrap.dcs only applies when the cluster
          # is first created; on the running cluster set them with
          # `patronictl edit-config -p <name>=<value>`.
          postgresql.parameters = {
            # Keep enough WAL for a replica that drops out for a while to
            # catch up by streaming instead of needing a full reinit.
            wal_keep_size = "2GB";
          };
        };
      };

      postgresql = {
        use_pg_rewind = true;

        authentication = {
          superuser.username = "postgres";
          replication.username = "replicationuser";
        };

        parameters = {
          shared_buffers = "1GB";
          effective_cache_size = "3GB";
          maintenance_work_mem = "256MB";
          synchronous_commit = "on";
          unix_socket_directories = "/tmp";
          max_connections = 200;
          max_wal_senders = 10;
          max_replication_slots = 10;

          wal_level = "replica";
          wal_log_hints = "on";
        };

        pg_hba =
          let
            cfg = config.services.patroni.settings.postgresql.authentication;
          in
          [
            "host replication ${cfg.replication.username} ${cidr} scram-sha-256"
            "host all ${cfg.superuser.username} ${cidr} scram-sha-256"
            "host all all ${cidr} scram-sha-256"
            "host all all 127.0.0.1/32 scram-sha-256"
          ];
      };
    };

  };
}
