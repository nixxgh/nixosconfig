{ ... }: {
  perSystem = { pkgs, ... }: {
    packages.opensky =
      let
        pname = "opensky";
        version = "0.9.22";

        src = pkgs.fetchurl {
          url = "https://github.com/saadkamal/opensky/releases/download/v${version}/Opensky-${version}-linux-x64.AppImage";
          sha256 = "b5bb9b247061cd60478d55b90d4cfd624558ccaa5d7f65f4e3441a449fe061a1";
        };

        appimageContents = pkgs.appimageTools.extract {
          inherit pname version src;
        };
      in
      pkgs.appimageTools.wrapType2 {
        inherit pname version src;

        extraPkgs =
          pkgs: with pkgs; [
            grim
            wtype
            wlrctl
            libsecret
            libnotify
            pipewire
            libpulseaudio
            alsa-lib
            at-spi2-core
            xdg-utils
            python3
          ];

        extraInstallCommands = ''
          if [ -f "${appimageContents}/opensky.desktop" ]; then
            install -Dm644 "${appimageContents}/opensky.desktop" \
              "$out/share/applications/${pname}.desktop"
            substituteInPlace "$out/share/applications/${pname}.desktop" \
              --replace-fail 'Exec=AppRun --no-sandbox' "Exec=${pname} --no-sandbox --password-store=gnome-libsecret" || true
          fi
          if [ -d "${appimageContents}/usr/share/icons" ]; then
            cp -r "${appimageContents}/usr/share/icons" "$out/share/"
          fi
        '';

        meta = {
          description = "Open-source voice & screen-aware desktop AI agent (Skydive alternative)";
          homepage = "https://github.com/saadkamal/opensky";
          license = pkgs.lib.licenses.mit;
          platforms = [ "x86_64-linux" ];
          mainProgram = pname;
        };
      };
  };
}
