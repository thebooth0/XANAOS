# Provenance

- Projet : KDE-Story-Blue Plasma Themes
- Auteur indiqué par le thème : l4k1 / L4ki
- Source : https://github.com/L4ki/KDE-Story-Blue-Plasma-Themes
- Sous-dossier importé uniquement : `KDE-Story-Blue SDDM Themes/KDE-Story-Blue-SDDM-6`
- Révision importée : `9eb08da7f73677eb2094290c8b7324cfddd780d1`
- Date de la révision : 8 décembre 2025

XanaOS n'importe aucun thème Plasma, GTK, Kvantum, Konsole, Aurorae,
SplashScreen ou fond d'écran de ce dépôt.

Le thème déclare GPL-3.0-or-later dans `metadata.desktop`. Certains fichiers
QML provenant de KDE portent individuellement l'identifiant
`LGPL-2.0-or-later`. Les deux textes de licence sont conservés dans ce dossier.

Modifications XanaOS : empaquetage dans l'ISO, sélection dans la configuration
SDDM et adaptation des boutons d'alimentation à l'API Plasma 6 actuelle. Les
anciennes propriétés `ActionButton.iconSource` et `ActionButton.fontSize` ont
été remplacées par `icon.name` et par la taille native du composant. Les accès
aux modèles clavier et les valeurs facultatives de `theme.conf` ont également
reçu des valeurs de secours pour SDDM 0.21 et Plasma 6. Le moteur de verrouillage
clavier Plasma 5 a été remplacé par `KeyboardIndicator.KeyState`, comme dans le
thème Breeze actuel.

Traductions : le thème appelait `i18nd()` avec l'ancien domaine
`plasma_lookandfeel_org.kde.lookandfeel`, qui ne contient plus ces chaînes
dans Plasma 6.3 (libellés restés en anglais). XanaOS utilise le domaine du
thème Breeze actuel, `plasma-desktop-sddm-theme` (paquet
`plasma-desktop-data`), qui contient les 13 chaînes du thème (vérifié).
