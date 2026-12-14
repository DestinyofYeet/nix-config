{
  rlib,
  pkgs,
  lib,
  osConfig,
  ...
}:
let

  mkList = string: (lib.flatten (builtins.split " " string));

  noctalia =
    cmd:
    [
      "noctalia"
      "msg"
    ]
    ++ (lib.splitString " " cmd);

  mkAction =
    {
      key,
      splitString ? false,
      whileLocked ? false,
      spawn-sh ? null,
      spawn ? null,
    }:
    if (spawn == null && spawn-sh == null) then
      throw "Either set spawn or spawn-sh in mkAction"
    else
      {
        "${key}" = {
          allow-when-locked = whileLocked;
          action = rlib.mkMerge [
            (rlib.mkIf (spawn-sh != null) {
              inherit spawn-sh;
            })
            (rlib.mkIf (spawn != null) {
              spawn = if splitString then (mkList spawn) else spawn;
            })
          ];
        };
      };

  mkWorkspace = key: workspace: {
    "Mod+${toString key}".action.focus-workspace = workspace;
  };
in
{

  imports = [
    ./niri_custom_options.nix
  ];

  programs.niri = {
    enable = true;

    package = osConfig.programs.niri.package;

    custom = {
      namedWorkspaces = [
        {
          name = "term";
          keybind = "Mod+Shift+t";
          matches = [
            {
              app-id = "org.wezfurlong.wezterm";
            }
          ];
        }
        {
          name = "browser";
          keybind = "Mod+Shift+b";
          matches = [
            {
              app-id = "firefox";
            }
          ];
        }
        {
          name = "pwmgr";
          keybind = "Mod+Shift+p";
          matches = [
            {
              app-id = "bitwarden";
            }
          ];
        }
        {
          name = "comms";
          keybind = "Mod+Shift+c";
          matches = [
            {
              app-id = "signal";
            }
            {
              app-id = "vesktop";
            }
            {
              app-id = "element-desktop";
            }
          ];
        }
        {
          name = "music";
          keybind = "Mod+Shift+m";
          matches = [
            {
              app-id = "tidal-hifi";
            }
          ];
        }
      ];
    };

    settings = {
      environment = {
        QT_QPA_PLATFORM = "wayland";
        QT_QPA_PLATFORMTHEME = "qt5ct";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        QT_AUTO_SCREEN_SCALE_FACTOR = "1";
        QT_STYLE_OVERRIDE = "kvantum";
      };

      hotkey-overlay = {
        skip-at-startup = true;
      };

      screenshot-path = "/tmp/screenshot_%Y-%m-%d_%H-%M-%S.png";

      cursor = {
        theme = "Posy_Cursor_Black";
        size = 8;
      };

      xwayland-satellite = {
        enable = true;
        path = lib.getExe pkgs.xwayland-satellite;
      };

      layout = {
        shadow.color = "#00000000";
        background-color = null;
        focus-ring = {
          enable = false;
        };

        empty-workspace-above-first = true;
      };

      input = {
        keyboard = {
          numlock = true;
          xkb = {
            layout = "de(nodeadkeys)";
            options = "caps:escape";
          };

        };

        mouse = {
          accel-profile = "flat";
        };

        touchpad = {
          dwt = true;
          dwtp = true;

          accel-profile = "flat";
        };

        mod-key = "super";

        workspace-auto-back-and-forth = true;
      };

      workspaces = rlib.mkMerge [
        (rlib.mkIf (lib.custom.isMain osConfig) {
          "comms".open-on-output = "DP-3";
          "music".open-on-output = "DP-3";
        })
        (rlib.mkIf (lib.custom.isLaptop osConfig) {
          "browser".open-on-output = "HDMI-A-1";
          "term".open-on-output = "HDMI-A-1";
        })
      ];

      binds = rlib.mkMerge [
        {
          "Mod+m".action.maximize-column = { };
          "Mod+f".action.fullscreen-window = { };
          "Mod+Shift+q".action.close-window = { };

          "Mod+h".action.focus-column-left = { };
          "Mod+j".action.focus-workspace-down = { };
          "Mod+k".action.focus-workspace-up = { };
          "Mod+l".action.focus-column-right = { };

          "Mod+Shift+h".action.move-column-left-or-to-monitor-left = { };
          "Mod+Shift+l".action.move-column-right-or-to-monitor-right = { };
          "Mod+Shift+j".action.move-window-down-or-to-workspace-down = { };
          "Mod+Shift+k".action.move-window-up-or-to-workspace-up = { };
          "Mod+Ctrl+Shift+j".action.move-column-to-monitor-down = { };
          "Mod+Ctrl+Shift+k".action.move-column-to-monitor-up = { };

          "Mod+Ctrl+h".action.focus-monitor-left = { };
          "Mod+Ctrl+l".action.focus-monitor-right = { };
          "Mod+Ctrl+k".action.focus-monitor-up = { };
          "Mod+Ctrl+j".action.focus-monitor-down = { };

          "Mod+Ctrl+Shift+q".action.quit = { };
        }

        (mkAction {
          key = "XF86AudioRaiseVolume";
          spawn = (noctalia "volume-up");
          whileLocked = true;
        })
        (mkAction {
          key = "XF86AudioLowerVolume";
          spawn = (noctalia "volume-down");
          whileLocked = true;
        })
        (mkAction {
          key = "XF86AudioMute";
          spawn = (noctalia "volume-mute");
          whileLocked = true;
        })
        (mkAction {
          key = "XF86AudioMicMute";
          spawn = (noctalia "mic-mute");
          whileLocked = true;
        })
        (mkAction {
          key = "XF86AudioPlay";
          spawn = (noctalia "media toggle");
          whileLocked = true;
        })
        (mkAction {
          key = "XF86AudioNext";
          spawn = (noctalia "media next");
          whileLocked = true;
        })
        (mkAction {
          key = "XF86AudioPrev";
          spawn = (noctalia "media previous");
          whileLocked = true;
        })

        (mkAction {
          key = "XF86MonBrightnessUp";
          spawn = (noctalia "brightness-up");
          whileLocked = true;
        })

        (mkAction {
          key = "XF86MonBrightnessDown";
          spawn = (noctalia "brightness-down");
          whileLocked = true;
        })

        (mkAction {
          key = "Mod+Return";
          spawn = "${lib.getExe pkgs.wezterm}";
        })

        (mkAction {
          key = "Mod+d";
          spawn = (noctalia "panel-toggle launcher");
        })

        (mkAction {
          key = "Mod+Ctrl+Shift+l";
          spawn = "${lib.getExe' pkgs.systemd "loginctl"} lock-session";
          splitString = true;
        })

        {
          "Mod+Shift+S".action.screenshot = {
            show-pointer = false;
          };

          "Print".action.screenshot = {
            show-pointer = false;
          };
        }

        (mkAction {
          key = "Mod+P";
          spawn-sh = "${lib.getExe' pkgs.wl-mirror "wl-mirror"} $(niri msg --json focused-output | ${lib.getExe pkgs.jq} -r .name)";
        })

        (mkWorkspace "1" 1)
        (mkWorkspace "2" 2)
        (mkWorkspace "3" 3)
        (mkWorkspace "4" 4)
        (mkWorkspace "5" 5)
        (mkWorkspace "6" 6)
        (mkWorkspace "7" 7)
        (mkWorkspace "8" 8)
        (mkWorkspace "9" 9)
        (mkWorkspace "0" 10)
      ];

      spawn-at-startup = [
        {
          argv = (mkList "${lib.getExe' pkgs.networkmanagerapplet "nm-applet"} --indicator");
        }
      ]
      ++ (lib.optionals (lib.custom.isMain osConfig) [
        {
          argv = (mkList "${lib.getExe pkgs.vesktop}");
        }
        {
          argv = (mkList "${lib.getExe pkgs.noisetorch} -i");
        }
      ]);

      window-rules = [
        {
          matches = map (id: { app-id = id; }) [
            "tidal-hifi"
            "org.wezfurlong.wezterm"
            "signal"
            "Element"
            "org.keepassxc.KeePassXC"
            "firefox"
            "fladder"
            "chromium-browser"
          ];

          open-maximized = true;
          open-focused = true;
        }
        {
          matches = [
            {
              app-id = "org.keepassxc.KeePassXC";
              title = "Unlock Database - KeePassXC";
            }
          ];

          open-focused = true;
        }
        {
          matches = [
            {
              app-id = "steam";
              title = ''^notificationtoasts_\d+_desktop$'';
            }
          ];

          default-floating-position = {
            relative-to = "bottom-right";
            x = 10;
            y = 10;
          };

          open-focused = false;
        }
      ];

      outputs =
        let
          fsim_common = {

            position = {
              y = 0;
              x = 0;
            };
            scale = 1;
          };
        in
        {
          "Philips Consumer Electronics Company PHL 240B9 AU12220000850" = fsim_common;

          "Philips Consumer Electronics Company PHL 240B9 AU12220000844" = fsim_common;

          "Philips Consumer Electronics Company PHL 240B9 AU12220000842" = fsim_common;

          "eDP-1" = {
            position = {
              y = 1200;
              x = 0;
            };

            scale = 1;
          };

          "Ancor Communications Inc VG248 J5LMQS185620" = {
            focus-at-startup = true;
            mode = {
              height = 1080;
              width = 1920;
              refresh = 144.001;
            };
          };

          "Samsung Electric Company C27R50x H1AK500000" = {
            mode = {
              height = 1080;
              width = 1920;
              refresh = 71.910;
            };
          };
        };

      switch-events = {
        lid-close.action.spawn = mkList "${lib.getExe' pkgs.systemd "loginctl"} lock-session";
      };
    };
  };
}
