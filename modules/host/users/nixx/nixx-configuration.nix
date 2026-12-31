{ self, inputs, ... }:
let
  userName = baseNameOf ./.;
in
{
  flake.homeModules.${userName} =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [
        self.homeModules.git
        self.homeModules.neovim
        self.homeModules.zsh
        self.homeModules.tmux
        self.homeModules.yazi
        self.homeModules.alacritty
        self.homeModules.direnv
        self.homeModules.packages
        self.homeModules.hypridle
        self.homeModules.hyprlock
        self.homeModules.wlsunset
        self.homeModules.fuzzel
        self.homeModules.nmApplet
        self.homeModules.whisper
        self.homeModules.mako
        self.homeModules.hyprland
      ];

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "text/html" = "firefox.desktop";
          "x-scheme-handler/http" = "firefox.desktop";
          "x-scheme-handler/https" = "firefox.desktop";
          "x-scheme-handler/about" = "firefox.desktop";
          "x-scheme-handler/unknown" = "firefox.desktop";
          "text/plain" = lib.mkForce "nvim.desktop";
        };
      };

      dconf.settings = {
        "org/gtk/settings/file-chooser" = {
          sort-column = "modified";
          sort-order = "descending";
        };
        "org/gtk/gtk4/settings/file-chooser" = {
          sort-column = "modified";
          sort-order = "descending";
        };
        "org/gnome/nautilus/preferences" = {
          default-sort-order = "mtime";
          default-sort-in-reverse-order = true;
        };
      };

      home.sessionVariables = {
        BROWSER = "firefox";
      };

      home.username = userName;
      home.homeDirectory = "/home/${userName}";
      home.stateVersion = "24.11";

      # Let Home Manager manage itself
      programs.home-manager.enable = true;
      news.display = "silent";

      # User-space rebuild & update workflow (zero sudo / root permissions required)
      home.shellAliases = {
        rebuildhome = "(cd ~/myNixOS && git add . && (git diff --cached --quiet || git commit -m 'no comment by user') && (git pull --rebase || echo '⚠️ git pull failed/offline, continuing locally...') && (git push || echo '⚠️ git push failed, continuing locally...')) && home-manager switch --flake ~/myNixOS#${userName}";
        updatehome = "(cd ~/myNixOS && (git pull --rebase || echo '⚠️ git pull failed/offline, continuing locally...') && nix flake update && git add flake.lock && (git diff --cached --quiet || (git commit -m 'Update flake.lock' && (git push || echo '⚠️ git push failed, continuing locally...')))) && rebuildhome";
        cleanhome = "(nix-env --delete-generations old -p ~/.local/state/nix/profiles/home-manager 2>/dev/null || true) && nix-collect-garbage -d";
      };
    };

  # Standalone Home Manager configuration: enables running `home-manager switch --flake .#<user>` without root/sudo
  flake.homeConfigurations.${userName} = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
      overlays = [
        self.overlays.hyprlock
      ];
    };
    extraSpecialArgs = { inherit inputs self; };
    modules = [
      { nixpkgs.config.allowUnfree = true; }
      self.homeModules.stylix
      self.homeModules.${userName}
    ];
  };
}
