#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG="$HERE/org.xanaos.supercomputer"
ID="org.xanaos.supercomputer"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Erreur : kpackagetool6 introuvable. Vérifie que Plasma 6 / KPackage est installé."
    exit 1
fi

if kpackagetool6 -t Plasma/Wallpaper -l 2>/dev/null | grep -q "$ID"; then
    echo "Mise à jour du fond d'écran $ID..."
    kpackagetool6 -t Plasma/Wallpaper -u "$PKG"
else
    echo "Installation du fond d'écran $ID..."
    kpackagetool6 -t Plasma/Wallpaper -i "$PKG"
fi

echo
echo "Installation terminée."
echo "Si XANA Supercalculateur n'apparait pas immédiatement :"
echo "  systemctl --user restart plasma-plasmashell.service"
echo
echo "Puis : clic droit Bureau > Configurer le bureau et le fond d'écran > Type : XANA Supercalculateur"
