#!/bin/bash
set -euo pipefail
exec "$(dirname "$0")/provision.sh" --check "$@"
