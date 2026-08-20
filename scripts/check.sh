#!/usr/bin/env bash
set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
assets_dir="$project_root/assets"
required=(
    Makefile README.md config/packages.extra
    scripts/prepare.sh scripts/build.sh scripts/check.sh scripts/clean.sh scripts/brand-boot.sh scripts/customize-airootfs.sh
    overlays/airootfs/etc/hostname overlays/airootfs/etc/xanaos-release
    overlays/airootfs/usr/local/bin/xanaos-firstboot
    overlays/airootfs/usr/local/bin/xanaos-user-setup
    overlays/airootfs/usr/local/bin/xanaos-target-setup
    overlays/airootfs/usr/local/bin/xanaos-welcome
    overlays/airootfs/usr/local/bin/xanaos-installer
    overlays/airootfs/usr/local/sbin/xanaos-online-setup
    overlays/airootfs/usr/share/applications/xanaos-installer.desktop
    overlays/airootfs/usr/local/lib/xanaos/configure-calamares
    assets/logo_xana.png
    assets/plasma/kdeglobals
    assets/plasma/kglobalshortcutsrc
    assets/plasma/krunnerrc
    assets/plasma/kwinrc
    assets/plasma/plasma-org.kde.plasma.desktop-appletsrc
    assets/fastfetch/XANA_ASCII.txt
    assets/shell/add.bashrc
    assets/media/images/hp7aonu41m261_upscale.png
    assets/media/live-wallpapers/solo-leveling.3840x2160.mp4
    assets/plymouth/code-lyoko-luks-v6.zip
    overlays/airootfs/usr/share/xanaos/fastfetch/config.jsonc
    overlays/airootfs/usr/share/xanaos/autostart/cachyos-hello.desktop
    overlays/airootfs/usr/share/xanaos/autostart/xanaos-firstboot.desktop
    overlays/airootfs/usr/share/calamares/branding/xanaos/branding.desc
    overlays/airootfs/usr/share/calamares/branding/xanaos/show.qml
)
for file in "${required[@]}"; do
    [[ -f "$project_root/$file" ]] || { printf 'Fichier manquant : %s\n' "$file" >&2; exit 1; }
done

check_plymouth_frames() {
    local source_dir="$1"
    local frame_count="$2"
    local frame padded

    [[ -d "$source_dir" ]] || {
        printf 'Dossier Plymouth manquant : %s\n' "$source_dir" >&2
        exit 1
    }
    for ((frame = 1; frame <= frame_count; frame++)); do
        printf -v padded '%03d' "$frame"
        if [[ ! -f "$source_dir/frame-$padded.png" && \
              ! -f "$source_dir/frame-$frame.png" ]]; then
            printf 'Image Plymouth manquante : %s, frame %d\n' \
                "$source_dir" "$frame" >&2
            exit 1
        fi
    done
}

