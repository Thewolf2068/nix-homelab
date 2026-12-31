{ config, ... }:

let
  # Shared container uid/gid (same as romm).
  uid = 2001;
  gid = 2001;

  configDir = "/var/lib/compressatorium";
  inboxDir = "/var/lib/compressatorium/inbox";
  gamesDir = "/mnt/romm/roms";
  switchKeys = "/mnt/romm/bios/switch";

  # Host port, loopback only. Reach it via ssh -L or Caddy later.
  hostPort = 8582;
in
{

  age.secrets."compressatorium.env".file = ../../secrets/compressatorium.env.age;
  systemd.tmpfiles.rules = [
    "d ${configDir}   0750 ${toString uid} ${toString gid} -"
    "d ${inboxDir}    0775 ${toString uid} ${toString gid} -"
  ];

  virtualisation.oci-containers.containers.compressatorium = {
    image = "ghcr.io/pacnpal/compressatorium:4.6.3@sha256:7734716f253900c5a38a52c4ec373ccd4b95654c030f7a32ba59520fecb88c7c";
    environment = {
      PUID = toString uid;
      PGID = toString gid;
      COMPRESSATORIUM_MOUNT_ROOT = "/data";
      COMPRESSATORIUM_ENABLE_AUTH = "true";
      COMPRESSATORIUM_CHECKED_RENAME_FALLBACK = "true";
    };
    environmentFiles = [ config.age.secrets."compressatorium.env".path ];
    ports = [ "127.0.0.1:${toString hostPort}:8080" ];
    volumes = [
      "${configDir}:/config:rw"
      "${gamesDir}:/data/games:rw"
      "${inboxDir}:/data/inbox:rw"
      "${switchKeys}:/keys:ro"
    ];
    extraOptions = [ "--network=romm" ];
  };

  systemd.services.podman-compressatorium = {
    requires = [ "podman-network-romm.service" ];
    after = [ "podman-network-romm.service" ];
  };
}
