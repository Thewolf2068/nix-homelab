{ ... }:
{

  services = {
    pelican-panel = {
      enable = true;
      domain = "https://pelican-panel.miquella.dev";
      port = 443;
      openFirewall = true;
      secretEnvironmentFile = "/var/lib/secrets/pelican-panel.env";
    };

    pelican-wings = {
      enable = true;
      domain = "pelican.miquella.dev";

      openFirewall = true;

      configuration = {
        remote = "https://pelican-panel.miquella.dev";
        api.ssl.enabled = false;
      };

      secretConfigurationFile =
        "/var/lib/secrets/pelican-wings.yml";
    };

    caddy.virtualHosts."pelican.miquella.dev".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
      '';
  };
}
