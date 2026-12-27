{ pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    gamescope
    mangohud
    protonup-qt
    lutris
    heroic
    vulkan-tools
    wineWowPackages.stable
    winetricks
  ];
}
