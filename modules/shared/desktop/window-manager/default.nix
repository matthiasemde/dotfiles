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
      desktop = config.dotfiles.desktop;
    in
    {
      config = lib.mkIf desktop.enable {

        home.packages = with pkgs; [
          swaybg
          libsecret
          xwayland-satellite # xwayland support
          playerctl
          wireplumber # provides wpctl
          grim # screenshot utility
          slurp # region selector
          satty # annotation tool
        ];

        xdg.portal = {
          enable = true;
          extraPortals = with pkgs; [
            xdg-desktop-portal-gnome
            xdg-desktop-portal-gtk
            xdg-desktop-portal-wlr
          ];
          config.common = {
            default = [
              "gtk"
              "wlr"
            ];

            "org.freedesktop.impl.portal.FileChooser" = [
              "gtk"
            ];

            "org.freedesktop.impl.portal.OpenURI" = [
              "gtk"
            ];

            "org.freedesktop.impl.portal.ScreenCast" = [
              "wlr"
            ];

            "org.freedesktop.impl.portal.Screenshot" = [
              "wlr"
            ];
          };
        };

        xdg.configFile."autostart/swaybg.desktop".text = lib.mkIf (desktop.wallpaper != null) ''
          [Desktop Entry]
          Type=Application
          Name=Wallpaper
          Exec=${pkgs.swaybg}/bin/swaybg -m fill -i ${desktop.wallpaper}
          X-GNOME-Autostart-enabled=true
        '';

        xdg.mimeApps = {
          enable = true;

          defaultApplications = {
            "x-scheme-handler/http" = "firefox.desktop";
            "x-scheme-handler/https" = "firefox.desktop";
            "text/html" = "firefox.desktop";
            "application/pdf" = "firefox.desktop";
            "video/mp4" = "vlc.desktop";
            "video/x-matroska" = "vlc.desktop";
          };
          associations.added = {
            "video/mp4" = "vlc.desktop";
            "video/x-matroska" = "vlc.desktop";
          };
        };

        services.swayidle =
          let
            # lockCmd = "configure this once quickshell is running";
            display = status: "${pkgs.niri}/bin/niri msg action power-${status}-monitors";
          in
          {
            enable = true;

            timeouts = [
              # {
              #   timeout = 300;
              #   command = lockCmd;
              # }
              {
                timeout = 600;
                command = display "off";
                resumeCommand = display "on";
              }
              # {
              #   timeout = 1800;
              #   command = "${pkgs.systemd}/bin/systemctl suspend";
              # }
            ];

            events = {
              # "before-sleep" = lockCmd;
              # "lock" = lockCmd;
              "after-resume" = display "on";
            };

            # Pass -w so swayidle waits for command to finish
            extraArgs = [ "-w" ];
          };
      };
    };
}
