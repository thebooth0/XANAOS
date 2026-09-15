#!/usr/bin/env bash
set -Eeuo pipefail

archiso_dir="${1:?Usage: brand-boot.sh <archiso-directory>}"
[[ -d "$archiso_dir/syslinux" && -d "$archiso_dir/grub" ]] || {
    printf '%s\n' 'Répertoire archiso incomplet.' >&2
    exit 1
}

# Ces chaînes sont purement visuelles. Les identifiants de noyau et les dépôts
# restent CachyOS : XanaOS repose sur eux et les modifier casserait le boot.
while IFS= read -r -d '' file; do
    sed -i \
        -e 's/CachyOS default/XanaOS default/g' \
        -e 's/CachyOS Fallback/XanaOS Fallback/g' \
        -e 's/CachyOS LTS Kernel/XanaOS LTS Kernel/g' \
        -e 's/CachyOS install medium/XanaOS install medium/g' \
        -e 's/CachyOS live medium/XanaOS live medium/g' \
        -e 's/CachyOS Legacy Hardware/XanaOS Legacy Hardware/g' \
        -e 's/Welcome to CachyOS/Welcome to XanaOS/g' \
        -e 's/Boot the CachyOS/Boot the XanaOS/g' \
        -e 's/install CachyOS/install XanaOS/g' \
        -e 's/perform system maintenance/perform system maintenance/g' \
        -e 's/MENU TITLE CachyOS/MENU TITLE XanaOS/g' \
        -e 's/menuentry "CachyOS"/menuentry "XanaOS"/g' \
        "$file"
done < <(find "$archiso_dir/syslinux" "$archiso_dir/grub" -type f \( -name '*.cfg' -o -name '*.conf' \) -print0)

sed -i \
    -e 's/^iso_label=.*/iso_label="XANA_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"/' \
    -e 's/^iso_publisher=.*/iso_publisher="XanaOS <https:\/\/xanaos.local>"/' \
    -e 's/^iso_application=.*/iso_application="XanaOS Live\/Install DVD"/' \
    "$archiso_dir/profiledef.sh"

# mkarchiso normalise les fichiers non déclarés en 0644 dans le SquashFS,
# même lorsque leur mode est exécutable dans la surcouche source.
if ! grep -Fq '["/root/xanaos-overlay/usr/local/bin/xanaos-installer"]' "$archiso_dir/profiledef.sh"; then
    sed -i \
        '/\["\/usr\/local\/bin\/pkexec-wrapper"\]/a\  ["/root/xanaos-overlay/usr/local/bin/xanaos-firstboot"]="0:0:755"\n  ["/root/xanaos-overlay/usr/local/bin/xanaos-xana-setup"]="0:0:755"\n  ["/root/xanaos-overlay/usr/local/bin/xanaos-user-setup"]="0:0:755"\n  ["/root/xanaos-overlay/usr/local/bin/xanaos-target-setup"]="0:0:755"\n  ["/root/xanaos-overlay/usr/local/bin/xanaos-installer"]="0:0:755"\n  ["/root/xanaos-overlay/usr/local/bin/xanaos-welcome"]="0:0:755"\n  ["/root/xanaos-overlay/usr/local/sbin/xanaos-online-setup"]="0:0:755"' \
        "$archiso_dir/profiledef.sh"
fi
