{ pkgs, ... }: {
  networking.networkmanager = {
    dns = "systemd-resolved";
    plugins = with pkgs;[
      networkmanager-openconnect
      networkmanager-openvpn
    ];
  };
  services.resolved.enable = true;
}
