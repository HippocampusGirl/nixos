{ pkgs, ... }: {
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libGL
      libxcrypt
      libxcrypt-legacy
      libxxf86vm
      linux-pam
      ncurses5
    ];
  };
}
