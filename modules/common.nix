{ self, inputs, ... }:
{
  # flake-parts perSystem provides its own pkgs (bare legacyPackages) which
  # does not inherit the NixOS nixpkgs.config.allowUnfree setting. Without
  # this override, packages built through perSystem (e.g. the neovim wrapper)
  # will fail to evaluate unfree dependencies like copilot-language-server.
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    };

  flake.nixosModules.common =
    { pkgs, ... }:
    {
      imports = [ inputs.nix-index-database.nixosModules.default ];
      programs.nix-index-database.comma.enable = true;

      # Misc options
      time.timeZone = "Europe/Berlin";

      # Select internationalisation properties.
      i18n.defaultLocale = "en_US.UTF-8";

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "de_DE.UTF-8";
        LC_IDENTIFICATION = "de_DE.UTF-8";
        LC_MEASUREMENT = "de_DE.UTF-8";
        LC_MONETARY = "de_DE.UTF-8";
        LC_NAME = "de_DE.UTF-8";
        LC_NUMERIC = "de_DE.UTF-8";
        LC_PAPER = "de_DE.UTF-8";
        LC_TELEPHONE = "de_DE.UTF-8";
        LC_TIME = "de_DE.UTF-8";
      };

      # Allow running non-nix binaries
      programs.nix-ld.enable = true;

      # Use latest kernel.
      boot.kernelPackages = pkgs.linuxPackages_latest;
      boot.loader.systemd-boot.configurationLimit = 5;

      environment.variables.EDITOR = "nvim";

      # Applies to bash and fish. Overrides the NixOS mkDefault ls/ll/l aliases.
      environment.shellAliases = {
        ls = "eza";
        l = "eza -la --git";
        ll = "eza -l --git";
        la = "eza -la";
        lt = "eza --tree";
      };

      # doc/info outputs and the NixOS manual: ~900 MiB nobody reads locally.
      documentation.doc.enable = false;
      documentation.info.enable = false;
      documentation.nixos.enable = false;

      # Allow unfree packages
      nixpkgs.config.allowUnfree = true;

      # Global nix settings
      nix = {
        registry.nixpkgs.flake = inputs.nixpkgs;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          trusted-users = [ "jan" ];
        };
        optimise = {
          automatic = true;
          dates = "weekly";
        };
        # GC handled by programs.nh.clean: nix.gc only walks /nix/var/nix/profiles
        # and root's own profiles, so user and home-manager generations plus
        # direnv gcroots are never collected.
        gc.automatic = false;
      };

      programs.nh = {
        enable = true;
        clean = {
          enable = true;
          dates = "weekly";
          extraArgs = "--keep 3 --keep-since 7d";
        };
      };

      programs.starship.enable = true;

      programs.zoxide = {
        enable = true;
        enableFishIntegration = true;
      };

      programs.bash = {
        enable = true;
        completion.enable = true;
        interactiveShellInit = /* bash */ ''
          set -o vi
          export PATH="$HOME/.local/bin:$PATH"
        '';
      };

      programs.fish = {
        enable = true;
        interactiveShellInit = /* fish */ ''
          fish_hybrid_key_bindings
          set fish_greeting
        '';
      };

      environment.systemPackages = with pkgs; [
        kmod
        pciutils
        uutils-coreutils-noprefix
        eza
        htop-vim
        fzf
        tack
        file
        killall
        ripgrep
        duf
        man-pages
        man-pages-posix
        python3
        fishPlugins.bass
        fishPlugins.autopair
        fishPlugins.fzf
      ];

      security.sudo-rs.enable = true;

      users.defaultUserShell = pkgs.fish;
    };
}
