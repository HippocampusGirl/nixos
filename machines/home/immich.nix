{ pkgs, ... }: {
  services.immich = {
    enable = true;
    mediaLocation = "/z/photos";
  };
  services.postgresql.package = pkgs.postgresql_18;

  services.nginx.virtualHosts."immich.home.lea.science" = {
    forceSSL = true;
    useACMEHost = "home.lea.science";
    acmeRoot = null;

    # Disable the upload limit for large video backups
    extraConfig = ''
      client_max_body_size 0; 
    '';

    locations."/" = {
      proxyPass = "http://localhost:2283";
      proxyWebsockets = true; # Required for the timeline and real-time syncing
    };
  };
}
