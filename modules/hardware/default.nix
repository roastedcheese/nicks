{
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkOption mkEnableOption types;
  cfg = config.opt.hardware;
in {
  imports = [./nvidia.nix];
  options.opt.hardware = {
    displays = mkOption {
      type = types.attrsOf (
        types.submodule (_: {
          options = {
            width = mkOption {
              type = types.ints.u16;
            };
            height = mkOption {
              type = types.ints.u16;
            };
            refreshRate = mkOption {
              type = types.ints.u16;
            };
            scale = mkOption {
              type = types.oneOf [
                types.float
                (types.strMatching "^auto$")
              ];
              default = "auto";
            };
          };
        })
      );
      description = "Display information fed to the compositor";
      example = {
        "" = "1920x1080@60";
      };
    };
    bluetooth.enable = mkEnableOption "bluetooth support";
    opengl.enable = mkEnableOption "OpenGL";
  };
  config = {
    services.blueman.enable = cfg.bluetooth.enable;
    hardware.bluetooth.enable = cfg.bluetooth.enable;

    hardware.graphics = mkIf cfg.opengl.enable {
      enable = true;
      enable32Bit = true;
    };
  };
}
