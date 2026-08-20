#!/usr/bin/env bash
set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
for directory in "$project_root/upstream" "$project_root/out" "$project_root/work"; do
    [[ -d "$directory" ]] && rm -rf -- "$directory"
done
printf '%s\n' 'Fichiers de build XanaOS supprimés. Les sources et ressources restent intactes.'
