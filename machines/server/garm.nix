{ config, lib, pkgs, ... }:
let
  toml = pkgs.formats.toml { };
in
{
  services = {
    garm = {
      enable = true;
      settings = {
        default = {
          debug_server = false;

          callback_url = "https://garm.lea.science/api/v1/callbacks/status";
          metadata_url = "https://garm.lea.science/api/v1/metadata";

          enable_webhook_management = true;
          webhook_url = "https://garm.lea.science/webhooks";
        };
        logging = {
          enable_log_streamer = true;
          log_format = "text";
          log_level = "debug";
          log_source = true;
        };
        metrics = {
          enable = true;
        };
        jwt_auth.secret._secret = config.sops.secrets."garm/jwt-auth-secret".path;
        apiserver = {
          port = 13464;
          use_tls = false;
          cors_origins = [ "*" ];
        };
        database.passphrase._secret = config.sops.secrets."garm/database-passphrase".path;
        # Names must stay stable: pools reference their provider by name
        provider = [
          {
            name = "local";
            description = "Incus containers on this host";
            provider_type = "external";
            external = {
              provider_executable = lib.getExe pkgs.garm-provider-incus;
              config_file = toml.generate "garm-provider-local.toml" {
                unix_socket_path = "/var/lib/incus/unix.socket";
                include_default_profile = false;
                instance_type = "container";
                secure_boot = true;
                project_name = "default";
                image_remotes = {
                  "images" = {
                    addr = "https://images.linuxcontainers.org";
                    public = true;
                    protocol = "simplestreams";
                    skip_verify = false;
                  };
                };
              };
            };
          }
          {
            name = "computecanada";
            description = "Compute Canada OpenStack";
            provider_type = "external";
            external = {
              provider_executable = lib.getExe pkgs.garm-provider-openstack;
              config_file = toml.generate "garm-provider-computecanada.toml" {
                cloud = "openstack";
                network_id = "befb8194-29fb-49cf-9f89-0a251369be3d";

                boot_from_volume = true;
                root_disk_size = 96;

                # Passed in via LoadCredential below, as garm runs as a dynamic user
                credentials.clouds = "/run/credentials/garm.service/computecanada-clouds";
              };
            };
          }
        ];
      };
    };
    nginx = {
      virtualHosts = {
        "garm.lea.science" = {
          forceSSL = true;
          enableACME = true;
          # Only expose what GitHub and the runners need; the admin API is
          # reachable on the server itself at http://127.0.0.1:13464
          locations = {
            "/".return = "404";
            "/webhooks".proxyPass = "http://localhost:13464";
            "/api/v1/callbacks/".proxyPass = "http://localhost:13464";
            "/api/v1/metadata/".proxyPass = "http://localhost:13464";
            # garm-agent websocket, authenticated with the instance token
            "/agent" = {
              proxyPass = "http://localhost:13464";
              proxyWebsockets = true;
            };
          };
        };
      };
    };
  };
  systemd.services.garm.serviceConfig = {
    SupplementaryGroups = [ "incus-admin" ];
    LoadCredential = [
      "computecanada-clouds:${config.sops.secrets."computecanada/clouds".path}"
    ];
  };
  # Read by systemd as root (LoadCredential), so the defaults are fine
  sops.secrets = {
    "garm/jwt-auth-secret" = { };
    "garm/database-passphrase" = { };
    "computecanada/clouds" = { };
  };
}
