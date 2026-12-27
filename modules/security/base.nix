{ ... }:

{
  networking.firewall = {
    enable = true;
    allowPing = false;
  };

  security.sudo.execWheelOnly = true;

  boot.kernel.sysctl = {
    "kernel.dmesg_restrict" = 1;
    "kernel.kptr_restrict" = 2;
    "kernel.yama.ptrace_scope" = 1;
  };

  # Do not disable unprivileged user namespaces: rootless Podman needs them.
}
