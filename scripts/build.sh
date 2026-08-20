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
sudo ./buildiso.sh -p desktop -v -w
install -d "$project_root/out"
build_stamp="$(date +%Y%m%d-%H%M)"
while IFS= read -r -d '' iso; do
    output_iso="$project_root/out/XanaOS-0.1-dev-${build_stamp}-x86_64.iso"
    cp -f "$iso" "$output_iso"
    sha256sum "$output_iso" > "$output_iso.sha256"
done < <(find out -type f -name '*.iso' -print0)
printf 'ISO XanaOS disponible dans %s/out/.\n' "$project_root"
