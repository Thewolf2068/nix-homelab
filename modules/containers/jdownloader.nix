{ config, ... }:

let
  # Shared container uid/gid (same as romm).
  uid = 2001;
  gid = 2001;

  configDir = "/var/lib/jdownloader-2";
  # Where finished downloads land. Point this at the directory your other
  # containers (RomM, Jellyfin, ...) read from.
  downloadDir = "/mnt";
  romInboxDir = "/var/lib/compressatorium/inbox";

  # Host port, loopback only. Reach it via ssh -L or Caddy later.
  hostPort = 5800;
in
{
  age.secrets."jdownloader2.env".file = ../../secrets/jdownloader2.env.age;
  age.secrets."gluetun.env".file = ../../secrets/gluetun.env.age;

  boot.kernelModules = [ "tun" ];

  systemd.tmpfiles.rules = [
    "d ${configDir}   0750 ${toString uid} ${toString gid} -"
    "d ${downloadDir} 0775 ${toString uid} ${toString gid} -"
  ];

  virtualisation.oci-containers.containers.gluetun = {
    image = "docker.io/qmcgaw/gluetun:v3.41.4@sha256:b395fc6795b153dbbbee49e30a44b3684dc111e924d4ccdf0b48d9c42a40a3f6";
    environment = {
      VPN_SERVICE_PROVIDER = "protonvpn";
      VPN_TYPE = "wireguard";
      SERVER_COUNTRIES = "Netherlands";
      TZ = "Europe/Berlin";
      DNS_UPSTREAM_RESOLVER_TYPE = "plain";
      FREE_ONLY = "on";
    };
    environmentFiles = [ config.age.secrets."gluetun.env".path ];

    # JDownloader shares this network namespace, so its port is published here.
    ports = [ "127.0.0.1:${toString hostPort}:5800" ];
    extraOptions = [
      "--cap-add=NET_ADMIN"
      "--device=/dev/net/tun"
    ];
  };

  virtualisation.oci-containers.containers.jdownloader-2 = {
    image = "docker.io/jlesage/jdownloader-2:v26.12.2@sha256:77052c3f0523ca7f2401ba63761cb7cc12f4a9816a75af543f0f967af36523d2";
    environment = {
      USER_ID = toString uid;
      GROUP_ID = toString gid;
      TZ = "Europe/Berlin";
      WEB_AUTHENTICATION = "1";
      WEB_AUTHENTICATION_ALLOW_INSECURE = "1";
    };
    environmentFiles = [ config.age.secrets."jdownloader2.env".path ];

    dependsOn = [ "gluetun" ];
    extraOptions = [ "--network=container:gluetun" ];
    volumes = [
      "${configDir}:/config:rw"
      "${downloadDir}:/output:rw"
      "${romInboxDir}:/inbox:rw"
    ];
  };
}
