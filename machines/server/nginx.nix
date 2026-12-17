{
  imports = [ ./mta-sts.nix ];

  services = {
    fail2ban = {
      enable = true;
      jails = {
        "nginx-http-auth".enabled = true;
        "nginx-botsearch".enabled = true;
      };
    };
    nginx = {
      enable = true;
      virtualHosts = {
        "lea.science" = {
          forceSSL = true;
          enableACME = true;
          locations."/".root = "/www/lea.science";
        };
        "server.lea.science" = {
          forceSSL = true;
          enableACME = true;
          locations."/".root = "/www/server.lea.science";
        };
        "fmri.science" = {
          forceSSL = true;
          enableACME = true;
          locations = {
            "/".root = "/www/fmri.science";
            "= /halfpipe".return = "301 /halfpipe/";
            "/halfpipe/" = {
              proxyPass = "https://halfpipe.github.io/HALFpipe/";
              extraConfig = ''
                proxy_set_header Host halfpipe.github.io;
                proxy_ssl_server_name on;
                proxy_redirect https://halfpipe.github.io/HALFpipe/ https://fmri.science/halfpipe/;
              '';
            };
          };
        };
      };
    };
  };
}
