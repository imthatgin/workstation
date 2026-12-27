# NixOS COSMIC + NVIDIA workstation and reusable dev containers

This is a starter configuration, not a hardware-specific drop-in image. It provides:
- NixOS flake with COSMIC, NVIDIA, Steam and rootless Podman
- NVIDIA Container Toolkit CDI
- centrally managed Containerfile templates
- `workctl` CLI (no per-repository Nix files)
- separate `admin`, `user`, `development`, and non-login `vault` identities
- a shared `/srv/projects` tree with separate homes and rootless container stores
- optional Wayland, audio and GPU integration for trusted GUI dev containers
- a restricted container profile for less-trusted code

## Important security model

Podman containers share the host kernel. They are useful for dependency isolation, but are
not a strong boundary against a malicious workload or a compromised kernel/driver. Do not
run untrusted AI agents in the normal development container profile. Use a dedicated VM
with no host desktop sockets, credentials, host mounts or GPU passthrough for that purpose.

Exposing the Wayland socket gives a container meaningful access to the logged-in desktop
session. Only use `--desktop` with software you trust. Do not mount the host session D-Bus
socket. File chooser portals are not wired in this starter because safely proxying the
desktop portal requires a separately configured D-Bus proxy.

NVIDIA CDI gives containers access to the host GPU driver interface. The container image
must contain compatible Vulkan/CUDA user-space components. The host kernel driver remains
on NixOS; do not install a kernel driver inside a container.

## 1. Copy into your NixOS configuration repository

Merge `flake.nix` and `modules/` into your existing configuration. Keep your existing
`hardware-configuration.nix`; do not overwrite it.

Review before activation:
- `hosts/workstation/default.nix`: hostname and hardware imports
- `modules/accounts/users.nix`: account names, groups, and shared project directory
- `modules/hardware/nvidia.nix`: choose the correct driver branch and `open` setting
- `modules/system.nix`: timezone, locale and user details
- `flake.nix`: replace the example hostname if desired

This starter targets `x86_64-linux`. The NVIDIA `open = true` setting is appropriate for
Turing and newer GPUs; older GPUs generally require the proprietary kernel module
(`open = false`). Check your exact GPU and supported driver branch before switching.

## 2. Build and activate NixOS

From the configuration directory:

```bash
sudo nixos-rebuild test --flake .#workstation
# Test login, graphics, networking and audio.
sudo nixos-rebuild switch --flake .#workstation
```

Reboot after enabling/changing NVIDIA driver settings. Verify:

```bash
nvidia-smi
systemctl status nvidia-container-toolkit-cdi-generator.service
sudo test -s /var/run/cdi/nvidia-container-toolkit.json
```

If the CDI file is missing, inspect the service journal and reboot after confirming the
host NVIDIA driver works.

## 3. Accounts and daily workflow

The configuration creates four identities:

- `admin`: the only interactive account in `wheel`; use it for NixOS administration.
- `user`: everyday COSMIC account, deliberately not in `wheel` and not in the `vault` group.
- `development`: separate COSMIC login; rootless Podman storage, workctl state, and dev caches
  belong to this account. It is not in `wheel`.
- `vault`: non-login system account reserved for a future credential broker.

Set initial passwords before the first boot from the NixOS installer environment, after mounting
and installing your system (replace `/mnt` if you used another target):

```bash
sudo nixos-enter --root /mnt -c 'passwd admin'
sudo nixos-enter --root /mnt -c 'passwd user'
sudo nixos-enter --root /mnt -c 'passwd development'
```

If you are adding this module to an existing installation, use an existing administrator
session instead (`sudo passwd admin`, and so on). Keep the `admin` password separate from your
daily account.

Log into COSMIC as `user` for everyday activity. Log out and choose `development` at the
COSMIC greeter when you need GUI applications inside development containers with GPU and
Wayland access. This same-account approach avoids exposing one user's Wayland socket to
another account. `admin` is for maintenance, not daily work.

`/srv/projects` is shared by `user` and `development` through the `projects` group. The two
accounts still have separate home directories, Podman stores, and workctl state. The shared
project tree is writable by both accounts; adjust per-project permissions if that is too broad.

The daily account is an ordinary unprivileged desktop account, not a kiosk or application
allowlist. It has no sudo rights, but it can still run programs available to it and access its
own files and the shared project tree.

## 4. Install the central workctl templates

Copy the `dev-environments/` directory to a stable location, e.g.:

```bash
mkdir -p ~/src
cp -a dev-environments ~/src/
```

Add `~/src/dev-environments/bin` to PATH. The simplest route is:

```bash
export PATH="$HOME/src/dev-environments/bin:$PATH"
```

For a persistent PATH, add that line to your shell configuration.

Build all templates:

