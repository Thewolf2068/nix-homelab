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
      image = "docker.io/delfus77/switch-library-manager-web:2.0.70@sha256:acb52608ec5b80e4dce6fc0147098ee77fe046a9a56b7cc99a18ef1a27aa1034";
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
