{
  lib,
  config,
  pkgs,
  inputs,
  ...
}: let
  inherit
    (lib)
    mkEnableOption
    mkOption
    types
    mkIf
    getExe
    ;
  cfg = config.opt.programs.hyprland;
  inherit (config.home-manager.users.${config.opt.system.username}.xdg) configHome;
  scriptsDir = "${configHome}/hypr/scripts";
  portalPackage = pkgs.xdg-desktop-portal-hyprland;
  package = pkgs.hyprland;
  monitors = builtins.attrValues (
    builtins.mapAttrs (
      _: v: {
        mode = "${builtins.toString v.width}x${builtins.toString v.height}@${builtins.toString v.refreshRate}";
        inherit (v) scale;
      }
    )
    config.opt.hardware.displays
  );
in {
  options.opt.programs.hyprland = {
    enable = mkEnableOption "hyprland with greetd";
    lockCmd = mkOption {
      type = types.str;
      default = "${getExe pkgs.swaylock} -fi ${./lock.png}";
    };
    barCmd = mkOption {
      type = types.str;
      default = getExe pkgs.waybar;
    };
    settings = {
      gapsIn = mkOption {
        type = types.int;
        default = 5;
      };
      gapsOut = mkOption {
        type = types.int;
        default = 12;
      };
    };
  };

  config = mkIf cfg.enable {
    services.greetd = {
      enable = true;
      settings.default_session.command = "${pkgs.greetd}/bin/agreety --cmd start-hyprland";
    };

    programs.hyprland = {
      inherit package portalPackage;
      enable = true;
    };

    home-manager.users.${config.opt.system.username} = {
      home.file.hyprScripts = {
        executable = true;
        recursive = true;
        source = ./scripts;
        target = scriptsDir;
      };

      home.packages = builtins.attrValues {
        inherit
          (pkgs)
          glib
          wl-clipboard
          jq
          pulsemixer
          ;
        inherit (inputs.hyprcontrib.packages.${pkgs.stdenv.hostPlatform.system}) grimblast;
      };

      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        inherit package;
        extraConfig = ''
          idleCmd = "${getExe pkgs.swayidle} -w timeout 300 '${cfg.lockCmd}' timeout 360 'hyprctl dispatch dpms off' resume 'hyprctl dispatch dpms on' before-sleep '${cfg.lockCmd}'"
          barCmd = "${getExe pkgs.waybar}"
          lockCmd = "${cfg.lockCmd}"
          local term = "${getExe pkgs.foot}"
          local wofi = "${getExe pkgs.wofi}"
          local playerctl = "${getExe pkgs.playerctl}"
          local brightnessctl = "${getExe pkgs.brightnessctl}"
          local scriptsDir = "${scriptsDir}"
          local bash = "${getExe pkgs.bash}"
          local gapsIn = ${builtins.toString cfg.settings.gapsIn}
          local gapsOut = ${builtins.toString cfg.settings.gapsOut}

          ${builtins.toString (builtins.map (m: ''
              hl.monitor({
                output = "",
                mode = "${m.mode}",
                position = "auto",
                scale = "${builtins.toString m.scale}",
              })
            '')
            monitors)}

          -- Autostart
          hl.on("hyprland.start", function()
            hl.exec_cmd(idleCmd)
            hl.exec_cmd(barCmd)
          end)

          hl.env("XCURSOR_SIZE", "24")
          hl.env("XDG_SESSION_TYPE", "wayland")
          ${lib.optionalString
            config.opt.hardware.nvidia.enable
            ''hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")''}

          hl.config({
            general = {
              gaps_in = gapsIn,
              gaps_out = gapsOut,
              border_size = false,
            },

            ecosystem = {
              no_update_news = true,
              no_donation_nag = true,
            },
            misc = {
              disable_splash_rendering = true,
              force_default_wallpaper = 0,
            },

            xwayland = {
              force_zero_scaling = true,
            },

            input = {
              kb_layout = "graphite, us, it",
              follow_mouse = 1,
              touchpad = {
                natural_scroll = false,
              },
              accel_profile = "flat",
              sensitivity = 0.4,
            },

            dwindle = {
              preserve_split = true,
            },

            binds = {
              movefocus_cycles_fullscreen = true,
            },
          })

          local mainMod = "SUPER"

          hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(term))
          hl.bind(mainMod .. " + C", hl.dsp.window.kill())
          hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exit())
          hl.bind(mainMod .. " + V", hl.dsp.window.float())
          hl.bind(
            mainMod .. " + R",
            hl.dsp.exec_cmd("killall wofi || " .. wofi .. " --show drun")
          )
          hl.bind(mainMod .. " + Space", hl.dsp.layout("togglesplit"))
          hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
          hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))

          hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
          hl.bind(mainMod .. " + I", hl.dsp.focus({ direction = "right" }))
          hl.bind(mainMod .. " + E", hl.dsp.focus({ direction = "up" }))
          hl.bind(mainMod .. " + A", hl.dsp.focus({ direction = "down" }))
          hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
          hl.bind(mainMod .. " + SHIFT + I", hl.dsp.window.move({ direction = "right" }))
          hl.bind(mainMod .. " + SHIFT + E", hl.dsp.window.move({ direction = "up" }))
          hl.bind(mainMod .. " + SHIFT + A", hl.dsp.window.move({ direction = "down" }))

          hl.bind(mainMod .. " + 1", hl.dsp.focus({ workspace = 1 }))
          hl.bind(mainMod .. " + 2", hl.dsp.focus({ workspace = 2 }))
          hl.bind(mainMod .. " + 3", hl.dsp.focus({ workspace = 3 }))
          hl.bind(mainMod .. " + 4", hl.dsp.focus({ workspace = 4 }))
          hl.bind(mainMod .. " + 5", hl.dsp.focus({ workspace = 5 }))
          hl.bind(mainMod .. " + 6", hl.dsp.focus({ workspace = 6 }))
          hl.bind(mainMod .. " + 7", hl.dsp.focus({ workspace = 7 }))
          hl.bind(mainMod .. " + 8", hl.dsp.focus({ workspace = 8 }))
          hl.bind(mainMod .. " + 9", hl.dsp.focus({ workspace = 9 }))
          hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))
          hl.bind(mainMod .. " + CTRL + M", hl.dsp.focus({ workspace = "special:min" }))

          hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
          hl.bind(mainMod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
          hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
          hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
          hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))
          hl.bind(mainMod .. " + SHIFT + 6", hl.dsp.window.move({ workspace = 6 }))
          hl.bind(mainMod .. " + SHIFT + 7", hl.dsp.window.move({ workspace = 7 }))
          hl.bind(mainMod .. " + SHIFT + 8", hl.dsp.window.move({ workspace = 8 }))
          hl.bind(mainMod .. " + SHIFT + 9", hl.dsp.window.move({ workspace = 9 }))
          hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))
          hl.bind(mainMod .. " + SHIFT + CTRL + M", hl.dsp.window.move({ workspace = "special:min" }))
          hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(bash .. " " .. scriptsDir .. "/minimize.sh special:min"))

          hl.bind(mainMod .. " + right", hl.dsp.focus({ workspace = "e+1" }))
          hl.bind(mainMod .. " + left", hl.dsp.focus({ workspace = "e-1" }))
          hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
          hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

          -- Move/resize windows with mainMod + LMB/RMB and dragging
          hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
          hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

          hl.bind(
            "Print",
            hl.dsp.exec_cmd(
              "grimblast --notify copysave screen ~/Pictures/Screenshots/$(date '+%d-%m-%y_%H:%M:%S').png"
            )
          )
          hl.bind(
            "CTRL + Print",
            hl.dsp.exec_cmd(
              "grimblast --notify --freeze copysave area ~/Pictures/Screenshots/$(date '+%d-%m-%y_%H:%M:%S').png"
            )
          )
          hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(lockCmd))
          hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(term .. "pulsemixer"))

          -- Switch keyboard layout
          hl.bind(
            mainMod .. " + SHIFT + Space",
            hl.dsp.exec_cmd("hyprctl switchxkblayout all next")
          )

          hl.bind(
            "XF86AudioPlay",
            hl.dsp.exec_cmd( playerctl .. " play-pause")
          )
          hl.bind(
            "XF86AudioPrev",
            hl.dsp.exec_cmd(
              playerctl .. " previous"
            )
          )
          hl.bind(
            "XF86AudioNext",
            hl.dsp.exec_cmd(
              playerctl .. " next"
            )
          )
          hl.bind(
            "XF86AudioRaiseVolume",
            hl.dsp.exec_cmd(
              "pactl set-sink-volume @DEFAULT_SINK@ +2%"
            )
          )
          hl.bind(
            "XF86AudioLowerVolume",
            hl.dsp.exec_cmd(
              "pactl set-sink-volume @DEFAULT_SINK@ -2%"
            )
          )
          hl.bind(
            "CTRL + XF86AudioRaiseVolume",
            hl.dsp.exec_cmd("pactl set-source-volume @DEFAULT_SOURCE@ +2%")
          )
          hl.bind(
            "CTRL + XF86AudioLowerVolume",
            hl.dsp.exec_cmd("pactl set-source-volume @DEFAULT_SOURCE@ -2%")
          )
          hl.bind(
            "XF86AudioMute",
            hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle")
          )
          hl.bind(
            "CTRL + XF86AudioMute",
            hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle")
          )
          hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(brightnessctl .. " set 2%-"))
          hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(brightnessctl .. " set +2%"))

          -- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
          hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
          hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
          hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
          hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
          hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

          -- Default springs
          hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

          hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
          -- hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
          hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
          hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
          hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
          hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
          hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
          hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
          hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
          hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
          hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
          hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
          hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
          hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
          hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
          hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
          hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })
        '';
      };
    };
  };
}
