# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, lib, ... }: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # ./llama-cpp.nix
    ./vr.nix
  ];

  boot = {
    kernelPackages = pkgs.linuxPackages_7_3;
    # Use the systemd-boot EFI boot loader
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelParams = [
      "usbcore.autosuspend=-1"
      "amdgpu.dcdebugmask=0x10"
      "amdgpu.mpo=0"
      "amdgpu.sg_display=0"
    ];
    supportedFilesystems = [ "exfat" "nfs" "zfs" ];
    zfs = {
      package = pkgs.zfs_unstable;
      devNodes = "/dev/disk/by-path";
      forceImportRoot = false;
      requestEncryptionCredentials = true;
    };
  };

  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = false;
    modesetting.enable = true;
    powerManagement.enable = true;
  };
  hardware.amdgpu = {
    initrd.enable = true;
    opencl.enable = true;
  };
  hardware.nvidia-container-toolkit.enable = true;
  nixpkgs.config = {
    allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
      "claude-code"
      "cccl"
      "cuda_crt"
      "cuda_cudart"
      "cuda_cuobjdump"
      "cuda_cupti"
      "cuda_cuxxfilt"
      "cuda_gdb"
      "cuda-merged"
      "cuda_nvcc"
      "cuda_nvdisasm"
      "cuda_nvml_dev"
      "cuda_nvprune"
      "cuda_nvrtc"
      "cuda_nvtx"
      "cuda_profiler_api"
      "cuda_sanitizer_api"
      "cudnn"
      "discord"
      "discord-unwrapped"
      "firefox-esr-140-bin-unwrapped"
      "ffmpeg-full"
      "libcublas"
      "libcufft"
      "libcurand"
      "libcusolver"
      "libcusparse"
      "libnpp"
      "libnvjitlink"
      "libnvvm"
      "nvidia-kernel-modules"
      "nvidia-settings"
      "nvidia-x11"
      "steam"
      "steam-unwrapped"
      "zoom"
    ];
    permittedInsecurePackages = [ "firefox-esr-140-bin-unwrapped-140.17.0esr" ];
  };
  boot.kernelModules = [
    "nvidia_uvm"
  ];
  environment.systemPackages = with pkgs; [
    (pkgs.ffmpeg-full.override { withUnfree = true; })
    cudatoolkit
    stdenv.cc
  ];
  environment.sessionVariables = {
    CPATH = with pkgs; [
      "${cudatoolkit}/include"
      "${cudaPackages.cudnn}/include"
    ];
    LD_LIBRARY_PATH = [ "/run/opengl-driver/lib" ];
  };
  programs.nix-ld.libraries = with pkgs; [ cudatoolkit cudaPackages.cudnn ];

  hardware.enableRedistributableFirmware = true;

  documentation = {
    # Disable documentation to improve performance
    enable = false;
    nixos.enable = false;
  };

  networking = {
    hostName = "desktop";
    hostId = "13413404";
    firewall.enable = true;
    networkmanager.enable = true;
    nftables.enable = true;
  };

  services.printing = {
    enable = true;
    drivers = [ pkgs.brlaser ];
  };

  time = { timeZone = "Europe/Berlin"; };

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };
    spiceUSBRedirection.enable = true;
  };
  services.spice-vdagentd.enable = true;

  sops = {
    defaultSopsFile = ./secrets.yaml;
    # If either of these paths does not exist immediately after boot, then 
    # sops-nix will fail and not decrypt any secrets. That means that the
    # the secrets will not be available when the users are generated. 
    # This can lead to login issues
    age.sshKeyPaths = [ "/persist/etc/ssh/ssh_host_ed25519_key" ];
    # Specification of the secrets/
    secrets."users/lea/hashed-password" = { neededForUsers = true; };
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.05"; # Did you read the comment?

}
