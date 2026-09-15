#!/usr/bin/env bash
set -Eeuo pipefail

overlay='/root/xanaos-overlay'
[[ -d "$overlay" ]] || { printf '%s\n' 'Surcouche XanaOS absente.' >&2; exit 1; }

# Cette phase est exécutée par ArchISO après pacstrap. Elle peut donc remplacer
# sans conflit les fichiers fournis par cachyos-hello dans l'image Live.
cp -a -- "$overlay/." /
chmod 0755 \
    /usr/local/bin/xanaos-firstboot \
    /usr/local/bin/xanaos-xana-setup \
    /usr/local/bin/xanaos-user-setup \
    /usr/local/bin/xanaos-target-setup \
    /usr/local/bin/xanaos-installer \
    /usr/local/bin/xanaos-calamares \
    /usr/local/bin/xanaos-welcome \
    /usr/local/sbin/xanaos-online-setup
install -Dm644 /root/xanaos-target-overlay.tar.zst \
    /usr/share/xanaos/target-overlay.tar.zst

# ArchISO a déjà copié /etc/skel vers /home/liveuser avant cette étape.
# Rejouer uniquement les entrées d'autostart afin de masquer CachyOS Hello et
# d'afficher l'accueil XanaOS dans la session Live actuelle.
install -d -m 0755 /home/liveuser/.config/autostart
cp -a /etc/skel/.config/autostart/. /home/liveuser/.config/autostart/
chown -R 1000:1000 /home/liveuser/.config

# Appliquer la marque XanaOS et les choix de chargeur compatibles.
bash /usr/local/lib/xanaos/configure-calamares

# Ne jamais réinstaller uniquement Calamares après un simple `pacman -Sy` : une
# transition de bibliothèque (Boost 1.91 vers 1.92) rendrait le Live incohérent.
# Utiliser le paquet figé dans l'ISO, puis réappliquer la configuration XanaOS.
sed -i \
    -e 's|^[[:space:]]*sudo pacman -Sy --noconfirm cachyos-calamares-next$|    sudo bash /usr/local/lib/xanaos/configure-calamares|' \
    -e 's|exec pkexec-wrapper calamares -D6|exec pkexec-wrapper /usr/local/bin/xanaos-calamares -D6|' \
    /usr/local/bin/calamares-online.sh
sed -i 's|/home/liveuser/cachy-install.log|/home/liveuser/xanaos-install.log|g' \
    /usr/local/bin/calamares-online.sh
if grep -Fq 'pacman -Sy --noconfirm cachyos-calamares-next' \
    /usr/local/bin/calamares-online.sh || \
   ! grep -Fq 'configure-calamares' /usr/local/bin/calamares-online.sh || \
   ! grep -Fq 'pkexec-wrapper /usr/local/bin/xanaos-calamares' \
    /usr/local/bin/calamares-online.sh; then
    printf '%s\n' 'Le wrapper Calamares a changé : correctif XanaOS non injecté.' >&2
    exit 1
fi

# Accès de secours visible, même si l'autostart est désactivé par l'utilisateur.
install -d -m 0755 /home/liveuser/Desktop
install -m 0755 /usr/share/applications/xanaos-installer.desktop \
    '/home/liveuser/Desktop/Installer XanaOS.desktop'
chown -R 1000:1000 /home/liveuser/Desktop

rm -rf -- /root/xanaos-overlay
rm -f /root/xanaos-target-overlay.tar.zst
