{ pkgs, utils, ... }:
let
  version = "9444";
  llama-cpp = (pkgs.llama-cpp.override {
    cudaSupport = true;
  }).overrideAttrs
    (attrs: {
      inherit version;
      src = pkgs.fetchFromGitHub {
        owner = "ggml-org";
        repo = "llama.cpp";
        tag = "b${version}";
        hash = "sha256-6vqu6vOpx1bLWiOQpTtActYI4ckhtklkAa0Bekd7mYs=";
      };
      npmDepsHash = "sha256-Iyg8FpcTKf2UYHuK7mA3cTAqVaLcQPcS0YCa5Qf01Gc=";
    });

  llama-server = pkgs.lib.getExe' llama-cpp "llama-server";
  extraFlags = [
    "--no-mmap"
    "--no-warmup"
    "--ctx-size"
    "65536"
    "--n-gpu-layers"
    "65536"
    "--flash-attn"
    "on"
    "--no-webui"
    # https://unsloth.ai/docs/models/qwen3.6#mtp-qwen3.6-27b
    "--temp"
    "1.0"
    "--top-p"
    "0.95"
    "--top-k"
    "20"
    "--presence-penalty"
    "1.5"
    "--min-p"
    "0.00"
    "--spec-type"
    "draft-mtp"
    "--spec-draft-n-max"
    "2"
  ];
in
{
  environment.systemPackages = [ llama-cpp pkgs.amdgpu_top ];
  services.llama-swap = {
    enable = true;
    port = 13415;

    settings = {
      healthCheckTimeout = 60;
      models = {
        "Qwen3.6-27B-MTP-GGUF" =
          let
            model = pkgs.fetchurl {
              url = "https://huggingface.co/unsloth/Qwen3.6-27B-MTP-GGUF/resolve/main/Qwen3.6-27B-Q4_K_M.gguf";
              sha256 = "sha256-p8vT7MDj+bMz7e5hrma8h+1xPF1JWHqDVYFHIu0yng8=";
            };
          in
          {
            cmd = "${llama-server} --port \${PORT} --model ${model} ${utils.escapeSystemdExecArgs extraFlags}";
          };
      };
    };
  };

  systemd.services.llama-swap = {
    environment = {
      HOME = "/var/lib/llama-swap";
      XDG_CACHE_HOME = "/var/cache/llama-swap";
      TMPDIR = "/run/llama-swap";
    };
    serviceConfig = {
      StateDirectory = "llama-swap";
      CacheDirectory = "llama-swap";
      RuntimeDirectory = "llama-swap";
    };
  };
}
