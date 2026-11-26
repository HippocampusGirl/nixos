{ pkgs, ... }: {
  hardware.sane.enable = true;
  services.udev.packages = with pkgs; [ vuescan gnome-settings-daemon ];
}
