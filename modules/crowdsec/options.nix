{
  lib,
  pkgs,
  rlib,
  config,
  inputs,
  flake,
  ...
}:
let
  inherit (lib) mkOption types mkEnableOption;

  mkSubmoduleOption =
    sub-cfg:
    mkOption {
      default = { };
      type = types.submodule { options = sub-cfg; };
    };

  vpnMachines = import ../../custom/nebula/machines.nix;

in
{
  options.custom.crowdsec = {
    enable = mkEnableOption "wether to enable custom crowdsec stuff";

    rules = mkOption {
      description = "Rules to install. Will preprend '/etc/crowdsec' to the name";
      type = types.listOf (
        types.submodule {
          options = {

            name = mkOption {
              type = types.str;
            };

            description = mkOption {
              type = types.nullOr types.str;
            };

            content = mkOption {
              type = types.attrs;
            };

            enable = mkOption {
              type = types.bool;
              default = true;
            };

            type = mkOption {
              type = types.enum [
                "parser"
                "appsec"
              ];
            };
          };
        }
      );
      default = import ./rules.nix { inherit flake; };
    };

    client = {
      enable = mkEnableOption "wether to enable a thin crowdsec client";

      mainHost = mkSubmoduleOption {
        name = mkOption {
          type = types.str;
          description = "The host that holds the main crowdsec config";
        };

        apiUrl = mkOption {
          type = types.str;
          description = "The apiUrl of the main config";
          default = "http://${vpnMachines.${config.custom.crowdsec.client.mainHost.name}.ip}:5896";
        };
      };

      appsecPort = mkOption {
        type = types.port;
        description = "The appsec port";
        default = 7442;
      };

      bouncers = mkSubmoduleOption {
        nginx = mkSubmoduleOption {
          enable = mkEnableOption "wether to enable the nginx bouncer";

          apiKeyPath = mkOption {
            type = types.path;
            description = "The path to the api key";
          };
        };

        firewall = mkSubmoduleOption {
          enable = mkEnableOption "wether to enable the firewall bouncer";

          apiKeyPath = mkOption {
            type = types.path;
            description = "The path to the api key";
          };
        };
      };

    };

    mainServer = {
      enable = mkEnableOption "wether to enable the main analysis engine";

      listen = mkSubmoduleOption {
        apiPort = mkOption {
          type = types.port;
        };

        appsecPort = mkOption {
          type = types.port;
        };
      };

      ipWhitelist = mkOption {
        type = types.listOf types.str;
      };

      hub = mkOption {
        type = types.attrs;
      };

      acquisitions = mkOption {
        type = types.listOf types.attrs;
      };

      appsec = mkOption {
        type = types.listOf types.str;
      };

      bouncers = mkSubmoduleOption {
        nginx = mkSubmoduleOption {
          enable = mkEnableOption "wether to enable the nginx bouncer";
        };

        firewall = mkSubmoduleOption {
          enable = mkEnableOption "wether to enable the firewall bouncer";
        };
      };
    };
  };

  config =
    let
      cfg = config.custom.crowdsec;

      getDir =
        input:
        if input == "appsec" then
          "appsec-configs/custom"
        else if input == "parser" then
          "parsers/s02-enrich"
        else
          throw "unexpected rule type ${input}";

      extraRules = builtins.listToAttrs (
        map (x: {
          name = "crowdsec/${getDir x.type}/${baseNameOf x.name}.yaml";
          value = {
            source = (
              pkgs.writers.writeYAML "rule-${x.type}-${baseNameOf x.name}.yaml" (
                {
                  name = x.name;
                }
                // lib.optionalAttrs (x.description != null) { inherit (x) description; }
                // x.content
              )
            );
          };
        }) (builtins.filter (x: x.enable) cfg.rules)
      );

    in
    lib.mkIf (cfg.enable) {
      systemd.services.crowdsec.reloadTriggers = [ (builtins.toJSON extraRules) ];
      environment.etc = extraRules;

      assertions = lib.flatten (
        lib.map (rule: [
          {
            assertion = rule.type == "parser" -> rule.description != null;
            message = "custom.crowdsec.rules: Rule ${rule.name}: description may not be null on parser types";
          }
          {
            assertion = rule.type == "appsec" -> rule.description == null;
            message = "custom.crowdsec.rules: Rule ${rule.name}: description must be null on appsec types";
          }
        ]) cfg.rules
      );
    };
}
