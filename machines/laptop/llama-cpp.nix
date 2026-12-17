{ config, lib, pkgs, ... }:
let
  llama-cpp = pkgs.unstable.llama-cpp.override {
    # rocmSupport = true;
    vulkanSupport = true;
  };
in
{
  environment.systemPackages = [ llama-cpp pkgs.amdgpu_top ];
  services.llama-cpp = {
    enable = false;
    port = 13414;

    package = llama-cpp;

    model = pkgs.fetchurl {
      url = "https://huggingface.co/numind/NuExtract3-GGUF/resolve/main/NuExtract3-Q8_0.gguf";
      sha256 = "sha256-4B93uMWs9xbP/JS8XKrm4TmheeB8joKb8PVxoQ/hPJU=";
    };

    # extraFlags = [
    #   "--load-mode"
    #   "none"
    #   "--no-warmup"
    #   "--ctx-size"
    #   "131072"
    #   "--n-gpu-layers"
    #   "65536"
    #   "--flash-attn"
    #   "on"
    #   "--spec-type"
    #   "draft-mtp"
    #   "--spec-draft-n-max"
    #   "2"
    #   "--temp"
    #   "0.6"
    #   "--chat-template-kwargs"
    #   ''{"enable_thinking": true}''
    # ];
  };

  systemd.services.llama-cpp = lib.mkIf config.services.llama-cpp.enable {
    environment = {
      HSA_OVERRIDE_GFX_VERSION = "11.5.1"; # Strix Halo
      HOME = "/var/lib/llama-cpp";
      XDG_CACHE_HOME = "/var/cache/llama-cpp";
      TMPDIR = "/run/llama-cpp";
    };
    serviceConfig = {
      StateDirectory = "llama-cpp";
      CacheDirectory = "llama-cpp";
      RuntimeDirectory = "llama-cpp";
    };
  };
}
