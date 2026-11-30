#!/bin/bash
# Construit les paquets Debian xanaos-* depuis packages/<paquet>/ (arborescence
# du système + DEBIAN/) vers out/packages/. Ne nécessite pas les droits root.
#
# Chaque paquet a sa propre version, comme dans Debian : celle de la première
# entrée de packages/<paquet>/usr/share/doc/<paquet>/changelog (voir
# scripts/bump-package.sh). VERSION est la version du système (ISO, statistiques),
# livrée par xanaos-branding dans /usr/share/xanaos/version.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
STAGE="$ROOT/build/packages"
OUT="$ROOT/out/packages"

# Date reproductible : celle du dernier commit, sinon maintenant.
if [ -z "${SOURCE_DATE_EPOCH:-}" ]; then
	SOURCE_DATE_EPOCH="$(git -C "$ROOT" log -1 --format=%ct 2>/dev/null || date +%s)"
fi
export SOURCE_DATE_EPOCH

for tool in dpkg-deb dpkg-parsechangelog gzip md5sum; do
	command -v "$tool" >/dev/null || { echo "Outil manquant : $tool" >&2; exit 1; }
done

# Fichiers stockés lisibles dans Git mais compressés dans le paquet.
compress_docs=(usr/share/doc/xanaos-tuning/TUNING.md)

mkdir -p "$STAGE" "$OUT"
rm -f "$OUT"/xanaos-*_*.deb

for src in "$ROOT"/packages/xanaos-*/; do
	pkg="$(basename "$src")"
	st="$STAGE/$pkg"
	log="$src/usr/share/doc/$pkg/changelog"
	[ -f "$log" ] || { echo "$pkg : changelog absent ($log)" >&2; exit 1; }
	pkgver="$(dpkg-parsechangelog -l "$log" -S Version)"
	[ "$(dpkg-parsechangelog -l "$log" -S Source)" = "$pkg" ] \
		|| { echo "$pkg : le changelog porte un autre nom de paquet" >&2; exit 1; }
	echo "==> $pkg $pkgver"
	rm -rf "$st"
	mkdir -p "$st"
	cp -a "$src/." "$st/"
	# Caches Python éventuellement laissés par des essais locaux.
	find "$st" -name __pycache__ -type d -prune -exec rm -rf {} +

	gzip -9n "$st/usr/share/doc/$pkg/changelog"
	if [ "$pkg" = xanaos-branding ]; then
		mkdir -p "$st/usr/share/xanaos"
		printf '%s\n' "$VERSION" > "$st/usr/share/xanaos/version"
	fi
	for f in "${compress_docs[@]}"; do
		[ -f "$st/$f" ] && gzip -9n "$st/$f"
	done

	# Git ne conserve que le bit exécutable : normaliser les droits (après la
	# création des fichiers générés, qui suivent sinon l'umask).
	find "$st" -type d -exec chmod 0755 {} +
	find "$st" -type f -perm /111 -exec chmod 0755 {} +
	find "$st" -type f ! -perm /111 -exec chmod 0644 {} +

	# DEBIAN/ : version, taille installée, sommes MD5.
	ctl="$st/DEBIAN/control"
	size="$(cd "$st" && find . -path ./DEBIAN -prune -o \( -type f -o -type l \) -printf '%s\n' \
		| awk '{ s += int(($1 + 1023) / 1024) } END { print s + 0 }')"
	sed -i "/^Package:/a Version: $pkgver" "$ctl"
	sed -i "/^Architecture:/a Installed-Size: $size" "$ctl"
	# Comme dh_md5sums : les conffiles ne figurent pas dans md5sums.
	(cd "$st" && find . -path ./DEBIAN -prune -o -type f -printf '%P\n' | LC_ALL=C sort \
		| { if [ -f DEBIAN/conffiles ]; then grep -vxFf <(sed 's#^/##' DEBIAN/conffiles); else cat; fi; } \
		| tr '\n' '\0' | xargs -0r md5sum) > "$st/DEBIAN/md5sums"
	chmod 0644 "$st"/DEBIAN/{control,md5sums}
	[ -f "$st/DEBIAN/conffiles" ] && chmod 0644 "$st/DEBIAN/conffiles"
	for m in preinst postinst prerm postrm; do
		[ -f "$st/DEBIAN/$m" ] && chmod 0755 "$st/DEBIAN/$m"
	done

	find "$st" -exec touch -h -d "@$SOURCE_DATE_EPOCH" {} +
	dpkg-deb --root-owner-group -Zxz --build "$st" "$OUT/${pkg}_${pkgver}_all.deb" >/dev/null
done

echo
ls -lh "$OUT"
