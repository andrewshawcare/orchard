#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export PATH="$HOME/.local/bin:$PATH"
brew bundle check --no-upgrade --file=Brewfile
bats ./*/test.bats
