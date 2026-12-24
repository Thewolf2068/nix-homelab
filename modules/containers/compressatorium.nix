{ config, pkgs, lib, ... }:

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

  # Pinned upstream source for the build-from-source image.
  rev = "098e2c357fed53c5827986fb607cd42ba2cdf237";
  src = pkgs.fetchFromGitHub {
    owner = "pacnpal";
    repo = "compressatorium";
    inherit rev;
    hash = "sha256-ozHd4mtp4wP5YXJWexqIsBGVioEJb4bk3NYniHgcMBU="; # replace after the first attempt, see below
  };
  image = "localhost/compressatorium:${builtins.substring 0 7 rev}";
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
