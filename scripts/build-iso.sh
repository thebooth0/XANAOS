#!/bin/bash
# Construit l'ISO Live XanaOS avec live-build. Nécessite Debian 13 (ou une
# Debian/Ubuntu récente avec live-build >= 20250505) et sudo.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
WORK="$ROOT/build/live"
OUT="$ROOT/out"

missing=()
for tool in lb debootstrap xorriso mksquashfs iconv dpkg-deb; do
	command -v "$tool" >/dev/null || missing+=("$tool")
done
if [ "${#missing[@]}" -gt 0 ]; then
	echo "Outils manquants : ${missing[*]}" >&2
	echo "sudo apt install live-build debootstrap xorriso squashfs-tools" >&2
	exit 1
fi

"$ROOT/scripts/build-packages.sh"

# Répertoire de travail neuf : live-build écrit à côté de sa configuration.
if [ -d "$WORK" ]; then
	(cd "$WORK" && sudo lb clean --purge) || true
	sudo rm -rf "$WORK"
fi
mkdir -p "$WORK"
cp -a "$ROOT/live/." "$WORK/"
mkdir -p "$WORK/config/packages.chroot"
cp "$OUT"/packages/xanaos-*_all.deb "$WORK/config/packages.chroot/"

cd "$WORK"
lb config
sudo lb build

stamp="$(date +%Y%m%d-%H%M)"
iso="$OUT/XanaOS-${VERSION//\~/-}-${stamp}-amd64.iso"
sudo mv xanaos-amd64.hybrid.iso "$iso"
sudo chown "$(id -u):$(id -g)" "$iso"
(cd "$OUT" && sha256sum "$(basename "$iso")" > "$(basename "$iso").sha256")
echo
echo "ISO : $iso"
