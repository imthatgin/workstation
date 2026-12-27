#!/usr/bin/env bash
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dest="${HOME}/.local/bin"
mkdir -p "$dest"
ln -sf "${src}/bin/workctl" "${dest}/workctl"
echo "Installed workctl at ${dest}/workctl"
echo "Ensure ~/.local/bin is on PATH."
