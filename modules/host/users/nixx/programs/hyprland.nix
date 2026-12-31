{ self, ... }: {
  flake.homeModules.hyprland =
    { pkgs, lib, ... }:
    let
      hex = c: lib.removePrefix "#" c;
      accent = hex self.theme.hex.accent;
      borderInactive = hex self.theme.hex.borderInactive;
      whisperDictate = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.whisper-dictate;
      luaInline = lib.generators.mkLuaInline;

      mkBind = key: dispatcher: {
        _args = [
          key
          (luaInline dispatcher)
        ];
      };
      mkBindOpts = key: dispatcher: opts: {
        _args = [
          key
          (luaInline dispatcher)
          opts
        ];
      };
      mkExec = cmd: "hl.dsp.exec_cmd(${lib.generators.toLua { } cmd})";

      mod = "SUPER";
    in
    {
      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        # Let NixOS module manage the system Hyprland package & portals
        package = null;
        portalPackage = null;

        settings = {
          config = {
            input = {
              kb_layout = "us,ua";
              follow_mouse = 1;
              touchpad = {
                tap_to_click = true;
              };
            };

            general = {
              gaps_in = 3;
              gaps_out = 5;
              border_size = 2;
              col = {
                active_border = "rgb(${accent})";
                inactive_border = "rgb(${borderInactive})";
              };
              layout = "dwindle";
            };

            decoration = {
              rounding = 10;
            };

            misc = {
              disable_hyprland_logo = true;
            };
          };

          bind = [
            # Launchers & Session
            (mkBind "${mod} + T" (mkExec (lib.getExe pkgs.alacritty)))
            (mkBind "${mod} + D" (mkExec "pkill -x fuzzel || ${lib.getExe pkgs.fuzzel}"))
            (mkBind "${mod} + ALT + L" (mkExec "${pkgs.hyprlock}/bin/hyprlock"))
            (mkBind "${mod} + Q" "hl.dsp.window.close()")
            (mkBind "${mod} + SHIFT + E" "hl.dsp.exit()")

            # Window State
            (mkBind "${mod} + F" ''hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" })'')
            (mkBind "${mod} + SHIFT + F" ''hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" })'')
            (mkBind "${mod} + V" ''hl.dsp.window.float({ action = "toggle" })'')

            # Focus (Arrows + HJKL)
            (mkBind "${mod} + left" ''hl.dsp.focus({ direction = "left" })'')
            (mkBind "${mod} + down" ''hl.dsp.focus({ direction = "down" })'')
            (mkBind "${mod} + up" ''hl.dsp.focus({ direction = "up" })'')
            (mkBind "${mod} + right" ''hl.dsp.focus({ direction = "right" })'')
            (mkBind "${mod} + H" ''hl.dsp.focus({ direction = "left" })'')
            (mkBind "${mod} + J" ''hl.dsp.focus({ direction = "down" })'')
            (mkBind "${mod} + K" ''hl.dsp.focus({ direction = "up" })'')
            (mkBind "${mod} + L" ''hl.dsp.focus({ direction = "right" })'')

            # Move Windows (Arrows + HJKL)
            (mkBind "${mod} + CTRL + left" ''hl.dsp.window.move({ direction = "left" })'')
            (mkBind "${mod} + CTRL + down" ''hl.dsp.window.move({ direction = "down" })'')
            (mkBind "${mod} + CTRL + up" ''hl.dsp.window.move({ direction = "up" })'')
            (mkBind "${mod} + CTRL + right" ''hl.dsp.window.move({ direction = "right" })'')
            (mkBind "${mod} + CTRL + H" ''hl.dsp.window.move({ direction = "left" })'')
            (mkBind "${mod} + CTRL + J" ''hl.dsp.window.move({ direction = "down" })'')
            (mkBind "${mod} + CTRL + K" ''hl.dsp.window.move({ direction = "up" })'')
            (mkBind "${mod} + CTRL + L" ''hl.dsp.window.move({ direction = "right" })'')

            # Monitor Focus (Arrows + HJKL)
            (mkBind "${mod} + SHIFT + left" ''hl.dsp.focus({ monitor = "l" })'')
            (mkBind "${mod} + SHIFT + down" ''hl.dsp.focus({ monitor = "d" })'')
            (mkBind "${mod} + SHIFT + up" ''hl.dsp.focus({ monitor = "u" })'')
            (mkBind "${mod} + SHIFT + right" ''hl.dsp.focus({ monitor = "r" })'')
            (mkBind "${mod} + SHIFT + H" ''hl.dsp.focus({ monitor = "l" })'')
            (mkBind "${mod} + SHIFT + J" ''hl.dsp.focus({ monitor = "d" })'')
            (mkBind "${mod} + SHIFT + K" ''hl.dsp.focus({ monitor = "u" })'')
            (mkBind "${mod} + SHIFT + L" ''hl.dsp.focus({ monitor = "r" })'')

            # Mouse move/resize
            (mkBindOpts "${mod} + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
            (mkBindOpts "${mod} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })

            # Screenshots
            (mkBind "${mod} + SHIFT + S" (mkExec ''grim -g "$(slurp)" ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png''))
            (mkBind "${mod} + ALT + S" (mkExec ''grim -g "$(slurp)" - | satty --filename - --output-filename ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png''))

            # Voice Dictation (Whisper)
            (mkBind "${mod} + SHIFT + D" (mkExec whisperDictate))

            # Volume & Brightness
            (mkBindOpts "XF86AudioRaiseVolume" (mkExec "${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0") { locked = true; repeating = true; })
            (mkBindOpts "XF86AudioLowerVolume" (mkExec "${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-") { locked = true; repeating = true; })
            (mkBindOpts "XF86MonBrightnessUp" (mkExec "${pkgs.brightnessctl}/bin/brightnessctl --class=backlight set +10%") { locked = true; repeating = true; })
            (mkBindOpts "XF86MonBrightnessDown" (mkExec "${pkgs.brightnessctl}/bin/brightnessctl --class=backlight set 10%-") { locked = true; repeating = true; })

            # Mute & Media
            (mkBindOpts "XF86AudioMute" (mkExec "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") { locked = true; })
            (mkBindOpts "XF86AudioMicMute" (mkExec "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") { locked = true; })
            (mkBindOpts "XF86AudioPlay" (mkExec "${pkgs.playerctl}/bin/playerctl play-pause") { locked = true; })
            (mkBindOpts "XF86AudioPause" (mkExec "${pkgs.playerctl}/bin/playerctl play-pause") { locked = true; })
            (mkBindOpts "XF86AudioStop" (mkExec "${pkgs.playerctl}/bin/playerctl stop") { locked = true; })
            (mkBindOpts "XF86AudioPrev" (mkExec "${pkgs.playerctl}/bin/playerctl previous") { locked = true; })
            (mkBindOpts "XF86AudioNext" (mkExec "${pkgs.playerctl}/bin/playerctl next") { locked = true; })
          ]
          ++ lib.concatMap (
            i:
            let
              key = toString i;
            in
            [
              (mkBind "${mod} + ${key}" "hl.dsp.focus({ workspace = ${key} })")
              (mkBind "${mod} + CTRL + ${key}" "hl.dsp.window.move({ workspace = ${key} })")
            ]
          ) (lib.range 1 9);
        };

        extraConfig = ''
          -- Safe static layout (avoids overlap warnings and the monitor.added/removed feedback loop
          -- that crashed hyprpaper/wlsunset/xdg-desktop-portal-hyprland and blacked out both displays).
          hl.monitor({
            output = "HDMI-A-1",
            mode = "preferred",
            position = "0x0",
            scale = 1,
          })
          hl.monitor({
            output = "eDP-1",
            mode = "preferred",
            position = "277x1080",
            scale = 1,
          })
          hl.monitor({
            output = "",
            mode = "preferred",
            position = "auto",
            scale = 1,
          })
        '';
      };
    };
}
