{ self, modulesPath, pkgs, ... }:

{
  imports = [
    # Minimal NixOS installation media, with COSMIC and the workstation tools
    # layered on top. The installer is performed with nixos-install from a
    # terminal; no disk is partitioned or formatted automatically.
    (modulesPath.path + "/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix")
    ../modules/system.nix
    ../modules/desktop/cosmic.nix
    ../modules/hardware/nvidia.nix
    ../modules/gaming/steam.nix
    ../modules/containers/podman.nix
    ../modules/development/tools.nix
    ../modules/security/base.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  nixpkgs.config.allowUnfree = true;

  networking.hostName = "nixos-workstation-installer";

  # Include the flake source on the media so the target system can be
  # installed without fetching this configuration from the network.
  isoImage.isoName = "nixos-workstation-installer.iso";
  isoImage.volumeID = "NIXOS_WORKSTATION";
  isoImage.contents = [
    {
      source = self.outPath;
      target = "/nixos-config";
    }
  ];

  # Useful installation and hardware-inspection tools. The package closure
  # of every item is copied into the ISO's Nix store.
  environment.systemPackages = with pkgs; [
    git
    nixos-install-tools
    gptfdisk
    parted
    dosfstools
    e2fsprogs
    btrfs-progs
    cryptsetup
    lvm2
    smartmontools
    testdisk
    nvme-cli
    efibootmgr
    dmidecode
    pciutils
    usbutils
    lshw
    ethtool
    nmap
    rsync
    tmux
    vim
  ];

  # This is an installer image, not the installed machine's account setup.
  # The flake source on the ISO contains the four-account target configuration.
  system.stateVersion = "25.11";
}
