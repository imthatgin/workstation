{ config, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system.nix
    ../../modules/accounts/users.nix
    ../../modules/security/vault.nix
    ../../modules/desktop/cosmic.nix
    ../../modules/hardware/nvidia.nix
    ../../modules/gaming/steam.nix
    ../../modules/containers/podman.nix
    ../../modules/security/base.nix
    ../../modules/development/tools.nix
  ];

  networking.hostName = "workstation";

  # Accounts are declared in modules/accounts/users.nix.

  system.stateVersion = "25.11";
}
