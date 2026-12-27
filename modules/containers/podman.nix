{ pkgs, ... }:

{
  virtualisation.containers.enable = true;

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };

  environment.systemPackages = with pkgs; [
    podman
    podman-compose
    buildah
    skopeo
    dive
  ];

  # Podman storage and containers are per-user. Use it from the `development` login.
  # Never expose the Podman API socket to development containers or add users to
  # a privileged engine group.
}
