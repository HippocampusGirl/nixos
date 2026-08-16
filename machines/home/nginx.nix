{ config, ... }: {
  security.acme.certs."home.lea.science" = {
    dnsProvider = "cloudflare";
    extraDomainNames = [ "*.home.lea.science" ];
    environmentFile = config.sops.secrets."acme/environment".path;
    group = "nginx";
  };
  services.nginx = {
    enable = true;
  };
  sops.secrets."acme/environment" = {
    owner = config.users.users.acme.name;
    group = config.users.groups.acme.name;
  };
}
