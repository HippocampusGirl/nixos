{ pkgs, ... }: {
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      glib
      libGL
      libice
      libsm
      libx11
      libxcrypt
      libxcrypt-legacy
      libxext
      libxrender
      libxxf86vm
      linux-pam
      ncurses5
      stdenv.cc.cc.lib
      zlib
    ];
  };
}
