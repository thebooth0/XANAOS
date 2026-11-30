#!/bin/bash
# Vérifications rapides des sources (sans construire).
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0
err() { echo "ERREUR : $*" >&2; fail=1; }

# Syntaxe des scripts shell (sh et bash).
while IFS= read -r -d '' f; do
	first="$(head -n1 "$f" | tr -d '\000')"
	case "$first" in
		'#!/bin/bash'*|'#!/usr/bin/env bash'*) bash -n "$f" || err "syntaxe : $f" ;;
		'#!/bin/sh'*) sh -n "$f" || err "syntaxe : $f" ;;
	esac
done < <(find "$ROOT/packages" "$ROOT/live" "$ROOT/scripts" -type f -size -512k -print0)

# Analyse statique (si ShellCheck est installé).
if command -v shellcheck >/dev/null; then
	grep -rlE '^#!/bin/(ba)?sh' "$ROOT/scripts" "$ROOT/live" \
		"$ROOT"/packages/*/usr/{bin,sbin,libexec} "$ROOT"/packages/*/DEBIAN 2>/dev/null \
		| xargs -r shellcheck -S error || err "shellcheck"
fi

# Paquets : champs obligatoires et conffiles présents.
for d in "$ROOT"/packages/xanaos-*/; do
	pkg="$(basename "$d")"
	ctl="$d/DEBIAN/control"
	[ -f "$ctl" ] || { err "$pkg : DEBIAN/control absent"; continue; }
	for field in Package Maintainer Architecture Description; do
		grep -q "^$field:" "$ctl" || err "$pkg : champ $field absent"
	done
	grep -qx "Package: $pkg" "$ctl" || err "$pkg : nom différent dans control"
	# La version du paquet vient de son changelog (scripts/bump-package.sh).
	log="$d/usr/share/doc/$pkg/changelog"
	if [ ! -f "$log" ]; then
		err "$pkg : changelog absent ($log)"
	elif command -v dpkg-parsechangelog >/dev/null \
		&& [ "$(dpkg-parsechangelog -l "$log" -S Source 2>/dev/null)" != "$pkg" ]; then
		err "$pkg : changelog illisible ou d'un autre paquet"
	fi
	grep -q '@VERSION@' "$ctl" && err "$pkg : @VERSION@ n'est plus remplacé (version propre à chaque paquet)"
	if [ -f "$d/DEBIAN/conffiles" ]; then
		while read -r c; do
			[ -e "$d$c" ] || err "$pkg : conffile absent $c"
		done < "$d/DEBIAN/conffiles"
	fi
done

# Médias : vérifier que Git LFS a bien récupéré les fichiers (et pas des pointeurs).
if grep -rlq --include='*.png' '^version https://git-lfs' "$ROOT/packages" 2>/dev/null; then
	err "des fichiers LFS ne sont que des pointeurs : lancer « git lfs pull »"
fi

# Copies à la racine du dépôt, identiques à celles du paquet xanaos-desktop.
doc="$ROOT/packages/xanaos-desktop/usr/share/doc/xanaos"
cmp -s "$ROOT/COPYING" "$doc/LICENSE.md" || err "COPYING diffère de $doc/LICENSE.md"
cmp -s "$ROOT/THIRD_PARTY_CREDITS.md" "$doc/THIRD_PARTY_CREDITS.md" \
	|| err "THIRD_PARTY_CREDITS.md diffère de $doc/THIRD_PARTY_CREDITS.md"

# Scripts Python (client de statistiques, serveur) : syntaxe.
for f in "$ROOT"/packages/xanaos-telemetry/usr/bin/xanaos-telemetry "$ROOT"/site/stats/*.py "$ROOT"/scripts/*.py; do
	python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read(), sys.argv[1])' "$f" \
		|| err "syntaxe Python : $f"
done
for f in "$ROOT"/packages/*/usr/share/plasma/look-and-feel/*/metadata.json "$ROOT"/site/web/*.json; do
	python3 -c 'import json, sys; json.load(open(sys.argv[1]))' "$f" 2>/dev/null || err "JSON invalide : $f"
done

# Le dépôt APT livré par xanaos-archive-keyring et celui de l'installateur.
grep -q '^Signed-By: /usr/share/keyrings/xanaos-archive-keyring.asc$' \
	"$ROOT/packages/xanaos-archive-keyring/etc/xanaos/repo.sources" \
	|| err "repo.sources : Signed-By incorrect"

[ "$fail" -eq 0 ] && echo "Vérifications OK"
exit "$fail"
