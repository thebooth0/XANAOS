#!/usr/bin/env bash
set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

[[ "$(uname -m)" == x86_64 ]] || { printf '%s\n' 'XanaOS cible uniquement x86_64.' >&2; exit 1; }
command -v pacman >/dev/null || { printf '%s\n' 'Le build doit être lancé depuis Arch Linux ou CachyOS.' >&2; exit 1; }

required_packages=(archiso mkinitcpio-archiso git squashfs-tools grub libarchive zstd unzip)
missing_packages=()
for package in "${required_packages[@]}"; do
    pacman -Q "$package" >/dev/null 2>&1 || missing_packages+=("$package")
done
if ((${#missing_packages[@]})); then
    sudo pacman -S --needed "${missing_packages[@]}"
fi
"$project_root/scripts/prepare.sh"

cd "$project_root/upstream"
build_log="$project_root/build.log"
: > "$build_log"
build_attempt=1
while :; do
    printf '\n===== Tentative de build %d =====\n' "$build_attempt" | tee -a "$build_log"
    if sudo ./buildiso.sh -p desktop -v -w 2>&1 | tee -a "$build_log"; then
        break
    else
        build_status="${PIPESTATUS[0]}"
    fi

    # Les miroirs synchronisent séparément leurs bases, paquets et signatures.
    # Une fenêtre de désynchronisation ou un ancien fichier du cache peut faire
    # échouer pacman une première fois. Supprimer uniquement le paquet que
    # pacman a explicitement déclaré corrompu, puis réessayer une seule fois.
    if ((build_attempt == 1)) && grep -Eiq \
        'failed retrieving file|signature .* (is )?invalid|invalid or corrupted package|signature .* invalide|paquet invalide ou corrompu' \
        "$build_log"; then
        while IFS= read -r bad_package; do
            resolved_package="$(realpath -m -- "$bad_package")"
            case "$resolved_package" in
                /var/cache/pacman/pkg/*.pkg.tar.*)
                    printf 'Suppression du paquet corrompu du cache : %s\n' \
                        "$resolved_package" | tee -a "$build_log"
                    sudo rm -f -- "$resolved_package" "${resolved_package}.sig"
                    ;;
            esac
        done < <(sed -n \
            's|^:: File \(/var/cache/pacman/pkg/[^ ]*\.pkg\.tar\.[^ ]*\) is corrupted .*|\1|p' \
            "$build_log")

        printf '%s\n' \
            'Pacman a rencontré un miroir ou un cache incohérent ; nouvelle tentative unique…' \
            | tee -a "$build_log"
        build_attempt=2
        continue
    fi

    printf 'Échec du build. Journal complet : %s\n' "$build_log" >&2
    exit "$build_status"
done
install -d "$project_root/out"
build_stamp="$(date +%Y%m%d-%H%M)"
while IFS= read -r -d '' iso; do
    output_iso="$project_root/out/XanaOS-0.1-dev-${build_stamp}-x86_64.iso"
    cp -f "$iso" "$output_iso"
    sha256sum "$output_iso" > "$output_iso.sha256"
done < <(find out -type f -name '*.iso' -print0)
printf 'ISO XanaOS disponible dans %s/out/.\n' "$project_root"
