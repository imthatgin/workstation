# Account model

- `admin`: maintenance account with sudo (`wheel`); use only for system administration.
- `user`: daily COSMIC account; no sudo/wheel, no vault access.
- `development`: separate COSMIC login; owns its rootless Podman storage and workctl state.
- `vault`: non-login system account intended to own credential material or a broker service.

Both interactive accounts are members of `projects`. `/srv/projects` is a deliberately
shared source tree; it is not either account's home directory. Use restrictive per-project
permissions if some repositories should not be shared.

Set passwords interactively after installation (`passwd admin`, `passwd user`, `passwd development`). Keep the `admin` password separate from your daily account.
Do not put password hashes or plaintext passwords in the flake.

## Desktop workflow

Log into COSMIC as `user` for ordinary use and as `development` for GPU/Wayland development.
The latter makes the Wayland and PipeWire sockets belong to the same account that launches
Podman, avoiding cross-user socket permission hacks. Do not chmod desktop sockets or mount
another user's `/run/user/<uid>` wholesale.

The `user` account can read/write `/srv/projects` by design, but cannot read the development
home, rootless container storage, or vault data. It is not a kiosk: it remains a normal
unprivileged desktop account. If you need a truly restricted kiosk, add a separate
application allowlist and polkit policy after defining the exact allowed apps/actions.
