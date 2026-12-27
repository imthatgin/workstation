{ config, lib, pkgs, ... }:

{
  users.groups.projects = {};
  users.groups.vault = {};

  # Separate maintenance identity so the daily account never needs sudo.
  users.users.admin = {
    isNormalUser = true;
    description = "System administration account";
    extraGroups = [ "wheel" "networkmanager" ];
  };

  users.users.user = {
    isNormalUser = true;
    description = "Daily desktop account";
    extraGroups = [ "networkmanager" "video" "render" "audio" "projects" ];
    # Deliberately no wheel membership and no access to the vault group.
  };

  users.users.development = {
    isNormalUser = true;
    description = "Development and container account";
    extraGroups = [ "networkmanager" "video" "render" "audio" "projects" ];
    linger = true;
    subUidRanges = [ { start = 100000; count = 65536; } ];
    subGidRanges = [ { start = 100000; count = 65536; } ];
    # Set a password after installation with: sudo passwd development
  };

  users.users.vault = {
    isSystemUser = true;
    group = "vault";
    description = "Non-interactive credential owner";
    home = "/var/lib/vault";
    createHome = false;
    shell = "${pkgs.shadow}/bin/nologin";
  };

  # Shared source tree only. Homes, container storage, and credentials remain separate.
  systemd.tmpfiles.rules = [
    "d /srv/projects 2770 root projects - -"
    "d /var/lib/vault 0700 vault vault - -"
  ];

  # Do not grant either interactive account sudo by default.
  security.sudo.execWheelOnly = true;
}
