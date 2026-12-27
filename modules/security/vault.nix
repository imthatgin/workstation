{ ... }:

{
  # The vault account is created in modules/accounts/users.nix.
  # No interactive login, SSH login, shared group membership, or plaintext
  # credential files are configured here. A credential broker must be added
  # explicitly before any task can request a secret.
}
