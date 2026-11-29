#!/bin/bash
# Construit l'ISO Live XanaOS avec live-build. Nécessite Debian 13 (ou une
# Debian/Ubuntu récente avec live-build >= 20250505) et sudo.
#
#   scripts/build-iso.sh            ISO amd64 (PC x86 64 bits)
#   ARCH=arm64 scripts/build-iso.sh ISO arm64 (UEFI) ; sur un PC amd64, la
#                                   construction passe par qemu-user (lente,
#                                   compter 1 à 3 h)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
WORK="$ROOT/build/live"
OUT="$ROOT/out"
ARCH="${ARCH:-amd64}"
case "$ARCH" in amd64|arm64) ;; *) echo "ARCH inconnue : $ARCH (amd64 ou arm64)" >&2; exit 2 ;; esac

missing=()
for tool in lb debootstrap xorriso mksquashfs iconv dpkg-deb; do
	command -v "$tool" >/dev/null || missing+=("$tool")
done
if [ "${#missing[@]}" -gt 0 ]; then
	echo "Outils manquants : ${missing[*]}" >&2
	echo "sudo apt install live-build debootstrap xorriso squashfs-tools" >&2
	exit 1
fi
if [ "$ARCH" != "$(dpkg --print-architecture)" ]; then
	if [ ! -x /usr/bin/qemu-aarch64-static ] || [ ! -e /proc/sys/fs/binfmt_misc/qemu-aarch64 ]; then
		echo "Construction $ARCH sur $(dpkg --print-architecture) : qemu-user nécessaire." >&2
		echo "sudo apt install qemu-user-static" >&2
		exit 1
	fi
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
XANAOS_ARCH="$ARCH" lb config
sudo lb build

stamp="$(date +%Y%m%d-%H%M)"
iso="$OUT/XanaOS-${VERSION//\~/-}-${stamp}-${ARCH}.iso"
sudo mv "xanaos-${ARCH}.hybrid.iso" "$iso"
sudo chown "$(id -u):$(id -g)" "$iso"
(cd "$OUT" && sha256sum "$(basename "$iso")" > "$(basename "$iso").sha256")
echo
echo "ISO : $iso"
