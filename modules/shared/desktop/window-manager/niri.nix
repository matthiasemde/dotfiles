{ inputs, ... }:
{
  flake.modules.homeManager.base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [ inputs.niri.homeModules.stylix ];

      config = lib.mkIf config.dotfiles.desktop.enable {
        # use niri packages provided by the niri flake
        nixpkgs.overlays = [ inputs.niri.overlays.niri ];

        programs.niri.enable = true;
        programs.niri.package = pkgs.callPackage ../../../../packages/niri-wrapped.nix { };
        home.sessionVariables.NIXOS_OZONE_WL = "1";

        programs.niri.settings = {
          xwayland-satellite.path = "${lib.getExe pkgs.xwayland-satellite}";
          hotkey-overlay.skip-at-startup = true;
          # ask windows to omit client-side-decorations
          prefer-no-csd = true;
          layout = {
            gaps = 12;
            center-focused-column = "never";
            always-center-single-column = true;

            default-column-width = {
              proportion = 0.5;
            };
          };

          window-rules = [
            # general options
            {
              # make sure the border and focus ring do not draw behind the window
              draw-border-with-background = false;
              geometry-corner-radius = {
                top-left = 8.0;
                top-right = 8.0;
                bottom-left = 8.0;
                bottom-right = 8.0;
              };
              clip-to-geometry = true;
              opacity = 0.8;
              background-effect = {
                blur = true;
              };
            }
            {
              matches = [ { is-active = true; } ];
              opacity = 0.9;
            }
            {
              matches = [ { app-id = "^code$"; } ];
              default-column-width.proportion = 1.0;
            }
            {
              matches = [
                {
                  app-id = "^(element|signal|thunderbird)$";
                }
              ];
              block-out-from = "screencast";
            }
          ];

          binds = {
            # Memo:
            # Prior = PgDown,
            # Next = PgUp
            "Mod+T".action.spawn = "alacritty";
            "Mod+Space".action.spawn = [
              "vicinae"
              "open"
            ];
            "Mod+Period".action.spawn = [
              "vicinae"
              "deeplink"
              "vicinae://launch/core/search-emojis"
            ];
            "Mod+V".action.spawn = [
              "vicinae"
              "deeplink"
              "vicinae://launch/clipboard/history"
            ];
            "Mod+O".action.toggle-overview = [ ];
            "Mod+L".action.power-off-monitors = [ ];
            "Mod+S".action.spawn = [
              "sh"
              "-c"
              "grim -g \"$(slurp)\" - | satty -f -"
            ];
            "Mod+Shift+S".action.spawn = [
              "sh"
              "-c"
              "grim -g \"$(slurp)\" - | wl-copy"
            ];

            "Mod+Left".action.focus-column-left = [ ];
            "Mod+Down".action.focus-window-down = [ ];
            "Mod+Up".action.focus-window-up = [ ];
            "Mod+Right".action.focus-column-right = [ ];

            "Mod+Next".action.move-column-left = [ ];
            "Mod+Prior".action.move-column-right = [ ];

            "Mod+Ctrl+Left".action.focus-monitor-left = [ ];
            "Mod+Ctrl+Right".action.focus-monitor-right = [ ];

            "Mod+Ctrl+Next".action.move-window-to-monitor-left = [ ];
            "Mod+Ctrl+Prior".action.move-window-to-monitor-right = [ ];

            "Mod+R".action.switch-preset-column-width = [ ];
            "Mod+Shift+R".action.switch-preset-column-width-back = [ ];
            "Mod+F".action.maximize-column = [ ];
            "Mod+F11".action.toggle-window-rule-opacity = [ ];
            "Mod+F12".action.fullscreen-window = [ ];

            "Mod+W".action.close-window = [ ];
            "Mod+D".action.quit = [ ];

            # media controls
            "XF86AudioRaiseVolume".allow-when-locked = true;
            "XF86AudioRaiseVolume".action.spawn = [
              "wpctl"
              "set-volume"
              "@DEFAULT_AUDIO_SINK@"
              "5%+"
            ];
            "XF86AudioLowerVolume".allow-when-locked = true;
            "XF86AudioLowerVolume".action.spawn = [
              "wpctl"
              "set-volume"
              "@DEFAULT_AUDIO_SINK@"
              "5%-"
            ];
            "XF86AudioMute".allow-when-locked = true;
            "XF86AudioMute".action.spawn = [
              "wpctl"
              "set-mute"
              "@DEFAULT_AUDIO_SINK@"
              "toggle"
            ];
            "XF86AudioPlay".allow-when-locked = true;
            "XF86AudioPlay".action.spawn = [
              "playerctl"
              "play-pause"
            ];
            "XF86AudioNext".allow-when-locked = true;
            "XF86AudioNext".action.spawn = [
              "playerctl"
              "next"
            ];
            "XF86AudioPrev".allow-when-locked = true;
            "XF86AudioPrev".action.spawn = [
              "playerctl"
              "previous"
            ];

            # Cycle the default audio sink (the quickshell island shows the
            # active sink when hovered; pick a specific one via Ctrl+T Ctrl+A
            # in the terminal or the volume layer in quickshell)
            "Mod+A".action.spawn = [ "cycle-audio-sink" ];
          };
        };
      };
    };
}
