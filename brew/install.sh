#!/bin/bash
# Run in the caller's shell so brew is available immediately after installation.
ensure_homebrew() {
  if command -v brew >/dev/null; then
    return
  fi
  if [[ ! -x /opt/homebrew/bin/brew ]]; then
    local installer
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    /bin/bash -c "$installer"
  fi
  # shellcheck disable=SC2016  # Store the command for future login shells.
  local setup='eval "$(/opt/homebrew/bin/brew shellenv)"'
  grep -Fqx "$setup" "$HOME/.zprofile" 2>/dev/null || printf '\n%s\n' "$setup" >> "$HOME/.zprofile"
  eval "$setup"
}
