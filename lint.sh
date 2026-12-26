#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
shellcheck -x ./*.sh ./*/*.sh test/*.bats test/fake-mac
