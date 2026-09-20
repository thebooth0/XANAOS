#!/usr/bin/env bash
set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
assets_dir="$project_root/assets"
required=(
    Makefile README.md COPYING THIRD_PARTY_CREDITS.md docs/GESTION_DES_FICHIERS.md config/packages.extra config/firefox-extensions.conf
    scripts/prepare.sh scripts/build.sh scripts/check.sh scripts/clean.sh scripts/brand-boot.sh scripts/customize-airootfs.sh
    scripts/publish-release.sh
    overlays/airootfs/etc/hostname overlays/airootfs/etc/xanaos-release
    overlays/airootfs/etc/sddm.conf.d/xanaos-theme.conf
    overlays/airootfs/etc/sddm.conf.d/xanaos-virtual-keyboard.conf
    overlays/airootfs/usr/local/bin/xanaos-firstboot
    overlays/airootfs/usr/local/bin/xanaos-xana-setup
    overlays/airootfs/usr/local/bin/xanaos-user-setup
    overlays/airootfs/usr/local/bin/xanaos-target-setup
    overlays/airootfs/usr/local/bin/xanaos-welcome
    overlays/airootfs/usr/local/bin/xanaos-installer
    overlays/airootfs/usr/local/bin/xanaos-calamares
    overlays/airootfs/usr/local/sbin/xanaos-online-setup
    overlays/airootfs/usr/share/applications/xanaos-installer.desktop
    overlays/airootfs/usr/share/doc/xanaos/README.md
    overlays/airootfs/usr/share/xanaos/applications/xanaos-xana-setup.desktop
    overlays/airootfs/usr/local/lib/xanaos/configure-calamares
    assets/logo_xana.png
    assets/plasma/kdeglobals
    assets/plasma/kglobalshortcutsrc
    assets/plasma/krunnerrc
    assets/plasma/kwinrc
    assets/plasma/plasma-org.kde.plasma.desktop-appletsrc
    assets/fastfetch/XANA_ASCII.txt
    assets/shell/add.bashrc
    assets/media/PROVENANCE.md
    assets/sddm/KDE-Story-Blue-SDDM-6/Main.qml
    assets/sddm/KDE-Story-Blue-SDDM-6/background.jpeg
    assets/sddm/KDE-Story-Blue-SDDM-6/metadata.desktop
    assets/sddm/KDE-Story-Blue-SDDM-6/theme.conf
    assets/sddm/KDE-Story-Blue-SDDM-6/SOURCE.md
    assets/sddm/KDE-Story-Blue-SDDM-6/LICENSE.GPL-3.0
    assets/sddm/KDE-Story-Blue-SDDM-6/LICENSE.LGPL-2.0
    assets/compat/calamares-boost-1.91/README.md
    assets/compat/calamares-boost-1.91/LICENSE
    assets/compat/calamares-boost-1.91/libboost_python314.so.1.91.0
    assets/compat/calamares-boost-1.91/libboost_container.so.1.91.0
    assets/compat/calamares-boost-1.91/libboost_graph.so.1.91.0
    assets/media/images/hp7aonu41m261_upscale.png
    assets/media/live-wallpapers/solo-leveling.3840x2160.mp4
    wallpaper/org.xanaos.supercomputer/metadata.json
    wallpaper/org.xanaos.supercomputer/contents/ui/main.qml
    wallpaper/org.xanaos.supercomputer/contents/scripts/network-info
    wallpaper/org.xanaos.supercomputer/contents/images/background.png
    wallpaper/org.xanaos.supercomputer/contents/fonts/gunship.ttf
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

sddm_source="$assets_dir/sddm/KDE-Story-Blue-SDDM-6"
grep -Fqx 'Theme-Id=KDE-Story-Blue-SDDM-6' "$sddm_source/metadata.desktop" || {
    printf '%s\n' 'Identifiant du thème SDDM KDE-Story-Blue invalide.' >&2
    exit 1
}
grep -Fqx 'QtVersion=6' "$sddm_source/metadata.desktop" || {
    printf '%s\n' 'Le thème SDDM importé ne cible pas Qt 6.' >&2
    exit 1
}
grep -Fqx 'Current=KDE-Story-Blue-SDDM-6' \
    "$project_root/overlays/airootfs/etc/sddm.conf.d/xanaos-theme.conf" || {
    printf '%s\n' 'Sélection du thème SDDM KDE-Story-Blue absente.' >&2
    exit 1
}
if rg -q --glob '!check.sh' 'sddm-astronaut-theme|Keyitdev' \
    "$project_root/scripts" "$project_root/overlays"; then
    printf '%s\n' 'Une ancienne référence au thème SDDM Astronaut subsiste.' >&2
    exit 1
fi
if rg -q 'iconSource:|fontSize:\s*parseInt\(config\.fontSize\)\s*\+\s*1|\.showPassword\s*=' \
    "$sddm_source/Main.qml"; then
    printf '%s\n' \
        'Le thème SDDM utilise encore une propriété QML incompatible.' >&2
    exit 1
fi
for icon_name in system-suspend system-reboot system-shutdown system-user-prompt system-user-list; do
    rg -q "icon\\.name:\\s*\"$icon_name\"" "$sddm_source/Main.qml" || {
        printf 'Icône ActionButton SDDM absente : %s\n' "$icon_name" >&2
        exit 1
    }
done
for package in kirigami plasma-workspace qt6-5compat qt6-svg qt6-virtualkeyboard; do
    grep -Fqx "$package" "$project_root/config/packages.extra" || {
        printf 'Dépendance du thème SDDM absente : %s\n' "$package" >&2
        exit 1
    }
done
grep -Fq 'connectedSources: [root.networkInfoCommand]' \
    "$project_root/wallpaper/org.xanaos.supercomputer/contents/ui/main.qml" || {
    printf '%s\n' 'Collecteur réseau absent du wallpaper XanaOS.' >&2
    exit 1
}
for sensor_id in \
    gpu/all/usage gpu/all/usedVram gpu/all/totalVram \
    pressure/cpu/some10Sec os/system/hostname os/system/uptime; do
    grep -Fq "sensorId: \"$sensor_id\"" \
        "$project_root/wallpaper/org.xanaos.supercomputer/contents/ui/main.qml" || {
        printf 'Capteur du wallpaper absent : %s\n' "$sensor_id" >&2
        exit 1
    }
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
    "$project_root/wallpaper/org.xanaos.supercomputer/contents/scripts/network-info" \
    "$project_root"/overlays/airootfs/usr/local/bin/xanaos-* \
    "$project_root"/overlays/airootfs/usr/local/sbin/xanaos-online-setup \
    "$project_root"/overlays/airootfs/usr/local/lib/xanaos/configure-calamares

compat_dir="$assets_dir/compat/calamares-boost-1.91"
expected_compat_checksums='f81cd4d80385c8d27195217f2108f66a7ea915a23088d8ae88af2d63498a59b9  libboost_container.so.1.91.0
271856af7a6a7db41c1aca7f94d2b8fc1a95b54c203f4e936331d255e79248dd  libboost_graph.so.1.91.0
fdc6a2b2f5c9e4f52caaef485dac461e87f81cdfe2a2dac015e0184a7011f77a  libboost_python314.so.1.91.0'
actual_compat_checksums="$(
    cd "$compat_dir"
    sha256sum \
        libboost_container.so.1.91.0 \
        libboost_graph.so.1.91.0 \
        libboost_python314.so.1.91.0
)"
[[ "$actual_compat_checksums" == "$expected_compat_checksums" ]] || {
    printf '%s\n' 'Bibliothèques de compatibilité Calamares altérées.' >&2
    exit 1
}
for library in \
    libboost_python314.so.1.91.0 \
    libboost_container.so.1.91.0 \
    libboost_graph.so.1.91.0; do
    readelf -d "$compat_dir/$library" | grep -Fq "Library soname: [$library]" || {
        printf 'SONAME de compatibilité Calamares invalide : %s\n' "$library" >&2
        exit 1
    }
