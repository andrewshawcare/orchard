#!/bin/bash
# Source this script so the rest of provisioning sees Homebrew on the first run.
if ! command -v brew >/dev/null; then
  if [[ ! -x /opt/homebrew/bin/brew ]]; then
    installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    /bin/bash -c "$installer"
  fi
  shellenv='eval "$(/opt/homebrew/bin/brew shellenv)"'
  grep -Fqx "$shellenv" "$HOME/.zprofile" 2>/dev/null || printf '\n%s\n' "$shellenv" >> "$HOME/.zprofile"
  eval "$shellenv"
fi
brew analytics off
