{ ... }:
{

  services = {
    pelican-panel = {
      enable = true;
      domain = "https://pelican-panel.miquella.dev";
      port = 443;
      openFirewall = true;
      secretEnvironmentFile = "/var/lib/pelican-secrets/pelican.env";
    };

    pelican-wings = {
      enable = true;
      domain = "pelican.miquella.dev";

      openFirewall = false;

      configuration = {
        remote = "https://pelican-panel.miquella.dev";
        api.ssl.enabled = false;
      };

      secretConfigurationFile =
        "/var/lib/pelican-secrets/wings.yml";
    };

    caddy.virtualHosts."pelican.miquella.dev".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
      '';
  };
}
