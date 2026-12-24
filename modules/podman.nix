{ config, lib, ... }:

{
  imports = [
    ./containers/romm.nix
    ./containers/jdownloader.nix
    ./containers/switch-library-manager.nix
    ./containers/sabnzbd.nix
    ./containers/compressatorium.nix
    ./containers/firefox.nix
  ];

  virtualisation = {
    oci-containers.backend = "podman";

    podman = {
      autoPrune = {
        enable = true;
        dates = "weekly";
        flags = [ "--all" ];
      };
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  # Only start containers that bind-mount something under /mnt once the mount is up
  systemd.services = lib.mapAttrs' (name: _:
    lib.nameValuePair "podman-${name}" {
      unitConfig.RequiresMountsFor = [ "/mnt" ];
    }
  ) (lib.filterAttrs
      (_: c: lib.any (v: lib.hasPrefix "/mnt" v) c.volumes)
      config.virtualisation.oci-containers.containers);
}
