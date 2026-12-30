{ lib, pkgs, ... }:
{
  services.ollama.enable = true;
  services.ollama.package = pkgs.ollama-rocm;
  services.ollama.host = lib.mkDefault "127.0.0.1";
  services.ollama.environmentVariables = {
    GGML_ROCM_ENABLE_UNIFIED_MEMORY = "1";
    OLLAMA_FLASH_ATTENTION = "1";
    OLLAMA_KV_CACHE_TYPE = "q8_0";
    OLLAMA_KEEP_ALIVE = "-1";
  };
}