done
grep -Fq "compat_dir='/usr/lib/xanaos/calamares-boost-1.91'" \
    "$project_root/overlays/airootfs/usr/local/bin/xanaos-calamares" || {
    printf '%s\n' 'Activation de la compatibilité Boost dans Calamares absente.' >&2
    exit 1
}

image_count="$(find "$assets_dir/media/images" -maxdepth 1 -type f | wc -l)"
video_count="$(find "$assets_dir/media/live-wallpapers" -maxdepth 1 -type f | wc -l)"
((image_count > 0)) || { printf '%s\n' 'Aucune image dans assets/media/images.' >&2; exit 1; }
((video_count > 0)) || { printf '%s\n' 'Aucune vidéo dans assets/media/live-wallpapers.' >&2; exit 1; }
while IFS= read -r media_file; do
    media_name="$(basename -- "$media_file")"
    grep -Fqx "$media_name" "$assets_dir/media/PROVENANCE.md" || {
        printf 'Média absent de l’inventaire de provenance : %s\n' \
            "$media_file" >&2
        exit 1
    }
done < <(find "$assets_dir/media/images" "$assets_dir/media/live-wallpapers" \
    -maxdepth 1 -type f | sort)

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

grep -Fqx firefox "$project_root/config/packages.extra" || {
    printf '%s\n' 'Firefox est absent de config/packages.extra.' >&2
    exit 1
}
grep -Fqx kdialog "$project_root/config/packages.extra" || {
    printf '%s\n' 'KDialog est absent de config/packages.extra.' >&2
    exit 1
}
for xana_integration_marker in \
    "repo_url='https://git.joycraft.fr/The_booth/XANA.git'" \
    'xdg-user-dir DOCUMENTS' \
    'git clone --depth=1' \
    'bash ./setup.sh' \
    'bash ./start.sh'; do
    grep -Fq "$xana_integration_marker" \
        "$project_root/overlays/airootfs/usr/local/bin/xanaos-xana-setup" || {
        printf 'Intégration XANA incomplète : %s\n' "$xana_integration_marker" >&2
        exit 1
    }
