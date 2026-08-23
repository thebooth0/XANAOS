#!/usr/bin/env bash
set -Eeuo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
upstream_dir="$project_root/upstream"
profile_root="$upstream_dir/archiso/airootfs"
source_url='https://github.com/CachyOS/CachyOS-Live-ISO.git'
overlay_dir="$project_root/overlays/airootfs"
extra_packages="$project_root/config/packages.extra"
assets_dir="$project_root/assets"
images_dir="$assets_dir/media/images"
videos_dir="$assets_dir/media/live-wallpapers"
wallpaper_package="$project_root/wallpaper/org.xanaos.supercomputer"
plymouth_archive="$assets_dir/plymouth/code-lyoko-luks-v6.zip"
plymouth_success_frames="$assets_dir/plymouth/animation_success"
plymouth_shutdown_frames="$assets_dir/plymouth/animation_shutdown"
ascii_logo="$assets_dir/fastfetch/XANA_ASCII.txt"
bashrc_additions="$assets_dir/shell/add.bashrc"
wallpaper="$wallpaper_package/contents/images/background.png"
xana_logo="$assets_dir/logo_xana.png"
plasma_assets="$assets_dir/plasma"
calamares_boost_compat="$assets_dir/compat/calamares-boost-1.91"

if ! command -v git >/dev/null; then
    printf '%s\n' 'Erreur : git est requis pour récupérer CachyOS.' >&2
    exit 1
fi

if [[ ! -d "$upstream_dir/.git" ]]; then
    git clone --depth=1 "$source_url" "$upstream_dir"
else
    git -C "$upstream_dir" fetch --depth=1 origin master
    git -C "$upstream_dir" reset --hard origin/master
    git -C "$upstream_dir" clean -ffd archiso
fi

[[ -d "$profile_root" && -x "$upstream_dir/buildiso.sh" ]] || {
    printf '%s\n' 'Erreur : la structure du projet CachyOS a changé.' >&2
    exit 1
}

for required_source in \
    "$images_dir" \
    "$videos_dir" \
    "$wallpaper_package/metadata.json" \
    "$wallpaper_package/contents/ui/main.qml" \
    "$wallpaper_package/contents/images/background.png" \
    "$wallpaper_package/contents/fonts/gunship.ttf" \
    "$calamares_boost_compat/libboost_python314.so.1.91.0" \
    "$calamares_boost_compat/libboost_container.so.1.91.0" \
    "$calamares_boost_compat/libboost_graph.so.1.91.0" \
    "$plymouth_archive" \
    "$plymouth_success_frames" \
    "$plymouth_shutdown_frames" \
    "$ascii_logo" \
    "$bashrc_additions"; do
    [[ -e "$required_source" ]] || {
        printf 'Ressource XanaOS manquante: %s\n' "$required_source" >&2
        exit 1
    }
done
[[ -f "$wallpaper" ]] || {
    printf '%s\n' 'Image de secours du fond dynamique XanaOS absente.' >&2
    exit 1
}

"$project_root/scripts/brand-boot.sh" "$upstream_dir/archiso"

# Le script amont associe trap_exit à EXIT sans vérifier le code de retour.
# Bash exécute donc ce trap même après un build réussi et affiche à tort
# « An unknown error has occurred ». Le trap ERR et les traps de signaux
# continuent de traiter les véritables échecs.
sed -i '/^trap .*trap_exit EXIT.*An unknown error has occurred.* EXIT$/d' \
    "$upstream_dir/buildiso.sh"

# La surcouche ne doit jamais être présente avant pacstrap : certains de ses
# fichiers remplacent ceux des paquets (notamment cachyos-hello). Elle est donc
# conservée dans /root puis appliquée *après* l'installation des paquets.
install -d -m 0755 "$profile_root/root/xanaos-overlay"
cp -a "$overlay_dir/." "$profile_root/root/xanaos-overlay/"
# Compatibilité privée du programme d'installation Live. Ne pas placer ces
# bibliothèques dans /usr/lib : seul Calamares doit charger Boost 1.91.
install -d -m 0755 \
    "$profile_root/root/xanaos-overlay/usr/lib/xanaos/calamares-boost-1.91"
for compat_library in \
    libboost_python314.so.1.91.0 \
    libboost_container.so.1.91.0 \
    libboost_graph.so.1.91.0; do
    install -m 0755 "$calamares_boost_compat/$compat_library" \
        "$profile_root/root/xanaos-overlay/usr/lib/xanaos/calamares-boost-1.91/$compat_library"
done
install -Dm644 "$calamares_boost_compat/LICENSE" \
    "$profile_root/root/xanaos-overlay/usr/share/licenses/xanaos-calamares-boost-compat/LICENSE"
# Installer le paquet Plasma globalement : il sera disponible dans la session
# Live et dans tous les comptes du système installé, sans kpackagetool manuel.
install -d -m 0755 \
    "$profile_root/root/xanaos-overlay/usr/share/plasma/wallpapers"
cp -a "$wallpaper_package" \
    "$profile_root/root/xanaos-overlay/usr/share/plasma/wallpapers/"
find "$profile_root/root/xanaos-overlay/usr/share/plasma/wallpapers/org.xanaos.supercomputer" \
    -type d -exec chmod 0755 {} +
find "$profile_root/root/xanaos-overlay/usr/share/plasma/wallpapers/org.xanaos.supercomputer" \
    -type f -exec chmod 0644 {} +
# L'image de fond du paquet sert aussi de secours si le paquet dynamique est
# absent, et d'illustration statique pour les composants qui l'exigent.
install -Dm644 "$wallpaper" \
    "$profile_root/root/xanaos-overlay/usr/share/wallpapers/XanaOS/default.png"
