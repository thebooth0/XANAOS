#!/bin/bash
# Envoie site/web/ vers le conteneur xanaos-web (voir site/DEPLOIEMENT.md).
#   SITE_SERVEUR=root@xanaos-web scripts/publish-site.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVEUR="${SITE_SERVEUR:?définir SITE_SERVEUR, par exemple root@xanaos-web}"
DEST="${SITE_DEST:-/srv/xanaos/web/}"

if grep -rlq '^version https://git-lfs' "$ROOT/site/web" 2>/dev/null; then
	echo "Des images ne sont que des pointeurs Git LFS : lancer « git lfs pull »." >&2
	exit 1
fi
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$ROOT/site/web/releases.json"
rsync -rlt --delete --chmod=D755,F644 "$ROOT/site/web/" "$SERVEUR:$DEST"
echo "Site publié sur $SERVEUR:$DEST"
