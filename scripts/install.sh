#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/build.sh
if pgrep -x QuickPad >/dev/null; then
  echo 'Quit QuickPad before installing an update.' >&2; exit 1
fi
ditto dist/QuickPad.app /Applications/QuickPad.app
open /Applications/QuickPad.app
