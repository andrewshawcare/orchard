#!/bin/bash
set -euo pipefail

if ! command -v claude >/dev/null; then
  curl -fsSL https://claude.ai/install.sh | bash
  # shellcheck disable=SC2016  # Expand HOME and PATH in the login shell.
  setup='export PATH="$HOME/.local/bin:$PATH"'
  grep -Fqx "$setup" "$HOME/.zshrc" 2>/dev/null || printf '\n%s\n' "$setup" >> "$HOME/.zshrc"
fi
