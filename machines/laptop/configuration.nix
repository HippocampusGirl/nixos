# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, lib, ... }:
{
  imports =
    [
      # Include the results of the hardware scan
      ./hardware-configuration.nix
      ./iphone.nix
      ./llama-cpp.nix
      ./networking.nix
      ./nginx.nix
      ./secure-boot.nix
      ./scanner.nix
      ./zrepl.nix
    ];

  boot = {
    kernelPackages = pkgs.linuxPackages_7_3;
    kernelParams = [ "usbcore.autosuspend=-1" ];
    zfs = {
      package = pkgs.zfs_unstable;
      forceImportRoot = false;
    };
    tmp.cleanOnBoot = true;
  };

  hardware.amdgpu = {
    initrd.enable = true;
    opencl.enable = true;
  };
  hardware.enableRedistributableFirmware = true;

  console = {
    useXkbConfig = true; # use xkb.options in tty
  };

  environment.systemPackages = with pkgs; [
    incus
    masterpdfeditor4
    poppler-utils
    spice-gtk # Remote desktop client
    vuescan
  ];

  # Select internationalisation properties
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_TIME = "en_CA.UTF-8";
    };
  };

  networking = {
    hostId = "1ea1ea12";
    hostName = "laptop";
    firewall = {
      enable = true;
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 67 24727 ];
    };
    networkmanager.enable = true;
    nftables.enable = true;
  };

  nixpkgs.config = {
    allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
      "claude-code"
      "corefonts"
      "discord"
      "discord-unwrapped"
      "firefox-esr-140-bin-unwrapped"
      "hplip"
      "masterpdfeditor4"
      "steam"
      "steam-unwrapped"
      "vista-fonts"
      "vscode-with-extensions"
      "vuescan"
      "zoom"
    ];
    permittedInsecurePackages = [ "firefox-esr-140-bin-unwrapped-140.17.0esr" ];
  };

  powerManagement.enable = true;

  sops = {
    # This is using an age key that is expected to already be in the filesystem
    age.keyFile = "/var/lib/sops/key.txt";
    defaultSopsFile = ./secrets.yaml;
  };

  time.timeZone = "America/Montreal";
  # time.timeZone = "Europe/Berlin";

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };
    spiceUSBRedirection.enable = true;
  };
  services.spice-vdagentd.enable = true;

  services.tailscale = {
    openFirewall = lib.mkForce false;
    port = lib.mkForce 41641;
    useRoutingFeatures = lib.mkForce "client";
  };

  services.fwupd.enable = true;

  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser pkgs.hplipWithPlugin ];
  };

  services.nfs = {
    settings = {
      nfsd.udp = true;
      nfsd.rdma = true;
      nfsd."vers3" = false;
      nfsd."vers4" = true;
      nfsd."vers4.0" = false;
      nfsd."vers4.1" = false;
      nfsd."vers4.2" = true;
    };
    server = {
      enable = true;
      hostName = "laptop.dzo-owl.ts.net";
    };
  };
  systemd.services.nfs-server = {
    after = [ "tailscale-wait.service" ];
    requires = [ "tailscale-wait.service" ];
  };

  # This option defines the firste this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than th version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.05"; # Did you read the comment?
}

