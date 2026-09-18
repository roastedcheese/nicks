{
  lib,
  config,
  pkgs,
  ...
}: let
  inherit
    (lib)
    mkIf
    mkEnableOption
    mkDefault
    attrsets
    strings
    ;
  cfg = config.opt.system.roles;
  mkTrue = l:
    lib.mkMerge (
      builtins.map (x: (attrsets.setAttrByPath (strings.splitString "." x) (mkDefault true))) l
    );
  g = s: "opt.programs.${s}.enable";
in {
  options.opt.system.roles = {
    headless = mkEnableOption "basic terminal-based software, ssh";
    workstation = mkEnableOption "bloated software for day-to-day desktop use";
    gaming = mkEnableOption "gameing";
    laptop = mkEnableOption "laptop options";
  };

  config = lib.mkMerge [
    (mkIf cfg.headless (mkTrue [
      "opt.services.ssh.enable"
      (g "nh")
      (g "fish")
      (g "git")
      (g "neovim")
      (g "eza")
      (g "starship")
      (g "ssh")
    ]))
    (mkIf cfg.workstation (mkTrue [
      "opt.services.pipewire.enable"
      "opt.services.pipewire.noiseTorch"
      "opt.services.xdg.enable"
      "opt.services.gtk.enable"
      "opt.hardware.opengl.enable"
      (g "nh")
      (g "fish")
      (g "beets")
      (g "ssh")
      (g "starship")
      (g "git")
      (g "neovim")
      (g "eza")
      (g "firefox")
      (g "gpg")
      (g "mpv")
      (g "foot")
      (g "qbittorrent")
      (g "nicotinePlus")
      (g "hyprland")
      (g "thunderbird")
      (g "zathura")
      (g "obs")
    ]))
    (mkIf cfg.workstation {
      opt.system.fonts.packages = with pkgs.nerd-fonts; [
        hack
        fira-code
      ];
      opt.home.packages = builtins.attrValues {
        inherit
          (pkgs)
          feishin
          gimp
          calibre
          ffmpeg
          weechat
          rnnoise-plugin
          imv
          libnotify
          vorta
          borgbackup
          tor-browser
          libreoffice
          ;
      };
    })

    (mkIf cfg.gaming (mkTrue [
      "opt.programs.gaming.steam"
      "opt.programs.gaming.prism"
      "opt.programs.gaming.heroic"
    ]))

    (mkIf cfg.laptop {
      powerManagement.enable = true;
      opt.hardware.bluetooth.enable = true;
      services.logind.settings.Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchExternalPower = "suspend";
        HandleLidSwitchDocked = "ignore";
      };
    })
  ];
}
