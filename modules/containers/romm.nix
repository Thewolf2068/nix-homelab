{ config, ... }:

let
  # Shared uid/gid for the media-ish containers. Swap for whatever your
  # existing config already defines (e.g. config.users.users.<name>.uid).
  uid = 2001;
  gid = 2001;

  dataDir = "/var/lib/romm";
  # ROM library: point this wherever your ROMs live. RomM wants
  # <libraryDir>/roms/<platform>/<game>   (Structure A, recommended)
  libraryDir = "/mnt/romm";

  # Host port, loopback only. Caddy proxies to this later.
  # Pick something not already used (qBittorrent likes 8080).
  hostPort = 8085;
in
{
  # --- host directories (owned by the shared container user) -----------------
  systemd.tmpfiles.rules = [
    "d ${dataDir}               0750 ${toString uid} ${toString gid} -"
    "d ${dataDir}/mysql         0750 ${toString uid} ${toString gid} -"
    "d ${dataDir}/resources     0750 ${toString uid} ${toString gid} -"
    "d ${dataDir}/assets        0750 ${toString uid} ${toString gid} -"
    "d ${dataDir}/config        0750 ${toString uid} ${toString gid} -"
    "d ${dataDir}/redis-data    0750 ${toString uid} ${toString gid} -"
  ];

  # --- secrets (agenix) --------------------------------------------------------
  # romm.env:     DB_PASSWD=...  ROMM_AUTH_SECRET_KEY=...  (+ provider keys)
  # romm-db.env:  MARIADB_ROOT_PASSWORD=...  MARIADB_PASSWORD=..ee.
  # DB_PASSWD and MARIADB_PASSWORD must be the same value.
  age.secrets."romm.env".file = ../../secrets/romm.env.age;       # adjust paths
  age.secrets."romm-db.env".file = ../../secrets/romm-db.env.age;

  # --- user-defined network so the containers resolve each other by name -----
  # (podman's default network has no DNS)
  systemd.services.podman-network-romm = {
    description = "Create podman network for RomM";
    wantedBy = [ "multi-user.target" ];
    path = [ config.virtualisation.podman.package ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      podman network exists romm || podman network create romm
    '';
  };

  # --- containers ----------------------------------------------------------------
  virtualisation.oci-containers.containers = {
    romm-db = {
      image = "docker.io/library/mariadb:11.8@sha256:2b25eed044d8a905fc485627cd479a424b44561ae5f5a39b63cc3e89edbb20d8"; # LTS; pin the major so upgrades are deliberate
      user = "${toString uid}:${toString gid}";
      environment = {
        MARIADB_DATABASE = "romm";
        MARIADB_USER = "romm-user";
        TZ = "Europe/Berlin";
      };
      environmentFiles = [ config.age.secrets."romm-db.env".path ];
      volumes = [ "${dataDir}/mysql:/var/lib/mysql" ];
      extraOptions = [
        "--network=romm"
        "--health-cmd=healthcheck.sh --connect --innodb_initialized"
        "--health-start-period=30s"
        "--health-interval=10s"
        "--health-retries=5"
      ];
    };

    romm = {
      image = "docker.io/rommapp/romm:5.5.2@sha256:2a25d29b01e74189b6d64565a9a71ca4c5bd578a2acf45abdc13477599da7076"; # check the latest tag and pin it
      user = "${toString uid}:${toString gid}";
      dependsOn = [ "romm-db" ];
      environment = {
        DB_HOST = "romm-db";
        DB_NAME = "romm";
        DB_USER = "romm-user";
        TZ = "Europe/Berlin";
        # Recommended metadata providers: add the keys to romm.env, e.g.
        #   SCREENSCRAPER_USER / SCREENSCRAPER_PASSWORD
        #   RETROACHIEVEMENTS_API_KEY
        #   STEAMGRIDDB_API_KEY
        HASHEOUS_API_ENABLED = "true";
      };
      environmentFiles = [ config.age.secrets."romm.env".path ];
      ports = [ "127.0.0.1:${toString hostPort}:8080" ];
      volumes = [
        "${dataDir}/resources:/romm/resources"
        "${dataDir}/assets:/romm/assets"
        "${dataDir}/config:/romm/config"
        "${dataDir}/redis-data:/redis-data"
        "${libraryDir}:/romm/library"
      ];
      extraOptions = [ "--network=romm" ];
    };
  };

  # Network must exist before either container starts.
  systemd.services.podman-romm-db = {
    requires = [ "podman-network-romm.service" ];
    after = [ "podman-network-romm.service" ];
  };
  systemd.services.podman-romm = {
    requires = [ "podman-network-romm.service" ];
    after = [ "podman-network-romm.service" ];
    unitConfig.RequiresMountsFor = [libraryDir];
  };
}
