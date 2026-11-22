#!/bin/bash
# Supprime les fichiers générés (build/ et paquets). Les ISO de out/ sont conservées.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -d "$ROOT/build/live" ]; then
	(cd "$ROOT/build/live" && sudo lb clean --purge) || true
	sudo rm -rf "$ROOT/build/live"
fi
rm -rf "$ROOT/build" "$ROOT/out/packages"
