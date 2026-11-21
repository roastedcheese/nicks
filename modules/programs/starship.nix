{
  lib,
  config,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.opt.programs.starship;
in {
  options.opt.programs.starship.enable = mkEnableOption "starship prompt";

  config.home-manager.users.${config.opt.system.username}.programs.starship = mkIf cfg.enable {
    enable = true;
    enableFishIntegration = mkIf config.opt.programs.fish.enable true;
    settings = {
      add_newline = false;
      line_break.disabled = true;
      cmd_duration.format = "[$duration]($style) ";
      git_branch.format = "[$symbol$branch(:$remote_branch)]($style) ";

      format = "$username$hostname$localip$shlvl$nats$directory$vcsh$fossil_branch$fossil_metrics$git_branch$git_commit$git_state$git_metrics$git_status$hg_branch$hg_state$pijul_channel$docker_context$nix_shell$conda$pixi$meson$spack$memory_usage$gcloud$direnv$env_var$mise$crystal$custom$sudo$cmd_duration$line_break$jobs$battery$time$status$container$netns$os$shell$character";
    };
  };
}
