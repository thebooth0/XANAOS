#!/usr/bin/env bash

set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
gitea_url="${GITEA_URL:-https://git.joycraft.fr}"
repo_owner="${GITEA_OWNER:-The_booth}"
repo_name="${GITEA_REPO:-XanaOS}"

usage() {
    printf 'Usage: %s <tag> <iso> [prerelease|stable]\n' "$0" >&2
    exit 2
}

die() {
    printf 'Erreur : %s\n' "$*" >&2
    exit 1
}

[[ $# -ge 2 && $# -le 3 ]] || usage

tag="$1"
iso_path="$2"
release_channel="${3:-prerelease}"

[[ "$tag" =~ ^[A-Za-z0-9._-]+$ ]] || die "tag invalide : $tag"
[[ "$release_channel" == prerelease || "$release_channel" == stable ]] || usage

if [[ "$iso_path" != /* ]]; then
    iso_path="$project_root/$iso_path"
fi

[[ -f "$iso_path" ]] || die "ISO introuvable : $iso_path"
[[ "$iso_path" == *.iso ]] || die "le fichier doit porter l'extension .iso"

checksum_path="${iso_path}.sha256"
[[ -f "$checksum_path" ]] || die "checksum introuvable : $checksum_path"

cd "$project_root"
sha256sum --check "$checksum_path"

git fetch --quiet origin main
local_head="$(git rev-parse HEAD)"
remote_head="$(git rev-parse origin/main)"
[[ "$local_head" == "$remote_head" ]] || die "HEAD doit être publié sur origin/main avant la Release"

credential_query="$(printf 'protocol=https\nhost=git.joycraft.fr\nusername=The_booth\n\n')"
credential_result="$(printf '%s\n' "$credential_query" | GIT_TERMINAL_PROMPT=0 git credential fill)" \
    || die "aucun jeton Gitea disponible dans le gestionnaire d'identifiants"

credential_password=""
while IFS='=' read -r credential_key credential_value; do
    if [[ "$credential_key" == password ]]; then
        credential_password="$credential_value"
    fi
done <<< "$credential_result"
unset credential_query credential_result credential_key credential_value

[[ -n "$credential_password" ]] || die "le gestionnaire d'identifiants n'a pas retourné de jeton"

auth_config="$(mktemp)"
release_response="$(mktemp)"
asset_response="$(mktemp)"

cleanup() {
    : > "$auth_config"
    rm -f -- "$auth_config" "$release_response" "$asset_response"
}
trap cleanup EXIT

chmod 600 "$auth_config"
printf 'header = "Authorization: token %s"\n' "$credential_password" > "$auth_config"
unset credential_password

api_url="$gitea_url/api/v1/repos/$repo_owner/$repo_name"
iso_name="$(basename -- "$iso_path")"
checksum_name="$(basename -- "$checksum_path")"
checksum="$(awk 'NR == 1 { print $1 }' "$checksum_path")"

if [[ "$release_channel" == prerelease ]]; then
    prerelease=true
    release_warning="Cette image est une version de développement destinée aux tests."
else
    prerelease=false
    release_warning="Cette image est publiée comme version stable."
fi

release_name="XanaOS ${tag#v}"
release_body="$(printf '%s\n\n- Architecture : x86_64\n- Image : `%s`\n- SHA-256 : `%s`\n' \
    "$release_warning" "$iso_name" "$checksum")"

release_payload="$(jq -n \
    --arg tag "$tag" \
    --arg name "$release_name" \
    --arg body "$release_body" \
    --argjson prerelease "$prerelease" \
    '{tag_name: $tag, target_commitish: "main", name: $name, body: $body,
      draft: true, prerelease: $prerelease}')"

printf 'Création du brouillon %s...\n' "$tag"
curl --config "$auth_config" --fail-with-body --silent --show-error \
    --request POST \
    --header 'Content-Type: application/json' \
    --data "$release_payload" \
    --output "$release_response" \
    "$api_url/releases"

release_id="$(jq -er '.id' "$release_response")" \
    || die "Gitea n'a pas retourné l'identifiant de la Release"

upload_asset() {
    local asset_path="$1"
    local asset_type="$2"

    printf 'Envoi de %s...\n' "$(basename -- "$asset_path")"
    curl --config "$auth_config" --fail-with-body --show-error --progress-bar \
        --request POST \
        --form "attachment=@${asset_path};type=${asset_type}" \
        --output "$asset_response" \
        "$api_url/releases/$release_id/assets"

    jq -r '"Fichier publié : " + .browser_download_url' "$asset_response"
}

upload_asset "$iso_path" application/octet-stream
upload_asset "$checksum_path" text/plain

publish_payload="$(jq -n --argjson prerelease "$prerelease" \
    '{draft: false, prerelease: $prerelease}')"

printf 'Publication de %s...\n' "$tag"
curl --config "$auth_config" --fail-with-body --silent --show-error \
    --request PATCH \
    --header 'Content-Type: application/json' \
    --data "$publish_payload" \
    --output "$release_response" \
    "$api_url/releases/$release_id"

jq -r '"Release disponible : " + .html_url' "$release_response"
