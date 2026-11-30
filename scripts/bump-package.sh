#!/bin/bash
# Nouvelle version d'un paquet xanaos-* : ajoute une entrée en tête de son
# changelog (packages/<paquet>/usr/share/doc/<paquet>/changelog), comme
# « dch » dans Debian. Seul ce paquet changera de version à la publication.
#
#   scripts/bump-package.sh xanaos-desktop "Ajout de Forcer la fermeture"
#   scripts/bump-package.sh xanaos-desktop "…" 0.3.0     (version choisie)
#
# Sans version : 0.2.0~dev2 → 0.2.0~dev2+1 → 0.2.0~dev2+2…
# (toujours supérieure à l'ancienne, et inférieure à 0.2.0~dev3 ou 0.2.0).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pkg="${1:-}"
msg="${2:-}"
new="${3:-}"
if [ -z "$pkg" ] || [ -z "$msg" ]; then
	echo "Usage : $0 PAQUET \"Description du changement\" [VERSION]" >&2
	echo "Paquets : $(cd "$ROOT/packages" && echo xanaos-*)" >&2
	exit 2
fi
pkg="${pkg%/}"; pkg="${pkg##*/}"
log="$ROOT/packages/$pkg/usr/share/doc/$pkg/changelog"
[ -f "$log" ] || { echo "Paquet inconnu ou sans changelog : $pkg" >&2; exit 1; }

old="$(dpkg-parsechangelog -l "$log" -S Version)"
if [ -z "$new" ]; then
	if [[ "$old" =~ ^(.*)\+([0-9]+)$ ]]; then
		new="${BASH_REMATCH[1]}+$((BASH_REMATCH[2] + 1))"
	else
		new="$old+1"
	fi
fi
dpkg --compare-versions "$new" gt "$old" \
	|| { echo "$new n'est pas supérieure à $old." >&2; exit 1; }

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
{
	printf '%s (%s) trixie; urgency=medium\n\n' "$pkg" "$new"
	# Une puce par ligne de description.
	while IFS= read -r ligne; do
		[ -n "$ligne" ] && printf '  * %s\n' "$ligne"
	done <<<"$msg"
	printf '\n -- XanaOS <xanaos@localhost>  %s\n\n' "$(LC_ALL=C date -R)"
	cat "$log"
} > "$tmp"
cat "$tmp" > "$log"
echo "$pkg : $old → $new"
