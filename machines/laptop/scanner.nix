{ pkgs, ... }: {
  hardware.sane.enable = true;
  # DS-940DW is driverless (eSCL over IPP-over-USB); also pulls in sane-airscan
  services.ipp-usb.enable = true;
  services.udev.packages = with pkgs; [ vuescan gnome-settings-daemon ];
}
