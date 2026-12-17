{ pkgs, lib, ... }:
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
in
{
  environment.systemPackages = [ llama-cpp pkgs.amdgpu_top ];
  services.llama-swap = {
    enable = true;
    port = 13415;

    settings = {
      healthCheckTimeout = 60;
      models =
        let
          buildModel = { url, hash, sampling }:
            let
              model = pkgs.fetchurl { inherit url hash; };
              extraFlags = [
                # Replaced by `--load-mode none` in newer llama.cpp builds
                "--no-mmap"
                "--no-warmup"
                "--ctx-size"
                "65536"
                "--n-gpu-layers"
                "65536"
                "--flash-attn"
                "on"
                "--no-webui"
              ] ++ sampling ++ lib.optionals (lib.hasInfix "MTP" url) [
                "--spec-type"
                "draft-mtp"
                "--spec-draft-n-max"
                "2"
              ];
            in
            {
              cmd = "${llama-server} --port \${PORT} --model ${model} ${lib.escapeShellArgs extraFlags}";
            };
        in
        {
          "Qwen3.6-27B-MTP-GGUF" = buildModel {
            url = "https://huggingface.co/unsloth/Qwen3.6-27B-MTP-GGUF/resolve/main/Qwen3.6-27B-Q4_K_M.gguf";
            hash = "sha256-p8vT7MDj+bMz7e5hrma8h+1xPF1JWHqDVYFHIu0yng8=";
            # https://unsloth.ai/docs/models/qwen3.6#mtp-qwen3.6-27b
            sampling = [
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
            ];
          };
          "gemma-4-26B-A4B-it-GGUF" = buildModel {
            url = "https://huggingface.co/unsloth/gemma-4-26B-A4B-it-GGUF/resolve/main/gemma-4-26B-A4B-it-UD-Q4_K_M.gguf";
            hash = "sha256-NMdGsdUKuBPinNRsR5bj9Dx0GQGlgvk6Z7Vbn8loezU=";
            sampling = [
              "--temp"
              "1.0"
              "--top-p"
              "0.95"
              "--top-k"
              "64"
            ];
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
      ProcSubset = lib.mkForce "all";
    };
  };
}
