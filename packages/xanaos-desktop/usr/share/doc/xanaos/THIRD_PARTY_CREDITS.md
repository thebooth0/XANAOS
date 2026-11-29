# Crédits et licences des composants tiers

Ce document recense les principaux logiciels, thèmes, extensions et ressources
utilisés ou téléchargés par XanaOS. Chaque élément reste soumis à la licence de
son auteur. La licence XanaOS ne remplace aucune licence tierce.

## Base du système

| Composant | Projet/auteur | Source | Licence ou statut |
|---|---|---|---|
| Base et paquets système | Debian | [packages.debian.org](https://packages.debian.org/trixie/) | Licence propre à chaque paquet ; textes dans `/usr/share/doc/*/copyright` |
| Outil de construction ISO | Debian Live (live-build) | [live-build](https://salsa.debian.org/live-team/live-build) | GPL-3.0-or-later |
| Bureau Plasma et Frameworks | KDE Community | [KDE Plasma](https://kde.org/plasma-desktop/) | GPL/LGPL selon les composants |
| Gestionnaire de connexion | SDDM | [Dépôt SDDM](https://github.com/sddm/sddm) | GPL-2.0-or-later |
| Installateur | Calamares | [Dépôt Calamares](https://github.com/calamares/calamares) | GPL-3.0-or-later |
| Configuration Calamares (base) | calamares-settings-debian | [Salsa](https://salsa.debian.org/debian/calamares-settings-debian) | GPL-3.0-or-later ; adaptée dans `packages/xanaos-installer` |
| Chargeur de démarrage | GNU GRUB, shim | [GRUB](https://www.gnu.org/software/grub/) | GPL-3.0-or-later ; `09_xanaos_debian` dérive de `10_linux` |
| Générateur zram | systemd-zram-generator | [Dépôt](https://github.com/systemd/zram-generator) | MIT |
| GameMode | Feral Interactive | [Dépôt](https://github.com/FeralInteractive/gamemode) | BSD-3-Clause |
| power-profiles-daemon | freedesktop.org | [Dépôt](https://gitlab.freedesktop.org/upower/power-profiles-daemon) | GPL-3.0-or-later |

Les dépendances explicites des paquets XanaOS sont déclarées dans
`packages/*/DEBIAN/control`. Ces paquets ne deviennent pas des créations
XanaOS et conservent leurs licences respectives.

## Composants installés à la demande

| Élément | Source officielle | Licence ou statut |
|---|---|---|
| Steam | [Flathub](https://flathub.org/apps/com.valvesoftware.Steam) | Logiciel propriétaire (Valve) |
| ProtonPlus | [Flathub](https://flathub.org/apps/com.vysp3r.ProtonPlus) | GPL-3.0 |
| Proton-CachyOS / GE-Proton | installés par ProtonPlus | BSD-3-Clause (Proton) et licences de Wine (LGPL-2.1) et des composants |
| MangoHud, Gamescope (couches Vulkan) | Flathub / Debian | MIT / BSD-2-Clause |
| Pilote NVIDIA (Turing+) | [Dépôt NVIDIA debian13](https://developer.download.nvidia.com/compute/cuda/repos/debian13/x86_64/) | modules noyau MIT/GPL-2.0, espace utilisateur propriétaire NVIDIA |
| Pilote NVIDIA 550 (Maxwell–Volta) | Debian non-free | Licence NVIDIA |
| Docker CE | [download.docker.com](https://download.docker.com/linux/debian/) | Apache-2.0 |
| OpenTofu | [packages.opentofu.org](https://opentofu.org/docs/intro/install/deb/) | MPL-2.0 |
| kubectl | [pkgs.k8s.io](https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/) | Apache-2.0 |
| Noyau CachyOS (optionnel) | [CachyOS/linux](https://github.com/CachyOS/linux), [linux-cachyos](https://github.com/CachyOS/linux-cachyos), [kernel-patches](https://github.com/CachyOS/kernel-patches) | GPL-2.0 ; script de construction inspiré de [Nitrux/linux-cachyos-deb](https://github.com/Nitrux/linux-cachyos-deb) (BSD-3-Clause, archivé) |
| Image Arch pour Distrobox | [toolbx-images](https://quay.io/repository/toolbx/arch-toolbox) | licences des paquets Arch |
| VS Code, VSCodium, Obsidian, Raspberry Pi Imager | Flathub | Propriétaire (VS Code, Obsidian) / MIT (VSCodium) / Apache-2.0 (Imager) |

## Thème SDDM KDE-Story-Blue

| Élément | Auteur | Source | Révision | Licence |
|---|---|---|---|---|
| `KDE-Story-Blue-SDDM-6` | l4k1 / L4ki | [KDE-Story-Blue Plasma Themes](https://github.com/L4ki/KDE-Story-Blue-Plasma-Themes) | `9eb08da7f73677eb2094290c8b7324cfddd780d1` | GPL-3.0-or-later ; certains fichiers QML KDE sont LGPL-2.0-or-later |

## Firefox et ses extensions

Les archives XPI proviennent de Mozilla Add-ons, sans modification, et sont
intégrées à l’ISO.

| Composant | Auteur/projet | Source officielle | Licence |
|---|---|---|---|
| Firefox | Mozilla | [Mozilla Firefox](https://www.mozilla.org/firefox/) | MPL-2.0 et licences tierces incluses |
| uBlock Origin | Raymond Hill et contributeurs | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/ublock-origin/) | GPL-3.0-only |
| KeePassXC-Browser | KeePassXC Team | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/keepassxc-browser/) | GPL-3.0-only |
| Privacy Badger | Electronic Frontier Foundation | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/privacy-badger17/) | GPL-3.0-only |
| To Google Translate | Juan Escobar | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/to-google-translate/) | MPL-2.0 |

Les archives sont versionnées dans
`packages/xanaos-desktop/usr/share/xanaos/firefox/extensions/` et déclarées
dans `packages/xanaos-desktop/usr/lib/firefox-esr/distribution/policies.json`.

## Logiciels et ressources récupérés après installation

Ces éléments sont téléchargés par `xanaos-online-setup` (ou `xanaos-gaming-setup --extras` pour les Flatpaks de jeu). Ils ne sont pas
relicenciés par XanaOS et peuvent évoluer indépendamment de l’ISO.

| Élément | Source officielle | Licence ou statut |
|---|---|---|
| Smart Video Wallpaper Reborn 2.13.0 (SHA-256 vérifié) | [Dépôt GitHub](https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn) | GPL-2.0 et crédits du dépôt amont |
| SecLists | [Dépôt GitHub](https://github.com/danielmiessler/SecLists) | [MIT License](https://github.com/danielmiessler/SecLists/blob/master/LICENSE) |
| PolyMC | [Release 7.0](https://github.com/PolyMC/PolyMC/releases/tag/7.0) | [GNU General Public License v3.0](https://github.com/PolyMC/PolyMC/blob/develop/LICENSE)|
| Nexterm Connector| [Dépôt GitHub](https://github.com/gnmyt/Nexterm) | [MIT License](https://github.com/gnmyt/Nexterm/blob/main/LICENSE) |
| Ledger Live Desktop | [Ledger Live](https://www.ledger.com/ledger-live) | Conditions et licences fournies par Ledger |
| Krita 5.3.3 | [Krita](https://krita.org/) | [GNU General Public License v3.0 only](https://invent.kde.org/graphics/krita/-/blob/master/COPYING)|
| Flathub | [Flathub](https://flathub.org/) | Dépôt ; chaque application conserve sa licence |
| Discord Flatpak | [Fiche Flathub](https://flathub.org/apps/com.discordapp.Discord) | Logiciel propriétaire |
| PolyMC Flatpak | [Fiche Flathub](https://flathub.org/apps/org.polymc.PolyMC) | GPL-3.0-only ; logo CC BY-SA 4.0 |
| Heroic Games Launcher | [Fiche Flathub](https://flathub.org/apps/com.heroicgameslauncher.hgl) | GPL-3.0 |
| Sober | [Fiche Flathub](https://flathub.org/apps/org.vinegarhq.Sober) | Conditions propres à VinegarHQ et Roblox |

## Autres projets techniques

| Élément | Source | Licence ou remarque |
|---|---|---|
| Fastfetch | [Dépôt GitHub](https://github.com/fastfetch-cli/fastfetch) | MIT |
| Fond dynamique XANA | [`wallpaper/org.xanaos.supercomputer/`](wallpaper/org.xanaos.supercomputer/) | Code QML déclaré GPL-3.0-or-later ; ressources incorporées à contrôler séparément |
| Logo ASCII et configurations Plasma | Projet XanaOS | Adaptations XanaOS sous réserve des ressources tierces incorporées |

## Projet de fans et propriété intellectuelle

XanaOS s’inspire visuellement de *Code Lyoko*. Les noms, personnages, symboles,
images et éléments reconnaissables de cette œuvre ne sont pas placés sous la
licence XanaOS.

XanaOS est un projet de fans non officiel, sans affiliation ni approbation de
Debian, CachyOS, KDE, Mozilla, des auteurs des composants cités ou des ayants droit de
*Code Lyoko*.

## Captures de la documentation

Les images de [`docs/images/`](docs/images/) montrent des composants listés
ci-dessus et gardent leurs licences : `login.webp` est l’aperçu du thème SDDM
KDE-Story-Blue, `unlock.webp` et `demo.webp` montrent le thème Plymouth Code
Lyoko LUKS et le fond dynamique XANA (extraits de la vidéo de présentation du
site), `boot-menu.webp` est le fond du menu de démarrage du Live, `banner.webp`
l’illustration d’accueil de `xanaos.org`.

## Portée de la licence XanaOS

[`COPYING`](COPYING) s’applique uniquement aux contributions originales
XanaOS pour lesquelles le projet détient les droits nécessaires. Elle ne peut
pas modifier les permissions accordées par une licence GPL, LGPL, MIT, MPL,
Boost ou par les conditions d’un autre titulaire de droits.

Dernière mise à jour : 19 novembre 2026.
