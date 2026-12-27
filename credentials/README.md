# Credential handling: design and operational boundary

This directory contains policy documentation only. It does **not** implement a credential
broker, decrypt credentials, or issue task-scoped tokens.

Recommended pattern:

1. Keep long-lived source credentials encrypted at rest (for example with sops-nix and an
   age key held outside the development account).
2. Keep decryption authority and provider credentials inaccessible to `user`,
   `development`, containers, and AI agents.
3. Run a narrowly scoped broker under the `vault` identity (or use OpenBao/another dedicated
   secrets service). Authenticate each requesting task and require an explicit policy grant.
4. Exchange provider credentials for short-lived, audience-bound tokens (for example GitHub
   App installation tokens or cloud STS credentials). Prefer read-only scopes by default.
5. Return a token only to the specific task process over a private IPC channel or one-shot
   file descriptor. Never pass it through command-line arguments, environment dumps, shell
   history, container environment files, or a shared mount.
6. Revoke/expire grants promptly and audit identity, scope, and timestamps—not secret values.

A Unix account named `vault` is not itself a secrets manager or a privilege boundary against
root. Do not store plaintext keys in this repository. Do not add `development` or `user` to
the `vault` group. Do not mount `/var/lib/vault` into a container.

The example policy file is a design sketch only. Before using real credentials, deploy and
review an actual broker with authentication, authorization, expiry, revocation, and audit.
