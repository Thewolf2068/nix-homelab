{ config, ... }:

{

  age.secrets.romm-env = {
    file = ../secrets/romm.env.age;
    owner = "root";
    mode = "0400";
  };
  services.romm = {
    enable = true;
    nginx.virtualHost = "romm.miquella.dev";
    port = 6145;
    environmentFile = config.age.secrets.romm-env.path;
  };

  # keep nginx off 80/443 so it doesn't clash with Caddy
  services.nginx.virtualHosts."romm.miquella.dev".listen = [
    { addr = "127.0.0.1"; port = 8081; }
  ];

  services.caddy.virtualHosts."romm.miquella.dev".extraConfig = ''
    reverse_proxy 127.0.0.1:8081
  '';
}
