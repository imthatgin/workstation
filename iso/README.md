# NixOS Workstation Installer ISO

This flake exposes `nixosConfigurations.workstation-iso`. It creates an x86_64
NixOS installer ISO with COSMIC, NVIDIA support, Steam/gaming packages, Podman,
development tools, disk utilities, and the complete workstation flake source
copied onto the media at `/nixos-config`.

## Build

On an x86_64-linux NixOS machine (or a Linux machine with Nix and flakes enabled):

```bash
nix flake lock
nix eval .#nixosConfigurations.workstation-iso.config.system.build.isoImage.drvPath
nix build .#nixosConfigurations.workstation-iso.config.system.build.isoImage
```

Commit the generated `flake.lock` so future ISO builds and installations use the
same pinned nixpkgs revision. The first build needs network access to fetch the
flake input unless it is already in the local Nix store. The ISO is written under
`result/iso/`. Its name is
`nixos-workstation-installer.iso`.

The image is intentionally a manual installer: it does not partition, format,
or install to a disk automatically. Review the target disk carefully before
running any destructive storage commands.

## Install from the USB

1. Write the ISO to a USB drive (this erases that USB drive):

   ```bash
   sudo dd if=result/iso/nixos-workstation-installer.iso of=/dev/sdX \
     bs=4M status=progress oflag=sync
   ```

   Replace `/dev/sdX` with the whole USB device, not a partition. Verify it with
   `lsblk` first. Alternatively use a graphical imaging utility.

2. Boot the USB in UEFI mode and connect to the network if available.
3. Open a terminal and inspect disks with `lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS`.
4. Partition and format the target disk using your preferred layout. For
   encrypted installations, set up LUKS before creating filesystems. No
   partition layout is assumed by this project.
5. Mount the target root filesystem at `/mnt`, and mount the EFI System
   Partition at `/mnt/boot` (or `/mnt/boot/efi` if you deliberately change the
   host configuration accordingly).
6. Copy the bundled flake to the target and generate hardware configuration:

   ```bash
   sudo mkdir -p /mnt/etc/nixos
   sudo cp -a /nixos-config/. /mnt/etc/nixos/
   sudo nixos-generate-config --root /mnt
   ```

   `nixos-generate-config` creates `/mnt/etc/nixos/hardware-configuration.nix`,
   which is imported by `hosts/workstation/default.nix`. Keep that generated
   file; do not overwrite it with a generic example.

7. Review `/mnt/etc/nixos/hosts/workstation/default.nix`,
   `/mnt/etc/nixos/modules/hardware/nvidia.nix`, and the account definitions.
   The default hostname is `workstation`; the timezone is `Europe/Oslo`.
8. Install:

   ```bash
   sudo nixos-install --flake /mnt/etc/nixos#workstation
   ```

9. Set passwords before rebooting:

   ```bash
   sudo nixos-enter --root /mnt -c 'passwd admin'
   sudo nixos-enter --root /mnt -c 'passwd user'
   sudo nixos-enter --root /mnt -c 'passwd development'
   ```

10. Reboot, remove the USB, and log in as `user`. Use `admin` for system
    administration and `development` for the separate development desktop.

## What “fully bundled” means here

NixOS includes the runtime closure of the packages referenced by the ISO
configuration in the ISO's Nix store. The flake source and the development
Containerfiles/profiles are also on the ISO. This is designed to avoid fetching
those Nix packages or the configuration during installation.

It does **not** currently bundle every Podman base image, Steam game, firmware
blob for every possible machine, or arbitrary third-party runtime download.
Those may still require network access. Container images can be preloaded as a
separate optional image bundle in a later iteration.

The image is expected to be large because it includes COSMIC, NVIDIA, Steam,
IDE/tooling, and container utilities. Build it and inspect its final size before
choosing USB media.

## Hardware notes

- The ISO is x86_64-only and includes the NVIDIA driver configuration from the
  workstation modules. Check that your GPU is supported by the selected stable
  driver branch. Turing and newer generally support the open kernel module;
  older hardware may need `hardware.nvidia.open = false`.
- A machine without NVIDIA hardware can still boot using fallback graphics in
  many cases, but this ISO is primarily intended for the target NVIDIA system.
- Secure Boot is not configured here. Use the firmware settings appropriate to
  your installation and Secure Boot policy.
- The installed system imports the machine-specific
  `hardware-configuration.nix`; this ISO does not replace that file.

## Reproducibility

The ISO and workstation use the same `flake.lock` once generated. Commit that
lock file to pin nixpkgs. Rebuild the ISO after changing the workstation
modules so the media and installed configuration stay aligned.
