{ config, pkgs, ... }: {
  networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];
  networking.networkmanager.unmanaged = [ config.services.tailscale.interfaceName ];
  services.tailscale = {
    enable = true;
    package = pkgs.tailscale;
    openFirewall = true;
    port = 13475;
    useRoutingFeatures = "both";
    extraDaemonFlags = [ "--no-logs-no-support" ];
  };
  systemd.services = {
    tailscaled = rec {
      after = [ "network-online.target" "systemd-resolved.service" ];
      wants = after;
    };
    # https://github.com/abl030/nixosconfig/blob/50047081aba595419b9489e09e4e934cb636ea16/modules/nixos/services/tailscale/default.nix#L99
    tailscale-wait = {
      description = "Wait for Tailscale interface to be bindable";
      after = [ "tailscaled.service" ];
      wants = [ "tailscaled.service" ];
      serviceConfig = {
        Type = "oneshot";
        NoNewPrivileges = true;
        RemainAfterExit = true;
        TimeoutStartSec = "900s";
        ExecStart = "${config.services.tailscale.package}/bin/tailscale wait --timeout=600s";
      };
    };
  };
}
