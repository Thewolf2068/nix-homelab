{ ... }:
let
  uid = 2001;
  gid = 2001;

  dataDir = "/var/lib/firefox";

  hostPort1 = 3000;
  hostPort2 = 3001;
in
{
  systemd.tmpfiles.rules = [
    "d ${dataDir}    0750 ${toString uid} ${toString gid} -"
  ];
  virtualisation.oci-containers.containers = {
    firefox = {
      image = "lscr.io/linuxserver/firefox:1162.0.1";
      ports = [ 
        "127.0.0.1:${toString hostPort1}:3000"
        "127.0.0.1:${toString hostPort2}:3001"
        ];
      environment = {
        PUID = "${toString uid}";
        PGID = "${toString gid}";
        TZ = "Europe/Berlin";
      };
      volumes = [
        "${dataDir}:/config"
      ];
    };
  };
}
