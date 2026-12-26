#!/bin/bash
set -euo pipefail

mode=apply
case ${1-} in
  --check|--validate) mode=${1#--}; shift ;;
esac
if (( $# > 1 )) || [[ ${1-} == -* ]]; then
  echo "Usage: $0 [--validate|--check] [profile.json]" >&2
  exit 2
fi

root=$(cd "$(dirname "$0")" && pwd)
file=${1-"$root/profiles/default.json"}
if [[ ! -f "$file" || ! -r "$file" ]]; then
  echo "Cannot read profile: $file" >&2
  exit 2
fi
[[ $file == /* ]] || file=$PWD/$file
cd "$root"
source brew/install.sh

if [[ $mode == apply ]]; then
  if ! command -v node >/dev/null || ! command -v npm >/dev/null; then
    ensure_homebrew
    brew install node
  fi
  npm ci --engine-strict --ignore-scripts --no-audit --no-fund
elif [[ ! -x node_modules/.bin/schema-once ]]; then
  echo 'Run npm ci in Orchard to install SchemaOnce before checking profiles.' >&2
  exit 2
fi

# Keep the validated snapshot even if the file changes during installation.
profile=$(./node_modules/.bin/schema-once profile.schema.json < "$file")
if [[ $mode == validate ]]; then
  echo "Valid profile: $file"
  exit 0
fi

export PATH="$HOME/.local/bin:$PATH"
if [[ $mode == apply ]]; then
  ensure_homebrew
  brew analytics off
  brew bundle install --no-upgrade --file=Brewfile
  ./claude-code/install.sh
fi

brew bundle check --no-upgrade --file=Brewfile
command -v claude >/dev/null || { echo 'Claude Code is missing' >&2; exit 1; }
node preferences.mjs "$mode" <<< "$profile"
