{ ... }:
{
  flake.modules.homeManager.base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      autoUpdate = config.dotfiles.autoUpdate;
    in
    {
      options.dotfiles = {
        autoUpdate = {
          enable = lib.mkEnableOption "automatic Home Manager updates" // {
            default = true;
          };

          flake = lib.mkOption {
            type = lib.types.str;
            description = "Flake reference used to fetch this Home Manager configuration.";
          };

          dates = lib.mkOption {
            type = lib.types.str;
            default = "04:40";
            description = "Systemd calendar expression for automatic Home Manager updates.";
            example = "daily";
          };
        };

        nixGc.enable = lib.mkEnableOption "periodic Nix garbage collection" // {
          default = true;
        };
      };

      config.systemd.user.services.nix-gc = lib.mkIf config.dotfiles.nixGc.enable {
        Unit.Description = "Nix garbage collection for user ${config.home.username} (Service)";
        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.nix}/bin/nix-collect-garbage --delete-older-than 7d";
        };
      };

      config.systemd.user.timers.nix-gc = lib.mkIf config.dotfiles.nixGc.enable {
        Unit.Description = "Nix garbage collection for user ${config.home.username} (Timer)";
        Timer = {
          OnCalendar = "daily";
          Persistent = true;
        };
        Install.WantedBy = [ "timers.target" ];
      };

      config.systemd.user.services.home-manager-auto-update = lib.mkIf autoUpdate.enable {
        Unit.Description = "Automatically update Home Manager configuration";
        Unit.X-SwitchMethod = "keep-old";
        Service = {
          Type = "oneshot";
          ExecStart = pkgs.writeShellScript "home-manager-auto-update" ''
            export PATH="${pkgs.nix}/bin:$PATH"
            exec ${config.programs.home-manager.package}/bin/home-manager switch \
              --refresh --flake ${lib.escapeShellArg autoUpdate.flake}
          '';
        };
      };

      config.systemd.user.timers.home-manager-auto-update = lib.mkIf autoUpdate.enable {
        Unit.Description = "Automatic Home Manager update timer";
        Timer = {
          OnCalendar = autoUpdate.dates;
          Persistent = true;
        };
        Install.WantedBy = [ "timers.target" ];
      };
    };
}
