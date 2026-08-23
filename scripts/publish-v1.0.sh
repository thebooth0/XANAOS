#!/usr/bin/env bash
set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
release_tag='v1.0'

die() {
    printf 'Erreur : %s\n' "$*" >&2
    exit 1
}

usage() {
    printf 'Usage : %s [chemin-vers-iso]\n' "$0" >&2
    exit 2
}

[[ $# -le 1 ]] || usage

for command in git curl jq sha256sum; do
    command -v "$command" >/dev/null 2>&1 || die "commande requise absente : $command"
done

if [[ $# -eq 1 ]]; then
    iso_path="$1"
    [[ "$iso_path" == /* ]] || iso_path="$project_root/$iso_path"
else
    shopt -s nullglob
    iso_candidates=("$project_root"/out/*.iso)
    shopt -u nullglob
    ((${#iso_candidates[@]} > 0)) || die "aucune ISO trouvée dans $project_root/out"

    iso_path="${iso_candidates[0]}"
    for candidate in "${iso_candidates[@]:1}"; do
        [[ "$candidate" -nt "$iso_path" ]] && iso_path="$candidate"
    done
fi

[[ -f "$iso_path" ]] || die "ISO introuvable : $iso_path"
[[ "$iso_path" == *.iso ]] || die "le fichier doit porter l’extension .iso"

cd "$project_root"
[[ -z "$(git status --porcelain)" ]] || \
    die 'des modifications Git ne sont pas encore commitées'

checksum_path="${iso_path}.sha256"
if [[ ! -f "$checksum_path" ]]; then
    printf 'Création du checksum SHA-256...\n'
    (
        cd "$(dirname -- "$iso_path")"
        sha256sum "$(basename -- "$iso_path")" > "$(basename -- "$checksum_path")"
    )
fi

printf '%s\n' \
    'Publication Gitea préparée :' \
    "  Version : $release_tag (stable)" \
    "  ISO     : $iso_path" \
    "  SHA-256 : $checksum_path"

if [[ "${XANAOS_RELEASE_YES:-0}" != 1 ]]; then
    read -r -p 'Publier cette ISO maintenant ? [o/N] ' confirmation
    case "${confirmation,,}" in
        o|oui|y|yes) ;;
        *) printf '%s\n' 'Publication annulée.'; exit 0 ;;
    esac
fi

exec "$project_root/scripts/publish-release.sh" "$release_tag" "$iso_path" stable
