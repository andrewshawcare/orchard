#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

source brew/install.sh
brew bundle install --no-upgrade --file=Brewfile

export PATH="$HOME/.local/bin:$PATH"
for script in dock finder keyboard mouse trackpad security-and-privacy claude-code; do
  "./$script/install.sh"
done

./test.sh
