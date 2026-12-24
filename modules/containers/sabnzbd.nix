{ ... }:
let
  uid = 2001;
  gid = 2001;

  dataDir = "/var/lib/sabnzbd";
  downlodDir = "/mnt/";

  hostPort = 8127;
in
{
  systemd.tmpfiles.rules = [
    "d ${dataDir}    0750 ${toString uid} ${toString gid} -"
  ];
  virtualisation.oci-containers.containers = {
    sabnzbd = {
      image = "lscr.io/linuxserver/sabnzbd:5.2.0-ls287";
      ports = [ "127.0.0.1:${toString hostPort}:8080" ];
      environment = {
        PUID = "${toString uid}";
        PGID = "${toString gid}";
        TZ = "Europe/Berlin";
      };
      volumes = [
        "${dataDir}:/config"
        "${downlodDir}:/downloads"
      ];
    };
  };
}