done
grep -Fq 'xanaos-xana-setup --firstboot' \
    "$project_root/overlays/airootfs/usr/local/bin/xanaos-firstboot" || {
    printf '%s\n' 'Offre XANA absente du premier démarrage.' >&2
    exit 1
}
grep -Fq 'Exec=/usr/local/bin/xanaos-xana-setup' \
    "$project_root/overlays/airootfs/usr/share/xanaos/applications/xanaos-xana-setup.desktop" || {
    printf '%s\n' 'Entrée du menu XANA invalide.' >&2
    exit 1
}

firefox_extension_count=0
while IFS='|' read -r extension_id amo_slug installation_mode default_area extra \
    || [[ -n "${extension_id:-}" ]]; do
    extension_id="${extension_id%$'\r'}"
    [[ -z "$extension_id" || "$extension_id" == \#* ]] && continue
    if [[ -n "${extra:-}" ||
          ! "$extension_id" =~ ^[A-Za-z0-9@._+-]+$ ||
          ! "$amo_slug" =~ ^[A-Za-z0-9._-]+$ ||
          ! "$installation_mode" =~ ^(normal_installed|force_installed)$ ||
          ! "$default_area" =~ ^(navbar|menupanel)$ ]]; then
        printf 'Extension Firefox invalide : %s|%s|%s|%s\n' \
            "$extension_id" "$amo_slug" "$installation_mode" \
            "$default_area" >&2
        exit 1
    fi
    ((firefox_extension_count += 1))
done < "$project_root/config/firefox-extensions.conf"
((firefox_extension_count > 0)) || {
    printf '%s\n' 'Aucune extension Firefox n’est configurée.' >&2
    exit 1
}
grep -Fqx 'uBlock0@raymondhill.net|ublock-origin|normal_installed|navbar' \
    "$project_root/config/firefox-extensions.conf" || {
    printf '%s\n' 'Configuration uBlock Origin absente ou invalide.' >&2
    exit 1
}
grep -Fq 'usr/lib/firefox/distribution/policies.json' \
    "$project_root/scripts/prepare.sh" || {
    printf '%s\n' 'Génération des politiques Firefox absente.' >&2
    exit 1
}
for firefox_home_setting in \
    '"Stories": false' \
    '"SponsoredStories": false' \
    '"Pocket": false' \
    '"SponsoredPocket": false' \
    '"SponsoredTopSites": false'; do
    grep -Fq "$firefox_home_setting" "$project_root/scripts/prepare.sh" || {
        printf 'Réglage Firefox Home manquant : %s\n' \
            "$firefox_home_setting" >&2
        exit 1
    }
done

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

# Éviter les méta-paquets gaming : ils ont déjà référencé des paquets retirés
# de multilib (lib32-mpg123, lib32-giflib, lib32-openal), ce qui bloque à la
# fois mkarchiso et l'installation en ligne de Calamares.
if grep -Eq '^cachyos-gaming-(applications|meta)$' \
    "$project_root/config/packages.extra"; then
    printf '%s\n' 'Méta-paquet CachyOS gaming non robuste dans packages.extra.' >&2
    exit 1
fi
gaming_stack=(
    steam lutris gamescope goverlay lib32-mangohud mangohud
    proton-cachyos-slr umu-launcher protontricks wine-cachyos-opt
    winetricks vulkan-tools wqy-zenhei
)
for package in "${gaming_stack[@]}"; do
    grep -Fqx "$package" "$project_root/config/packages.extra" || {
        printf 'Composant gaming explicite manquant : %s\n' "$package" >&2
        exit 1
    }
done

for package in ksystemstats libksysguard plasma-systemmonitor; do
    grep -Fqx "$package" "$project_root/config/packages.extra" || {
        printf 'Dépendance du fond dynamique absente : %s\n' "$package" >&2
        exit 1
    }
done
grep -Fq '"Id": "org.xanaos.supercomputer"' \
    "$project_root/wallpaper/org.xanaos.supercomputer/metadata.json" || {
    printf '%s\n' 'Identifiant du paquet de fond dynamique invalide.' >&2
    exit 1
}
wallpaper_qml="$project_root/wallpaper/org.xanaos.supercomputer/contents/ui/main.qml"
for translation_marker in \
    'Qt.locale().name' \
    '"fr": {' \
    '"en": {'; do
    grep -Fq "$translation_marker" "$wallpaper_qml" || {
        printf 'Traduction du fond dynamique incomplète : %s\n' \
            "$translation_marker" >&2
        exit 1
    }
done
[[ "$(grep -Fxc 'wallpaperplugin=org.xanaos.supercomputer' \
    "$project_root/assets/plasma/plasma-org.kde.plasma.desktop-appletsrc")" -eq 4 ]] || {
    printf '%s\n' 'Le fond dynamique n’est pas sélectionné sur tous les bureaux Plasma.' >&2
    exit 1
}
grep -Fq "wallpaper_plugin='org.xanaos.supercomputer'" \
    "$project_root/overlays/airootfs/usr/local/bin/xanaos-firstboot" || {
    printf '%s\n' 'Application du fond dynamique au premier démarrage absente.' >&2
    exit 1
}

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
grep -Fq 'default_entry: XanaOS/linux-cachyos' \
    "$project_root/overlays/airootfs/usr/local/lib/xanaos/configure-calamares" || {
    printf '%s\n' 'Sélection Limine du noyau standard absente de Calamares.' >&2
    exit 1
}
grep -Fq 'default_entry: XanaOS/linux-cachyos' \
    "$project_root/overlays/airootfs/usr/local/bin/xanaos-target-setup" || {
    printf '%s\n' 'Sélection Limine du noyau standard absente de la post-installation.' >&2
    exit 1
}
if grep -Fq 'default_entry: XanaOS/linux-cachyos-lts' \
    "$project_root/overlays/airootfs/usr/local/lib/xanaos/configure-calamares" \
    "$project_root/overlays/airootfs/usr/local/bin/xanaos-target-setup"; then
    printf '%s\n' 'Une sélection Limine LTS résiduelle est encore configurée.' >&2
    exit 1
fi
grep -Fq 'TARGET_OS_NAME="XanaOS"' \
    "$project_root/overlays/airootfs/usr/local/lib/xanaos/configure-calamares" || {
    printf '%s\n' 'TARGET_OS_NAME XanaOS absent de la génération Limine.' >&2
    exit 1
}
grep -Fq 'remove_empty_xanaos_limine_entries' \
    "$project_root/overlays/airootfs/usr/local/bin/xanaos-target-setup" || {
    printf '%s\n' 'Nettoyage des entrées Limine XanaOS vides absent.' >&2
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
