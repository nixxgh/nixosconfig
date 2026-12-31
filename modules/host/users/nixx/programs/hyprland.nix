{ self, ... }: {
  flake.homeModules.hyprland =
    { pkgs, lib, ... }:
    let
      hex = c: lib.removePrefix "#" c;
      accent = hex self.theme.hex.accent;
      borderInactive = hex self.theme.hex.borderInactive;
      whisperDictate = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.whisper-dictate;
    in
    {
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "hyprlang";
        # Let NixOS module manage the system Hyprland package & portals
        package = null;
        portalPackage = null;

        settings = {
          "$mod" = "SUPER";

          monitor = [
            "HDMI-A-1,preferred,0x0,1"
            "eDP-1,preferred,277x1080,1"
          ];

          input = {
            kb_layout = "us,ua";
            follow_mouse = 1;
            touchpad = {
              tap-to-click = true;
            };
          };

          general = {
            gaps_in = 3;
            gaps_out = 5;
            border_size = 2;
            "col.active_border" = "rgb(${accent})";
            "col.inactive_border" = "rgb(${borderInactive})";
            layout = "dwindle";
          };

          decoration = {
            rounding = 10;
          };

          misc = {
            disable_hyprland_logo = true;
          };

          bind = [
            # Launchers & Session
            "$mod, T, exec, ${lib.getExe pkgs.alacritty}"
            "$mod, D, exec, pkill -x fuzzel || ${lib.getExe pkgs.fuzzel}"
            "$mod ALT, L, exec, ${pkgs.hyprlock}/bin/hyprlock"
            "$mod, Q, killactive"
            "$mod SHIFT, E, exit"

            # Window State
            "$mod, F, fullscreen, 1"
            "$mod SHIFT, F, fullscreen, 0"
            "$mod, V, togglefloating"

            # Focus (Arrows + HJKL)
            "$mod, left, movefocus, l"
            "$mod, down, movefocus, d"
            "$mod, up, movefocus, u"
            "$mod, right, movefocus, r"
            "$mod, H, movefocus, l"
            "$mod, J, movefocus, d"
            "$mod, K, movefocus, u"
            "$mod, L, movefocus, r"

            # Move Windows (Arrows + HJKL)
            "$mod CTRL, left, movewindow, l"
            "$mod CTRL, down, movewindow, d"
            "$mod CTRL, up, movewindow, u"
            "$mod CTRL, right, movewindow, r"
            "$mod CTRL, H, movewindow, l"
            "$mod CTRL, J, movewindow, d"
            "$mod CTRL, K, movewindow, u"
            "$mod CTRL, L, movewindow, r"

            # Monitor Focus (Arrows + HJKL)
            "$mod SHIFT, left, focusmonitor, l"
            "$mod SHIFT, down, focusmonitor, d"
            "$mod SHIFT, up, focusmonitor, u"
            "$mod SHIFT, right, focusmonitor, r"
            "$mod SHIFT, H, focusmonitor, l"
            "$mod SHIFT, J, focusmonitor, d"
            "$mod SHIFT, K, focusmonitor, u"
            "$mod SHIFT, L, focusmonitor, r"

            # Workspaces 1-9
            "$mod, 1, workspace, 1"
            "$mod, 2, workspace, 2"
            "$mod, 3, workspace, 3"
            "$mod, 4, workspace, 4"
            "$mod, 5, workspace, 5"
            "$mod, 6, workspace, 6"
            "$mod, 7, workspace, 7"
            "$mod, 8, workspace, 8"
            "$mod, 9, workspace, 9"

            "$mod CTRL, 1, movetoworkspace, 1"
            "$mod CTRL, 2, movetoworkspace, 2"
            "$mod CTRL, 3, movetoworkspace, 3"
            "$mod CTRL, 4, movetoworkspace, 4"
            "$mod CTRL, 5, movetoworkspace, 5"
            "$mod CTRL, 6, movetoworkspace, 6"
            "$mod CTRL, 7, movetoworkspace, 7"
            "$mod CTRL, 8, movetoworkspace, 8"
            "$mod CTRL, 9, movetoworkspace, 9"

            # Screenshots
            "$mod SHIFT, S, exec, grim -g \"$(slurp)\" ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png"
            "$mod ALT, S, exec, grim -g \"$(slurp)\" - | satty --filename - --output-filename ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png"

            # Voice Dictation (Whisper)
            "$mod SHIFT, D, exec, ${whisperDictate}"
          ];

          bindm = [
            "$mod, mouse:272, movewindow"
            "$mod, mouse:273, resizewindow"
          ];

          bindel = [
            ", XF86AudioRaiseVolume, exec, ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0"
            ", XF86AudioLowerVolume, exec, ${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-"
            ", XF86MonBrightnessUp, exec, ${pkgs.brightnessctl}/bin/brightnessctl --class=backlight set +10%"
            ", XF86MonBrightnessDown, exec, ${pkgs.brightnessctl}/bin/brightnessctl --class=backlight set 10%-"
          ];

          bindl = [
            ", XF86AudioMute, exec, ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
            ", XF86AudioMicMute, exec, ${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
            ", XF86AudioPlay, exec, ${pkgs.playerctl}/bin/playerctl play-pause"
            ", XF86AudioPause, exec, ${pkgs.playerctl}/bin/playerctl play-pause"
            ", XF86AudioStop, exec, ${pkgs.playerctl}/bin/playerctl stop"
            ", XF86AudioPrev, exec, ${pkgs.playerctl}/bin/playerctl previous"
            ", XF86AudioNext, exec, ${pkgs.playerctl}/bin/playerctl next"
          ];
        };
      };
    };
}
