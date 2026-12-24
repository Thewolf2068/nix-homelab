{ ... }:
{
  services.caddy = {
    enable = true;
    email = "malenia@miquella.dev";
    acmeCA = "https://acme-v02.api.letsencrypt.org/directory";
    virtualHosts = {
      "romm.miquella.dev".extraConfig = ''
        reverse_proxy 127.0.0.1:8085
      '';
      "switch.miquella.dev".extraConfig = ''
        reverse_proxy 127.0.0.1:9512
      '';
      "sabnzbd.miquella.dev".extraConfig = ''
        reverse_proxy 127.0.0.1:8127
      '';
      "jdownloader.miquella.dev".extraConfig = ''
        reverse_proxy 127.0.0.1:5800
      '';
      "compressatorium.miquella.dev".extraConfig = ''
        reverse_proxy 127.0.0.1:8582
      '';
    };
  };
}
