{ pkgs, ... }:
{
  environment = {
    systemPackages = with pkgs; [
      unstable.antigravity-cli
      unstable.claude-code
      unstable.codex
      rtk
    ];
  };
}