install -Dm644 "$xana_logo" \
    "$profile_root/root/xanaos-overlay/usr/share/xanaos/logo_xana.png"
for plasma_file in \
    kdeglobals kglobalshortcutsrc krunnerrc kwinrc \
    plasma-org.kde.plasma.desktop-appletsrc; do
    install -Dm644 "$plasma_assets/$plasma_file" \
        "$profile_root/root/xanaos-overlay/usr/share/xanaos/plasma/$plasma_file"
done
for branding_image in icon.png logo.png welcome.png; do
    install -Dm644 "$xana_logo" \
        "$profile_root/root/xanaos-overlay/usr/share/calamares/branding/xanaos/$branding_image"
done
install -Dm644 "$extra_packages" \
    "$profile_root/root/xanaos-overlay/usr/share/xanaos/packages.target"
install -Dm644 "$ascii_logo" \
    "$profile_root/root/xanaos-overlay/usr/share/xanaos/fastfetch/XANA_ASCII.txt"
install -Dm644 "$bashrc_additions" \
    "$profile_root/root/xanaos-overlay/usr/share/xanaos/shell/add.bashrc"

# Calamares installe un nouveau système avec pacstrap : il ne copie pas le
# contenu arbitraire du Live. Construire une archive dédiée qu'il transférera
# puis extraira à la fin de l'installation.
target_stage="$(mktemp -d /tmp/xanaos-target.XXXXXX)"
cleanup_target_stage() {
    rm -rf -- "$target_stage"
}
trap cleanup_target_stage EXIT
cp -a "$profile_root/root/xanaos-overlay/." "$target_stage/"

# Ne pas écraser le nom de machine choisi dans Calamares et exclure les outils
# réservés au média Live.
rm -f \
    "$target_stage/etc/hostname" \
    "$target_stage/etc/skel/.config/autostart/xanaos-welcome.desktop" \
    "$target_stage/usr/local/bin/xanaos-installer" \
    "$target_stage/usr/local/bin/xanaos-calamares" \
    "$target_stage/usr/local/bin/xanaos-welcome" \
    "$target_stage/usr/share/applications/xanaos-installer.desktop" \
    "$target_stage/usr/local/lib/xanaos/configure-calamares"
rm -rf -- "$target_stage/usr/share/calamares"
rm -rf -- "$target_stage/usr/lib/xanaos/calamares-boost-1.91"
rm -rf -- "$target_stage/usr/share/licenses/xanaos-calamares-boost-compat"

install -d -m 0755 \
    "$target_stage/usr/share/xanaos/media/Images" \
    "$target_stage/usr/share/xanaos/media/Live_Wallpaper"
cp -a "$images_dir/." "$target_stage/usr/share/xanaos/media/Images/"
cp -a "$videos_dir/." "$target_stage/usr/share/xanaos/media/Live_Wallpaper/"

plymouth_theme="$target_stage/usr/share/plymouth/themes/code-lyoko-luks"
install -d -m 0755 "$plymouth_theme"
unzip -q -j "$plymouth_archive" \
    'code-lyoko-luks-v6/code-lyoko-luks/*' -d "$plymouth_theme"

# L'archive V6 ne contient que l'interface LUKS. Les séquences complètes sont
# conservées dans assets/plymouth afin de ne plus dépendre d'une ancienne
# installation V4. Le script Plymouth attend des noms non complétés par zéro.
install_plymouth_frames() {
    local source_dir="$1"
    local target_dir="$2"
    local frame_count="$3"
    local frame padded source_file

    install -d -m 0755 "$target_dir"
    for ((frame = 1; frame <= frame_count; frame++)); do
        printf -v padded '%03d' "$frame"
        source_file="$source_dir/frame-$padded.png"
        [[ -f "$source_file" ]] || source_file="$source_dir/frame-$frame.png"
        [[ -f "$source_file" ]] || {
            printf 'Image Plymouth manquante : %s, frame %d\n' \
                "$source_dir" "$frame" >&2
            exit 1
        }
        install -m 0644 "$source_file" "$target_dir/frame-$frame.png"
    done
}

install_plymouth_frames \
    "$plymouth_success_frames" "$plymouth_theme/animation_success" 159
install_plymouth_frames \
    "$plymouth_shutdown_frames" "$plymouth_theme/animation_shutdown" 55

# L'archive est créée par l'utilisateur qui lance le build, mais sera extraite
# en root par Calamares. Normaliser les propriétaires évite d'installer des
# fichiers système avec l'UID du constructeur de l'ISO.
tar --zstd --owner=0 --group=0 --numeric-owner \
    -cf "$profile_root/root/xanaos-target-overlay.tar.zst" \
    -C "$target_stage" .
chmod 0644 "$profile_root/root/xanaos-target-overlay.tar.zst"
cleanup_target_stage
trap - EXIT
install -Dm755 "$project_root/scripts/customize-airootfs.sh" "$profile_root/root/customize_airootfs.sh"

package_list="$upstream_dir/archiso/packages_desktop.x86_64"
[[ -f "$package_list" ]] || package_list="$upstream_dir/archiso/packages.x86_64"
[[ -f "$package_list" ]] || { printf '%s\n' 'Liste de paquets CachyOS introuvable.' >&2; exit 1; }

while IFS= read -r package || [[ -n "$package" ]]; do
    [[ -z "$package" || "$package" == \#* ]] && continue
    grep -Fqx "$package" "$package_list" || printf '%s\n' "$package" >> "$package_list"
done < "$extra_packages"

printf 'Profil CachyOS préparé avec la surcouche XanaOS.\n'
