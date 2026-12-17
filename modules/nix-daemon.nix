{ config, ... }: {
  nix = {
    checkConfig = false;
    distributedBuilds = true;
    extraOptions = ''
      builders-use-substitutes = true
      experimental-features = nix-command flakes impure-derivations ca-derivations
      !include ${config.sops.templates."nix-extra-config".path}
    '';
    # Enable garbage collection every week
    gc = {
      automatic = true;
      dates = "Monday 01:00 UTC";
      options = "--delete-older-than 30d";
    };
    settings = {
      # Support for nix-direnv
      keep-outputs = true;
      keep-derivations = true;
      # write the build log of derivations
      keep-build-log = true;
      # Keep building derivations when another build fails
      keep-going = true;
      # Keep temporary directories of failed builds
      keep-failed = true;
      # Allow use by wheel group
      allowed-users = [ "@wheel" "root" "nix-remote" ];
      # Trusted users are root-equivalent; declare caches in substituters instead
      trusted-users = [ "root" ];
      # Automatically merge duplicate files from the store
      auto-optimise-store = true;
    };

  };
  sops = {
    templates."nix-extra-config" = {
      content = ''
        access-tokens = github.com=${config.sops.placeholder."github-token"}
      '';
      # Readable by root (nix-daemon) and wheel (nix clients evaluating flakes);
      # nix ignores the !include for other users
      mode = "0440";
      group = "wheel";
    };
    secrets."github-token" = {
      restartUnits = [ "nix-daemon.service" ];
    };
  };
}
