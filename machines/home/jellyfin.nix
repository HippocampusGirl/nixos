{
  services.jellyfin = { enable = true; };
  services.nginx.virtualHosts."jellyfin.home.lea.science" = {
    forceSSL = true;
    useACMEHost = "home.lea.science";
    acmeRoot = null;
    locations."/".proxyPass = "http://localhost:8096";
  };
}
