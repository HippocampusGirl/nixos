{
  services.audiobookshelf = {
    enable = true;
    port = 13448;
  };
  services.nginx.virtualHosts."audiobookshelf.home.lea.science" = {
    forceSSL = true;
    useACMEHost = "home.lea.science";
    acmeRoot = null;

    locations."/" = {
      proxyPass = "http://localhost:13448";
      proxyWebsockets = true; # Required for real-time progress syncing
    };
  };
}
