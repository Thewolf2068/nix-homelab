{ ... }:
{
  services.caddy = {
    enable = true;
    email = "malenia@miquella.dev";
    acmeCA = "https://acme-v02.api.letsencrypt.org/directory";
    openFirewall = true;
  };
}
