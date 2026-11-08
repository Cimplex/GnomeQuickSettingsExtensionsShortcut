#!/usr/bin/env bash
# Syntax checks. Pass --shell to also run the extension in a headless GNOME Shell.
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

for source_file in extension/*.js; do node --check "$source_file"; done
python3 -m json.tool extension/metadata.json >/dev/null
bash -n install.sh uninstall.sh pack.sh tests/shell/*.sh

if [[ "${1:-}" == "--shell" ]]; then
    tests/shell/run.sh
fi
