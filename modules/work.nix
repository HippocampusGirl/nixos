{
  fileSystems =
    let
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "x-systemd.automount"
        "x-systemd.idle-timeout=3600"
        "x-systemd.requires=tailscale-wait.service"
        "noauto"
      ];
    in
    {
      "/work" = {
        inherit fsType options;
        device = "laptop.dzo-owl.ts.net:/work";
      };
      "/scratch" = {
        inherit fsType options;
        device = "laptop.dzo-owl.ts.net:/scratch";
      };
    };
}
