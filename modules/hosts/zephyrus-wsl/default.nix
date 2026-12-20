{
  self,
  inputs,
  ...
}:
{
  flake.nixosConfigurations.zephyrus-wsl = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.zephyrus-wsl
    ];
  };

  flake.nixosModules.zephyrus-wsl =
    { pkgs, ... }:
    {
      imports = [
        self.nixosModules.base
        self.nixosModules.wsl
      ];

      profile.identity = {
        name = "Lafferton, Jan";
        email = "jan@lafferton.de";
      };

      networking.hostName = "zephyrus-wsl";

      environment.systemPackages = [
        pkgs.claude-code
      ];

      programs.nh.flake = "/home/jan/nixconf/";
      boot.tmp.cleanOnBoot = true;

      nixpkgs.hostPlatform = "x86_64-linux";
      system.stateVersion = "26.11";
    };
}
