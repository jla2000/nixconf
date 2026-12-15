{ self, inputs, ... }:
{
  flake.nixosConfigurations.heatwave-pro = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.heatwave-pro
    ];
  };

  flake.nixosModules.heatwave-pro =
    { pkgs, ... }:
    {
      imports = [
        "${inputs.nixpkgs-vector}/modules/vector/default.nix"
        self.nixosModules.base
        self.nixosModules.ghostty
        self.nixosModules.wsl
      ];

      profile.identity = {
        name = "Lafferton, Jan";
        email = "jan.lafferton@vector.com";
      };
      profile.neovim.configDirectory = "/home/jan/.config/nvim";

      networking.hostName = "heatwave-pro";
      vector.proxy-settings.enable = true;

      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };
      programs.ssh.startAgent = true;

      environment.systemPackages =
        (with pkgs; [
          qemu_kvm
          bridge-utils
          unixtools.ifconfig
          dnsmasq
          glab
          hunk
        ])
        ++ (with self.packages.${pkgs.stdenv.hostPlatform.system}; [
          grimoire
          dev-ai
        ]);

      # Set the suid bit for the qemu-bridge-helper
      security.wrappers.qemu-bridge-helper = {
        owner = "root";
        group = "root";
        setuid = true;
        source = "${pkgs.qemu_kvm}/libexec/qemu-bridge-helper";
      };

      environment.sessionVariables = {
        # GPU access comes from wsl.useWindowsDriver (wsl-lib), not the nvidia
        # driver: there is no /dev/nvidia*, only /dev/dxg.
        # There is no /dev/dri, so mesa's loader picks swrast on its own.
        # GALLIUM_DRIVER selects the backend (mesa 26 ignores
        # MESA_LOADER_DRIVER_OVERRIDE now that DRI is libdril-based);
        # the adapter name then picks the dGPU over the Intel iGPU.
        GALLIUM_DRIVER = "d3d12";
        MESA_D3D12_DEFAULT_ADAPTER_NAME = "Nvidia";
      };

      programs.nh.flake = "/home/jan/dev/dotfiles";

      boot.tmp.cleanOnBoot = true;

      # podman leaks multi-GB scratch files here on interrupted pulls, and the
      # tmpfiles default of 30d lets them pile up.
      systemd.tmpfiles.rules = [ "d /var/tmp 1777 root root 7d" ];

      systemd.services.nix-daemon.serviceConfig = {
        Environment = [
          "NIX_SSL_CERT_FILE=\"/etc/ssl/certs/ca-certificates.crt\""
          "SSL_CERT_FILE=\"/etc/ssl/certs/ca-certificates.crt\""
        ];
      };

      nixpkgs.hostPlatform = "x86_64-linux";
      nix.settings.sandbox-dev-shm-size = "1G";

      system.stateVersion = "24.05";
    };
}