```bash
workctl build rust
workctl build node
workctl build python
workctl build gamedev
workctl build blender
```

Create an environment in any existing repository:

```bash
cd ~/projects/my-game
workctl create gamedev
workctl shell --desktop --gpu --audio
```

No files are written into the repository. `workctl` identifies a project by its canonical
absolute path and stores its metadata under `~/.local/share/workctl/`.

Other examples:

```bash
workctl detect
workctl shell --profile rust
workctl run blender --desktop --gpu
workctl list
workctl stop
workctl remove
workctl update
```

`workctl create <profile>` associates the current directory with a profile. `workctl shell`
uses that association unless `--profile` is supplied. `workctl run <profile> <command...>`
runs a one-shot command.

## 5. Desktop / GPU integration

For a trusted GUI development workload, run this from a terminal in the `development` COSMIC session:

```bash
workctl shell --profile gamedev --desktop --gpu --audio
```

The CLI selectively bind-mounts the active Wayland socket and (optionally) PipeWire socket. These sockets belong to the `development` session.
It does not mount the entire XDG runtime directory or session D-Bus. The container needs
the appropriate GUI toolkit libraries and NVIDIA/Vulkan user-space libraries.

Check inside the container:

```bash
echo "$WAYLAND_DISPLAY"
vulkaninfo --summary
nvidia-smi
```

If the host session uses a non-default Wayland socket name, `workctl` reads
`WAYLAND_DISPLAY` and `XDG_RUNTIME_DIR` from the current environment. Run it from a
terminal inside the COSMIC session.

XWayland is not currently wired into the CLI. Wayland-native applications are preferred.
For applications requiring X11, add a separately reviewed XWayland integration rather than
mounting the X11 socket and broad host runtime directories by default.

## 6. Security notes and limitations

- `--security restricted` drops capabilities, enables `no-new-privileges`, uses a read-only
  root filesystem, disables networking and does not expose GPU, Wayland or audio.
- The restricted profile is still a container, not a VM security boundary.
- Normal dev containers have network access because package managers and build systems need it.
- The project directory is writable in normal development mode. For untrusted code, use a
  disposable copy or worktree, not your only copy of important work.
- Do not pass SSH agents, cloud credentials, password stores, browser profiles, host home
  directories, Podman sockets or Docker sockets into containers.
- The CLI uses rootless Podman; never add your user to a privileged container-engine group.
- `--gpu` requests `nvidia.com/gpu=all` via CDI. It is intended for NVIDIA hosts.
- `--desktop` grants access to the Wayland socket. Treat it as a high-trust capability.
- This starter does not configure a VM-based AI agent manager. Add microVM/KVM isolation
  separately; don't treat `workctl --security restricted` as equivalent to a VM.

## 7. Verify

```bash
podman info
podman run --rm docker.io/library/alpine:latest id
podman run --rm --device nvidia.com/gpu=all \
  --security-opt=label=disable docker.io/library/ubuntu:24.04 nvidia-smi
```

If Podman reports SELinux-label issues with CDI, `--security-opt=label=disable` may be
needed for NVIDIA CDI as shown in NVIDIA's documentation. On NixOS, SELinux is not
normally enabled by default.

## 8. Custom templates

Add a directory under `dev-environments/templates/` with a `Containerfile`, then add a
matching TOML profile under `dev-environments/profiles/`. The profile's `image` must match
the image name in `workctl`. Template definitions live centrally; repositories stay clean.


## 9. Vault and task-scoped credentials

The `vault` account and `credentials/policy.example.toml` are scaffolding/documentation only.
There is no credential broker in this starter, and no secrets are provisioned. A Unix account
does not provide dynamic credential delegation by itself. Before using real credentials, deploy
a reviewed broker (for example OpenBao or a narrowly scoped service) that authenticates each
task, enforces default-deny scopes and short expiries, issues provider-native short-lived tokens,
and audits metadata without recording secret values. Keep long-lived credentials encrypted at
rest (for example with sops-nix); never mount vault storage into a dev container or expose
permanent SSH/cloud tokens to an AI agent. See `credentials/README.md`.


## 10. Build the custom installer ISO

The flake also exposes a full workstation installer image. It includes COSMIC,
NVIDIA support, Steam/gaming packages, Podman, development tools, disk utilities,
and a copy of this configuration at `/nixos-config` on the live media. Build it
from an x86_64-linux machine with:

```bash
nix flake lock
nix build .#nixosConfigurations.workstation-iso.config.system.build.isoImage
```

Commit the resulting `flake.lock` to pin nixpkgs. See [`iso/README.md`](iso/README.md) for USB creation, manual partitioning,
installation, and offline-bundling limitations. The ISO does not automatically
partition disks. The generated machine-specific `hardware-configuration.nix`
must be created during installation and retained.
