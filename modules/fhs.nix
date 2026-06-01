{ pkgs, ... }: {
  environment = {
    systemPackages = with pkgs;
      [
        (buildFHSEnv {
          name = "fhs";
          targetPkgs = _: [
            linux-pam
            libGL
            libxcrypt
            libxcrypt-legacy
            libxxf86vm
            ncurses5
            openssl
            tcsh
            which
            zlib
          ];
          runScript = "zsh";
        })
      ];
  };
}
