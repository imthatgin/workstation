{ config, pkgs, lib, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;

    # Turing (RTX 20 / GTX 16) and newer: normally true.
    # Older GPUs: set false after checking supported driver branch.
    open = true;

    # Leave package selection to nixpkgs unless you have a reason to pin it.
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # NVIDIA CDI for Podman GPU containers.
  hardware.nvidia-container-toolkit.enable = true;

  environment.systemPackages = with pkgs; [
    vulkan-tools
    vulkan-loader
    glxinfo
    nvtopPackages.nvidia
  ];
}
