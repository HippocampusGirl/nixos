{ pkgs, ... }: {
  systemd.tmpfiles.rules = [
    "L+ /usr/bin/which - - - - ${pkgs.which}/bin/which"
  ];
}
