{ inputs, ... }:
{
  flake.nixosModules.wsl =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.nixos-wsl.nixosModules.default ];

      wsl = {
        enable = true;
        startMenuLaunchers = true;
        useWindowsDriver = true;
        interop.register = true;
        defaultUser = "jan";
        wslConf = {
          automount.root = lib.mkDefault "/mnt";
          user.default = lib.mkDefault "jan";
        };
      };

      # WSL 2.7.3-2.7.11 stopped mounting /mnt/shared_memory in the user distro,
      # so weston's rdp_allocate_shared_memory fails with EIO, sets
      # use_gfxredir=0, and every window falls back to RAIL "[WARN: COPY MODE]"
      # instead of VAIL shared memory. https://github.com/microsoft/wslg/issues/1456
      # The condition matters: once WSL mounts virtiofs there again, stacking
      # tmpfs on top would silently re-break VAIL. Drop this block then.
      systemd.mounts = [
        {
          what = "tmpfs";
          where = "/mnt/shared_memory";
          type = "tmpfs";
          wantedBy = [ "multi-user.target" ];
          unitConfig.ConditionPathIsMountPoint = "!/mnt/shared_memory";
        }
      ];

      # WSL never shuts the VM down cleanly, so journald finds the active
      # journal dirty on every boot and renames it to *.journal~ instead of
      # rotating it. Default SystemMaxUse is 10% of the disk, so on a 1T root
      # that debris is allowed to reach 100G before anything reclaims it.
      services.journald.settings.Journal.SystemMaxUse = "500M";

      # The only Windows tools actually used; wrappers keep them on PATH
      # without the slow /mnt/c directories.
      environment.systemPackages = [
        # WSLg has no desktop environment, so nothing else pulls in an icon
        # theme and GTK apps render with blank icons.
        pkgs.adwaita-icon-theme
        (pkgs.writeShellScriptBin "wsl.exe" ''exec /mnt/c/Windows/system32/wsl.exe "$@"'')
        (pkgs.writeShellScriptBin "explorer.exe" ''exec /mnt/c/Windows/explorer.exe "$@"'')
        # xdg-open's WSL branch opens non-file URLs via rundll32.exe.
        (pkgs.writeShellScriptBin "rundll32.exe" ''exec /mnt/c/Windows/system32/rundll32.exe "$@"'')
        # xdg-open's WSL branch converts file paths with wslpath. WSL provides
        # it only as /bin/wslpath, a symlink to /init that dispatches on
        # argv[0], and /bin is not on PATH under NixOS.
        (pkgs.writeShellScriptBin "wslpath" ''exec /bin/wslpath "$@"'')
      ];
    };
}