check_plymouth_frames "$assets_dir/plymouth/animation_success" 159
check_plymouth_frames "$assets_dir/plymouth/animation_shutdown" 55
bash -n \
    "$project_root"/scripts/*.sh \
    "$project_root"/overlays/airootfs/usr/local/bin/xanaos-* \
    "$project_root"/overlays/airootfs/usr/local/sbin/xanaos-online-setup \
    "$project_root"/overlays/airootfs/usr/local/lib/xanaos/configure-calamares

image_count="$(find "$assets_dir/media/images" -maxdepth 1 -type f | wc -l)"
video_count="$(find "$assets_dir/media/live-wallpapers" -maxdepth 1 -type f | wc -l)"
((image_count > 0)) || { printf '%s\n' 'Aucune image dans assets/media/images.' >&2; exit 1; }
((video_count > 0)) || { printf '%s\n' 'Aucune vidéo dans assets/media/live-wallpapers.' >&2; exit 1; }

for archive_file in \
    code-lyoko-luks-v6/code-lyoko-luks/code-lyoko-luks.plymouth \
    code-lyoko-luks-v6/code-lyoko-luks/code-lyoko-luks.script \
    code-lyoko-luks-v6/code-lyoko-luks/background.png; do
    unzip -Z1 "$assets_dir/plymouth/code-lyoko-luks-v6.zip" | \
        grep -Fqx "$archive_file" || {
            printf 'Fichier Plymouth manquant : %s\n' "$archive_file" >&2
            exit 1
        }
done
unzip -p "$assets_dir/plymouth/code-lyoko-luks-v6.zip" \
    code-lyoko-luks-v6/code-lyoko-luks/code-lyoko-luks.script | \
    grep -Fq 'start_success_animation();' || {
        printf '%s\n' 'Déclencheur Plymouth de démarrage absent.' >&2
        exit 1
    }
unzip -p "$assets_dir/plymouth/code-lyoko-luks-v6.zip" \
    code-lyoko-luks-v6/code-lyoko-luks/code-lyoko-luks.script | \
    grep -Fq 'start_shutdown_animation();' || {
        printf '%s\n' 'Déclencheur Plymouth d’arrêt absent.' >&2
        exit 1
    }

available_packages=''
if command -v pacman >/dev/null 2>&1; then
    available_packages="$(pacman -Slq 2>/dev/null | sort -u)"
fi
while IFS= read -r package || [[ -n "$package" ]]; do
    [[ -z "$package" || "$package" == \#* ]] && continue
    [[ "$package" =~ ^[a-zA-Z0-9@._+:-]+$ ]] || { printf 'Paquet invalide : %s\n' "$package" >&2; exit 1; }
    if [[ -n "$available_packages" ]] && ! grep -Fqx "$package" <<<"$available_packages"; then
        printf 'Paquet introuvable dans les bases locales : %s\n' "$package" >&2
        exit 1
    fi
done < "$project_root/config/packages.extra"

# Les dépendances virtuelles doivent avoir un fournisseur explicite. Sinon
# pacman sélectionne le premier choix pendant mkarchiso ; pour le pilote Vulkan
# 32 bits, cela peut être l'ancien NVIDIA 390xx, incompatible avec nvidia-open.
explicit_providers=(
    tesseract-data-eng
    tesseract-data-fra
    qtractor
    crun
    lib32-nvidia-utils
    lib32-vulkan-intel
    lib32-vulkan-radeon
    lib32-vulkan-nouveau
    lib32-vulkan-swrast
    lib32-vulkan-virtio
)
for package in "${explicit_providers[@]}"; do
    grep -Fqx "$package" "$project_root/config/packages.extra" || {
        printf 'Fournisseur explicite manquant : %s\n' "$package" >&2
        exit 1
    }
done
if grep -Eq '^lib32-nvidia-(390xx|470xx|580xx)-utils$' \
    "$project_root/config/packages.extra"; then
    printf '%s\n' 'Pilote NVIDIA hérité incompatible dans config/packages.extra.' >&2
    exit 1
fi

grep -Fq 'xanaos-target-setup ${USER}' \
    "$project_root/overlays/airootfs/usr/local/lib/xanaos/configure-calamares" || {
    printf '%s\n' 'Branchement Calamares cible absent.' >&2
    exit 1
}
grep -Fq 'config_file.write(f"/+XanaOS' \
    "$project_root/overlays/airootfs/usr/local/lib/xanaos/configure-calamares" || {
    printf '%s\n' 'Correctif Limine XanaOS absent.' >&2
    exit 1
}
grep -Fq '\1 "xanaos"' \
    "$project_root/overlays/airootfs/usr/local/lib/xanaos/configure-calamares" || {
    printf '%s\n' 'Nom d’hôte XanaOS par défaut absent de Calamares.' >&2
    exit 1
}

printf 'Structure XanaOS valide : %s images, %s vidéos, %s paquets, 214 images Plymouth.\n' \
    "$image_count" "$video_count" \
    "$(grep -Ev '^\s*(#|$)' "$project_root/config/packages.extra" | wc -l)"
