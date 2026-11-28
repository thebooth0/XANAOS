#!/bin/bash
# Publie les paquets xanaos-* dans le dépôt APT XanaOS (registre Debian de
# Gitea). Les postes installés les reçoivent ensuite par Discover ou
# « apt upgrade ».
#
#   scripts/publish-packages.sh                 tous les paquets sauf xanaos-media
#   scripts/publish-packages.sh --avec-medias   y compris xanaos-media
#   scripts/publish-packages.sh --essai         vérifie sans rien envoyer
#
# Identifiants : GITEA_USER / GITEA_TOKEN (jeton avec le droit write:package),
# sinon ceux enregistrés pour Git (git credential).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
GITEA="${GITEA_URL:-https://git.joycraft.fr}"
OWNER="${GITEA_OWNER:-The_booth}"
DIST=trixie
COMP=main
KEYRING="$ROOT/packages/xanaos-archive-keyring/usr/share/keyrings/xanaos-archive-keyring.asc"

avec_medias=false
essai=false
for arg in "$@"; do
	case "$arg" in
		--avec-medias) avec_medias=true ;;
		--essai) essai=true ;;
		*) echo "Option inconnue : $arg" >&2; exit 2 ;;
	esac
done

# La provenance des médias n'est pas établie (MEDIA_PROVENANCE.md) : ils ne
# sont pas diffusés par défaut.
if [ "$avec_medias" = true ]; then
	echo "ATTENTION : xanaos-media sera publié. Licence des médias à vérifier (MEDIA_PROVENANCE.md)." >&2
fi

"$ROOT/scripts/build-packages.sh" >/dev/null
debs=()
for deb in "$ROOT"/out/packages/xanaos-*_"$VERSION"_all.deb; do
	case "$(basename "$deb")" in
		xanaos-media_*) [ "$avec_medias" = true ] || continue ;;
	esac
	debs+=("$deb")
done

# La clé livrée aux postes doit être celle qui signe réellement le dépôt.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsS "$GITEA/api/packages/$OWNER/debian/repository.key" -o "$tmp/key.asc"
empreinte() { gpg --homedir "$tmp" --show-keys --with-colons "$1" 2>/dev/null | awk -F: '/^fpr/ {print $10; exit}'; }
if [ "$(empreinte "$tmp/key.asc")" != "$(empreinte "$KEYRING")" ]; then
	echo "La clé du dépôt ($GITEA) ne correspond plus à celle de xanaos-archive-keyring." >&2
	echo "Mettre à jour $KEYRING avant de publier." >&2
	exit 1
fi

# Identifiants, transmis à curl par un fichier privé (jamais en argument).
user="${GITEA_USER:-}"
pass="${GITEA_TOKEN:-}"
if [ -z "$pass" ]; then
	cred="$(printf 'protocol=https\nhost=%s\n\n' "${GITEA#https://}" | GIT_TERMINAL_PROMPT=0 git credential fill 2>/dev/null || true)"
	user="${user:-$(sed -n 's/^username=//p' <<<"$cred")}"
	pass="$(sed -n 's/^password=//p' <<<"$cred")"
fi
if [ -z "$user" ] || [ -z "$pass" ]; then
	echo "Identifiants Gitea introuvables : définir GITEA_USER et GITEA_TOKEN." >&2
	exit 1
fi
umask 077
printf 'user = "%s:%s"\n' "$user" "$pass" > "$tmp/curlrc"

# Refuser une publication partielle : aucune version ne doit déjà exister.
existants=()
for deb in "${debs[@]}"; do
	nom="$(dpkg-deb -f "$deb" Package)"
	code="$(curl -s -o /dev/null -w '%{http_code}' -K "$tmp/curlrc" \
		"$GITEA/api/v1/packages/$OWNER/debian/$nom/$VERSION")"
	[ "$code" = 404 ] || existants+=("$nom $VERSION (HTTP $code)")
done
if [ "${#existants[@]}" -gt 0 ]; then
	echo "Déjà publiés ou vérification impossible :" >&2
	printf '  %s\n' "${existants[@]}" >&2
	echo "Augmenter la version dans VERSION (ex. 0.2.0~dev3) puis relancer." >&2
	exit 1
fi

echo "Dépôt : $GITEA/api/packages/$OWNER/debian $DIST $COMP"
for deb in "${debs[@]}"; do
	echo "  $(basename "$deb")"
done
if [ "$essai" = true ]; then
	echo "Essai : rien n'a été envoyé."
	exit 0
fi

for deb in "${debs[@]}"; do
	printf 'Envoi de %s… ' "$(basename "$deb")"
	code="$(curl -s -o "$tmp/reponse" -w '%{http_code}' -K "$tmp/curlrc" \
		--upload-file "$deb" "$GITEA/api/packages/$OWNER/debian/pool/$DIST/$COMP/upload")"
	if [ "$code" != 201 ]; then
		echo "échec (HTTP $code)"
		cat "$tmp/reponse" >&2
		exit 1
	fi
	echo "ok"
done

echo
echo "Publié. Sur un poste : sudo apt update && sudo apt upgrade"
