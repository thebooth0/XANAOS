#!/bin/bash
# Publie les paquets xanaos-* dans le dépôt APT XanaOS (registre Debian de
# Gitea). Les postes installés les reçoivent ensuite par Discover ou
# « apt full-upgrade ».
#
#   scripts/publish-packages.sh                 paquets nouveaux ou modifiés
#   scripts/publish-packages.sh --dry-run       vérifie sans rien envoyer
#
# Comme dans Debian, chaque paquet a sa version (scripts/bump-package.sh). Le
# dépôt garde toutes les versions ; on n'envoie que les paquets dont la
# version n'y est pas encore. Un paquet déjà publié dont le contenu a changé
# sans changement de version est refusé : sinon les postes ne le
# recevraient jamais.
#
# Identifiants : GITEA_USER / GITEA_TOKEN (jeton avec le droit write:package),
# sinon ceux enregistrés pour Git (git credential).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GITEA="${GITEA_URL:-https://git.xanaos.org}"
OWNER="${GITEA_OWNER:-The_booth}"
DIST=trixie
COMP=main
KEYRING="$ROOT/packages/xanaos-archive-keyring/usr/share/keyrings/xanaos-archive-keyring.asc"

essai=false
for arg in "$@"; do
	case "$arg" in
		--dry-run|--essai) essai=true ;;
		*) echo "Option inconnue : $arg" >&2; exit 2 ;;
	esac
done

"$ROOT/scripts/build-packages.sh" >/dev/null
debs=("$ROOT"/out/packages/xanaos-*_all.deb)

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

# Contenu d'un paquet, sans ce qui change à chaque construction (taille,
# version, changelog et sommes MD5 qui en découlent).
deplier() {
	rm -rf "$2"; mkdir -p "$2/data" "$2/ctl"
	dpkg-deb -x "$1" "$2/data"
	dpkg-deb -e "$1" "$2/ctl"
	rm -f "$2/data/usr/share/doc/"*/changelog.gz
	sed -i '/^Version:/d; /^Installed-Size:/d' "$2/ctl/control"
	sed -i '\#usr/share/doc/[^/]*/changelog.gz$#d' "$2/ctl/md5sums"
}

envoi=()
refus=0
for deb in "${debs[@]}"; do
	nom="$(dpkg-deb -f "$deb" Package)"
	ver="$(dpkg-deb -f "$deb" Version)"
	code="$(curl -s --retry 4 --retry-delay 3 -o "$tmp/publie.deb" -w '%{http_code}' -K "$tmp/curlrc" \
		"$GITEA/api/packages/$OWNER/debian/pool/$DIST/$COMP/${nom}_${ver}_all.deb")"
	case "$code" in
		404)
			# Nouvelle version : elle doit dépasser celle du dépôt.
			dernier="$(curl -fsS -K "$tmp/curlrc" "$GITEA/api/packages/$OWNER/debian/dists/$DIST/$COMP/binary-all/Packages" \
				| awk -v p="$nom" '/^Package:/ {ok = ($2 == p)} ok && /^Version:/ {print $2}' \
				| sort -V | tail -n1)"
			if [ -n "$dernier" ] && ! dpkg --compare-versions "$ver" gt "$dernier"; then
				echo "$nom $ver : inférieure à la version publiée ($dernier)." >&2
				refus=1
				continue
			fi
			echo "  $nom ${dernier:-—} → $ver"
			envoi+=("$deb") ;;
		200)
			deplier "$deb" "$tmp/local"
			deplier "$tmp/publie.deb" "$tmp/publie"
			if ! diff -r --no-dereference -q "$tmp/publie" "$tmp/local" >"$tmp/diff" 2>&1; then
				echo "$nom $ver est déjà publié, mais son contenu a changé :" >&2
				sed "s#$tmp/##g; s/^/    /" "$tmp/diff" | head -n 15 >&2
				echo "  → make bump PKG=$nom MSG=\"Description du changement\"" >&2
				refus=1
				continue
			fi
			echo "  $nom $ver : déjà publié, inchangé" ;;
		*)
			echo "$nom $ver : vérification impossible (HTTP $code)." >&2
			exit 1 ;;
	esac
done
if [ "$refus" -ne 0 ]; then
	echo "Rien n'a été envoyé." >&2
	exit 1
fi
if [ "${#envoi[@]}" -eq 0 ]; then
	echo "Rien à publier : tous les paquets sont déjà dans le dépôt."
	exit 0
fi

echo "Dépôt : $GITEA/api/packages/$OWNER/debian $DIST $COMP"
if [ "$essai" = true ]; then
	echo "Essai : rien n'a été envoyé."
	exit 0
fi

for deb in "${envoi[@]}"; do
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
echo "Publié. Sur un poste : sudo apt update && sudo apt full-upgrade"
