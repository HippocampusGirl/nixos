{ pkgs, ... }:
{
  environment = {
    systemPackages = with pkgs; [
      unstable.antigravity-cli
      claude-code
      unstable.codex
      rtk
    ];
  };
}
