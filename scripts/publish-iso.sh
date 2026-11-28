#!/bin/bash
# Publie une ISO sur le conteneur xanaos-web et l'ajoute en tête de
# site/web/releases.json (à commiter ensuite).
#   SITE_SERVEUR=root@xanaos-web scripts/publish-iso.sh out/XanaOS-….iso [notes]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVEUR="${SITE_SERVEUR:?définir SITE_SERVEUR, par exemple root@xanaos-web}"
ISO="${1:?indiquer le chemin du fichier ISO}"
NOTES="${2:-}"
URL_BASE="${SITE_URL:-https://xanaos.org}/iso"
[ -f "$ISO" ] || { echo "ISO introuvable : $ISO" >&2; exit 1; }

# Les fonds d'écran de xanaos-media n'ont pas de licence établie
# (MEDIA_PROVENANCE.md) : pas de diffusion publique d'une ISO qui les contient.
paquets="$(xorriso -osirrox on -indev "$ISO" -extract /live/filesystem.packages /dev/stdout 2>/dev/null || true)"
if grep -q '^xanaos-media[[:space:]]' <<<"$paquets" && [ "${MEDIAS_AUTORISES:-non}" != oui ]; then
	echo "Cette ISO contient xanaos-media, dont la provenance n'est pas établie." >&2
	echo "Publication refusée. Documenter MEDIA_PROVENANCE.md puis relancer avec MEDIAS_AUTORISES=oui." >&2
	exit 1
fi

nom="$(basename "$ISO")"
version="$(sed -E 's/^XanaOS-(.*)-[0-9]{8}-[0-9]{4}-amd64\.iso$/\1/; s/-dev/~dev/' <<<"$nom")"
somme="$(sha256sum "$ISO" | cut -d' ' -f1)"
taille="$(numfmt --to=iec-i --suffix=o --format='%.1f' "$(stat -c %s "$ISO")" | sed -E 's/\./,/; s/([0-9])([A-Za-z])/\1 \2/')"

echo "Envoi de $nom ($taille)…"
rsync -t --partial --progress "$ISO" "$SERVEUR:/srv/xanaos/iso/$nom"
printf '%s  %s\n' "$somme" "$nom" | ssh "$SERVEUR" "cat > '/srv/xanaos/iso/$nom.sha256'"

python3 - "$ROOT/site/web/releases.json" "$version" "$URL_BASE/$nom" "$somme" "$taille" "$NOTES" <<'EOF'
import datetime, json, sys
chemin, version, url, somme, taille, notes = sys.argv[1:]
with open(chemin, encoding="utf-8") as f:
    donnees = json.load(f)
versions = [v for v in donnees.get("versions", []) if v.get("iso") != url]
versions.insert(0, {"version": version, "date": datetime.date.today().isoformat(),
                    "iso": url, "sha256": somme, "taille": taille, "notes": notes})
donnees["versions"] = versions
with open(chemin, "w", encoding="utf-8") as f:
    json.dump(donnees, f, ensure_ascii=False, indent=2)
    f.write("\n")
EOF
"$ROOT/scripts/publish-site.sh"
echo "Pensez à commiter site/web/releases.json."
