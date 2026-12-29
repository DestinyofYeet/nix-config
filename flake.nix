{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";

    stable-nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    old-nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

    paperless-pkgs.url = "github:NixOS/nixpkgs/02c087f3fe673c9e317f206a627cb6b910336dbe";

    deluge-pkgs.url = "github:NixOS/nixpkgs/241313f4e8e508cb9b13278c2b0fa25b9ca27163";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    add-replay-gain = {
      url = "github:DestinyofYeet/add_replay_gain";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    networkNamespaces = {
      url = "github:DestinyofYeet/namespaces.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    prometheus-qbit = {
      url = "github:DestinyofYeet/prometheus-qbitorrent.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    shell-aliases = {
      url = "github:DestinyofYeet/shell-aliases.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    prpr-muttkalendar = {
      url = "github:DestinyofYeet/Muttkalendar";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    simple-nixos-mailserver = {
      url = "gitlab:simple-nixos-mailserver/nixos-mailserver/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helix = {
      url = "github:helix-editor/helix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # waybar-taskwarrior = {
    #   url = "git+https://git.ole.blue/DestinyofYeet/waybar-taskwarrior.rs";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    setup-env-rs = {
      url = "git+https://git.ole.blue/DestinyofYeet/setup-env.rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nuscht-search = {
      url = "github:NuschtOS/search";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    auto-add-torrents = {
      url = "git+https://git.ole.blue/DestinyofYeet/auto-add-torrents-python";
      # url = "path:///home/ole/github/auto-add-torrents-python";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    yazi = {
      url = "github:sxyazi/yazi";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    yazi-flavors = {
      url = "github:yazi-rs/flavors";
      flake = false;
    };

    microvm-nix = {
      url = "github:astro/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hardware = {
      url = "github:NixOS/nixos-hardware";
    };

    nix-minecraft.url = "github:Infinidoge/nix-minecraft";

    nix-joint-venture = {
      url = "github:nix-joint-venture/nix-joint-venture";
      # url = "github:DestinyofYeet/nix-joint-venture";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nc4nix = {
      url = "github:helsinki-systems/nc4nix";
      flake = false;
    };

    argon40-nix = {
      url = "github:guusvanmeerveld/argon40-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    nix-monitored.url = "github:ners/nix-monitored";

    squid-api = {
      url = "git+https://git.ole.blue/DestinyofYeet/squid-api";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    strichliste-rs = {
      url = "git+https://git.ole.blue/strichliste-rs/strichliste-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate-nix = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    };

    anyrun-custom-command = {
      # url = "git+file:///home/ole/github/rest/anyrun-custom-command";
      url = "github:DestinyofYeet/anyrun-custom-command";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable"; # got nuked

    tiddl-nix.url = "github:DestinyofYeet/tiddl.nix";

    # lix = {
    #   url = "https://git.lix.systems/lix-project/lix/archive/main.tar.gz";
    #   flake = false;
    # };

    # lix-module = {
    #   url = "https://git.lix.systems/lix-project/nixos-module/archive/main.tar.gz";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.lix.follows = "lix";
    # };

    authentik-nix.url = "github:nix-community/authentik-nix";

    nb-rs = {
      url = "git+https://git.ole.blue/DestinyofYeet/nb-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    typ2anki.url = "git+https://git.ole.blue/typ2anki/typ2anki?submodules=1";

    clean-unused-files.url = "git+https://git.ole.blue/DestinyofYeet/clean-qbittorrent-rs";
    nix-alien.url = "github:thiagokokada/nix-alien";

    niri-flake.url = "github:sodiboo/niri-flake";

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      # inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/develop";

    ds-nom-layer = {
      url = "git+https://git.ole.blue/DestinyofYeet/ds-nom-layer";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rlib = {
      url = "git+https://git.ole.blue/DestinyofYeet/rlib/";
    };

    strichliste = {
      # url = "git+file:///home/ole/github/rest/strichliste-samu";
      url = "github:semmelsamu/strichliste";
    };

    homepage = {
      url = "git+https://git.ole.blue/DestinyofYeet/website.git";
      # inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-notify = {
      # url = "git+file:///home/ole/github/rest/nix-notify";
      url = "git+https://git.ole.blue/DestinyofYeet/nix-notify";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ts3-noweb.url = "github:Jokler/ts3client-noweb-nix";

    crowdsec-nginx-bouncer = {
      url = "github:laontme/crowdsec-nginx-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      agenix,
      nur,
      ...
    }@inputs:
    let
      inherit self;

      lib = nixpkgs.lib.extend (
        self: super: {
          custom = import ./lib {
            inherit inputs;
            lib = self;
          };

          # inherit (inputs.rlib.lib) mkMerge mkIf;
        }
      );

      custom = import ./custom { inherit lib; };

      baseline-modules = [
        home-manager.nixosModules.home-manager
        agenix.nixosModules.default

        ./options/capabilities/options.nix
        ./options/netbird-client

        inputs.microvm-nix.nixosModules.host

        inputs.nix-index-database.nixosModules.default

        inputs.determinate-nix.nixosModules.default

        inputs.nix-notify.nixosModules.x86_64-linux.default
      ];

      serverModules = [
        ./modules/crowdsec
      ];

      non-server-modules = [
        {
          nixpkgs.overlays = [
            nur.overlays.default
            # inputs.helix.overlays.default
            inputs.yazi.overlays.default
            inputs.niri-flake.overlays.niri
            inputs.ts3-noweb.overlays.default
          ];
        }

        inputs.nix-flatpak.nixosModules.nix-flatpak

        nur.modules.nixos.default
        inputs.lanzaboote.nixosModules.lanzaboote
        (
          { ... }:
          {
            environment.systemPackages = [
              inputs.setup-env-rs.packages.x86_64-linux.default
            ];
          }
        )

        inputs.strichliste.nixosModules.strichliste
      ]
      ++ baseline-modules;

      pkg-config = {
        system = "x86_64-linux";
        config = {
          permittedInsecurePackages = [
            "qtwebengine-5.15.19" # teamspeak3
          ];
          allowUnfree = true;
        };
      };

      stable-pkgs = import inputs.stable-nixpkgs pkg-config;
      small-pkgs = import inputs.nixpkgs-small pkg-config;
      old-pkgs = import inputs.old-nixpkgs pkg-config;
      deluge-pkgs = import inputs.deluge-pkgs pkg-config;
      paperless-pkgs = import inputs.paperless-pkgs pkg-config;

      secretStore = import ./secretStore { };

      defaultSpecialArgs = {
        inherit
          inputs
          stable-pkgs
          old-pkgs
          lib
          custom
          home-manager
          secretStore
          deluge-pkgs
          paperless-pkgs
          small-pkgs
          ;
        flake = self;
        rlib = inputs.rlib.lib;
      };

      makeConfigurations =
        configurations:
        builtins.listToAttrs (
          map (configuration: {
            name = configuration;
            value = self.nixosConfigurations.${configuration}.config.system.build.toplevel;
          }) configurations
        );
    in
    {
      # used in microvm config
      inherit defaultSpecialArgs;

      # This is highly advised, and will prevent many possible mistakes
      checks =
        makeConfigurations [
          "main"
          "wattson"
        ]
        // builtins.mapAttrs (system: deployLib: deployLib.deployChecks self.deploy) inputs.deploy-rs.lib;

      nixosConfigurations = {
        nix-server = nixpkgs.lib.nixosSystem {

          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            inputs.add-replay-gain.nixosModules.add-replay-gain
            { nixpkgs.overlays = [ inputs.nix-minecraft.overlay ]; }
            inputs.nix-minecraft.nixosModules.minecraft-servers
            inputs.networkNamespaces.nixosModules.networkNamespaces
            inputs.prometheus-qbit.nixosModules.default
            inputs.auto-add-torrents.nixosModules.default
            inputs.authentik-nix.nixosModules.default
            inputs.clean-unused-files.nixosModules.default
            ./hosts/nix-server

            (
              { ... }:
              {
                capabilities = {
                  customNixInterpreter.enable = true;
                  hardware = {
                    headless.enable = true;
                  };
                };
              }
            )
          ]
          ++ baseline-modules;
        };

        kartoffelkiste = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            ./non-server/hardware/kartoffelkiste.nix
            ./non-server/extra-configurations/kartoffelkiste
            ./non-server

            (
              { ... }:
              {
                capabilities = {
                  hardware = {

                    battery.enable = true;
                    monitor.enable = true;
                  };
                };
              }
            )
          ]
          ++ non-server-modules;
        };

        wattson = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            ./non-server/hardware/wattson.nix
            ./non-server/extra-configurations/wattson
            ./non-server

            (
              { ... }:
              {
                capabilities = {
                  hardware = {
                    battery.enable = true;
                    monitor.enable = true;
                    touch.enable = true;
                    wifi.enable = true;
                    bluetooth.enable = true;
                    keyboardBacklight.enable = true;
                  };
                  wavesurfer-ld.enable = true;
                  strict-networking.enable = true;
                };
              }
            )
          ]
          ++ non-server-modules;
        };

        main = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            ./non-server/hardware/main.nix
            ./non-server/extra-configurations/main
            ./non-server

            (
              { ... }:
              {
                capabilities = {
                  hardware.monitor.enable = true;
                  wavesurfer-ld.enable = true;
                  wallpaperEngine.enable = true;
                };
              }
            )
          ]
          ++ non-server-modules;

        };

        teapot = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            inputs.simple-nixos-mailserver.nixosModules.mailserver
            inputs.nix-minecraft.nixosModules.minecraft-servers
            inputs.strichliste-rs.nixosModules.${system}.default
            { nixpkgs.overlays = [ inputs.nix-minecraft.overlay ]; }
            inputs.authentik-nix.nixosModules.default

            ./hosts/teapot

            (
              { ... }:
              {
                capabilities = {
                  hardware.headless.enable = true;
                  customNixInterpreter.enable = true;
                };
              }
            )
          ]
          ++ baseline-modules
          ++ serverModules;

        };

        bonk = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./hosts/bonk

            (
              { ... }:
              {
                capabilities = {
                  hardware.headless.enable = true;
                  customNixInterpreter.enable = true;
                };
              }
            )
          ]
          ++ baseline-modules
          ++ serverModules;

          specialArgs = defaultSpecialArgs;
        };

        nixie = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [
            # inputs.argon40-nix.nixosModules.default
            # inputs.hardware.nixosModules.raspberry-pi-4

            ./hosts/nixie

            (
              { ... }:
              {
                capabilities = {
                  hardware.headless.enable = true;
                  customNixInterpreter.enable = false;
                };
              }
            )
          ]
          ++ [
            home-manager.nixosModules.home-manager
            ./options/capabilities/options.nix
            agenix.nixosModules.default
          ];

          specialArgs = defaultSpecialArgs // {
            nixos-raspberrypi = inputs.nixos-raspberrypi;
          };
        };

        audioPi = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [
            "${nixpkgs}/nixos/modules/installer/sd-card/sd-image-aarch64.nix"
            inputs.hardware.nixosModules.raspberry-pi-4

            ./hosts/audioPi

            (
              { ... }:
              {
                capabilities = {
                  hardware.headless.enable = true;
                  customNixInterpreter.enable = false;
                  agenix.enable = false;
                  nebulaVpn.enable = false;
                };
              }
            )
          ]
          ++ baseline-modules;

          specialArgs = defaultSpecialArgs;
        };

        hope = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            ./hosts/hope
            ({ ... }: {
              capabilities = {
                hardware.headless.enable = true;
                customNixInterpreter.enable = true;
                storage.lowAmount = true;
              };
            })

          ]
          ++ baseline-modules
          ++ serverModules;
        };

        fate = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            ./hosts/fate
            ({ ... }: {
              capabilities = {
                hardware.headless.enable = true;
                customNixInterpreter.enable = true;
                storage.lowAmount = true;
              };
            })
          ]
          ++ baseline-modules
          ++ serverModules;
        };

        installer-image = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = defaultSpecialArgs;
          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"

            ./baseline/caches.nix
            ./options/capabilities/options.nix

            ({ secretStore, ... }: {
              services.openssh = {
                enable = true;
                settings.PasswordAuthentication = false;
              };

              console.keyMap = "de";

              users.users.root.openssh.authorizedKeys.keys = secretStore.keys.authed;

              capabilities = {
                customNixInterpreter.enable = false;
                hardware.headless.enable = true;
              };
            })
          ];
        };
      };

      images.iso.installer = self.nixosConfigurations.installer-image.config.system.build.isoImage;
      images.audioPi = self.nixosConfigurations.audioPi.config.system.build.sdImage;

      deploy.nodes = {
        nix-server = {
          hostname = "nix-server";
          profiles.system = {
            sshUser = "root";
            # user = "root";
            # interactiveSudo = true;
            path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.nix-server;
          };
        };

        teapot = {
          hostname = "teapot";
          profiles.system = {
            sshUser = "root";
            # user = "root";
            # interactiveSudo = true;
            path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.teapot;
          };
        };

        bonk = {
          hostname = "bonk";
          profiles.system = {
            sshUser = "root";

            path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.bonk;
          };
        };

        nixie = {
          hostname = "nixie";
          profiles.system = {
            sshUser = "root";
            path = inputs.deploy-rs.lib.aarch64-linux.activate.nixos self.nixosConfigurations.nixie;
          };
        };

        hope = {
          hostname = "hope.ole.blue";
          profiles.system = {
            sshUser = "root";
            path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.hope;
          };
        };

        fate = {
          hostname = "fate.ole.blue";
          profiles.system = {
            sshUser = "root";
            path = inputs.deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.fate;
          };
        };
      };
    };
}
