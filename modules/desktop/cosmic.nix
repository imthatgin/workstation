{ pkgs, ... }:

{
  services.xserver.enable = true;

  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # Keep the host session native Wayland; XWayland is available for compatibility.
  programs.xwayland.enable = true;

  environment.systemPackages = with pkgs; [
    xdg-utils
    wl-clipboard
    wayland-utils
    grim
    slurp
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-cosmic
      xdg-desktop-portal-gtk
    ];
  };
}
