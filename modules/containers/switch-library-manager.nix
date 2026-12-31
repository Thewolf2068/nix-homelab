{ ... }:
let
  uid = 2001;
  gid = 2001;

  dataDir = "/var/lib/switch-library";
  libraryDir = "/mnt/romm/roms";

  hostPort = 9512;
in
{
  systemd.tmpfiles.rules = [
    "d ${dataDir}    0750 ${toString uid} ${toString gid} -"
  ];

  virtualisation.oci-containers.containers = {
    switch-library-manager-web = {
      image = "docker.io/delfus77/switch-library-manager-web:2.0.68@sha256:57d46148f8d159ff1ea0cae3fe008fe5ab2fde016908475de810091ea080057f";
      entrypoint = "/usr/local/bin/switch-library-manager-web";
      user = "${toString uid}:${toString gid}";
      extraOptions = [ "--no-healthcheck" ];
      ports = [ "127.0.0.1:${toString hostPort}:3000" ];
      environment = {
        HOME = "/usr/local/share/switch-library-manager-web";
        SLM_DATA_DIR = "/usr/local/share/switch-library-manager-web";
        TZ = "Europe/Berlin";
      };
      volumes = [
        "${dataDir}:/usr/local/share/switch-library-manager-web"
        "${libraryDir}:/mnt/roms"
      ];
    };
  };
}
