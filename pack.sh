#!/usr/bin/env bash
# Build a zip that `gnome-extensions install` accepts, in dist/.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
mkdir -p dist
gnome-extensions pack extension --force --out-dir=dist
ls -1 dist/*.shell-extension.zip
