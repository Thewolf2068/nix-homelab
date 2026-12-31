{ config, inputs, ... }:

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

  # Source is pinned in flake.nix / flake.lock, so Renovate can bump it.
  src = inputs.compressatorium;
  image = "localhost/compressatorium:${src.shortRev}";
in
{

  age.secrets."compressatorium.env".file = ../../secrets/compressatorium.env.age;
  systemd.tmpfiles.rules = [
    "d ${configDir}   0750 ${toString uid} ${toString gid} -"
    "d ${inboxDir}    0775 ${toString uid} ${toString gid} -"
  ];

  # Builds the image once per pinned revision.
  systemd.services.build-compressatorium-image = {
    description = "Build Compressatorium image from pinned source";
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = [ config.virtualisation.podman.package ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = "1h";
    };
    script = ''
      podman image exists ${image} || podman build -t ${image} ${src}
    '';
  };

  virtualisation.oci-containers.containers.compressatorium = {
    inherit image;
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
    requires = [ "podman-network-romm.service" "build-compressatorium-image.service" ];
    after = [ "podman-network-romm.service" "build-compressatorium-image.service" ];
  };
}
