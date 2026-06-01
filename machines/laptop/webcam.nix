{ pkgs, ... }:
{
  boot.kernelPatches = [{
    name = "amd-isp4";
    patch = pkgs.stdenv.mkDerivation {
      pname = "amd-isp4";
      version = "v11";

      src = pkgs.fetchurl {
        url = "https://lore.kernel.org/lkml/20260506093250.93460-1-Bin.Du@amd.com/t.mbox.gz";
        hash = "sha256-aqkOCx+0O+g3Z3raUX0kQ2c+/XkRnfe76JgSe5te8ro=";
      };
      
      dontUnpack = true;

      nativeBuildInputs = with pkgs; [ b4 git gzip ];
      buildPhase = ''
        export XDG_CACHE_HOME=$PWD/.cache XDG_DATA_HOME=$PWD/.local
        zcat $src | b4 --offline-mode am --no-cache --use-local-mbox - --mbox-name patch
      '';
      installPhase = "cp patch.mbx $out";
    };
  }];
}
