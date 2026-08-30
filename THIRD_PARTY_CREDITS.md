# Crédits et licences des composants tiers

Ce document recense les principaux logiciels, thèmes, extensions et ressources
utilisés ou téléchargés par XanaOS. Chaque élément reste soumis à la licence de
son auteur. La licence XanaOS ne remplace aucune licence tierce.

> [!CAUTION]
> La police Gunship et plusieurs médias/animations ne disposent pas encore
> d’une preuve de redistribution suffisante. Une ISO publique ne devrait pas
> contenir ces éléments tant qu’ils n’ont pas été régularisés ou remplacés.

## Légende de l’audit

| Statut | Signification |
|---|---|
| **Documenté** | Source et licence identifiées |
| **À confirmer** | Source partielle ou texte de licence manquant |
| **Bloquant** | Autorisation de redistribution non démontrée |

## Base du système

| Composant | Projet/auteur | Source | Licence ou statut |
|---|---|---|---|
| Profil de construction ISO | CachyOS | [CachyOS Live ISO](https://github.com/CachyOS/CachyOS-Live-ISO) | GPL-3.0 ; licence conservée dans le clone amont |
| Base et paquets système | Arch Linux et CachyOS | [Paquets Arch Linux](https://archlinux.org/packages/) · [Paquets CachyOS](https://packages.cachyos.org/) | Licence propre à chaque paquet ; textes installés dans `/usr/share/licenses/` |
| Bureau Plasma et Frameworks | KDE Community | [KDE Plasma](https://kde.org/plasma-desktop/) | GPL/LGPL selon les composants |
| Gestionnaire de connexion | SDDM | [Dépôt SDDM](https://github.com/sddm/sddm) | GPL-2.0-or-later |
| Installateur | Calamares et CachyOS | [Dépôt Calamares](https://github.com/calamares/calamares) | GPL-3.0-or-later et licences propres aux modules |
| Bibliothèques de compatibilité Calamares | Boost / Arch Linux | [boost-libs](https://archlinux.org/packages/extra/x86_64/boost-libs/) | Boost Software License 1.0 ; détails dans [`assets/compat/calamares-boost-1.91/README.md`](assets/compat/calamares-boost-1.91/README.md) |

La liste des paquets explicitement ajoutés par XanaOS se trouve dans
[`config/packages.extra`](config/packages.extra). Ces paquets ne deviennent pas
des créations XanaOS et conservent leurs licences respectives.

## Thème SDDM KDE-Story-Blue

| Élément | Auteur | Source | Révision | Licence |
|---|---|---|---|---|
| `KDE-Story-Blue-SDDM-6` | l4k1 / L4ki | [KDE-Story-Blue Plasma Themes](https://github.com/L4ki/KDE-Story-Blue-Plasma-Themes) | `9eb08da7f73677eb2094290c8b7324cfddd780d1` | GPL-3.0-or-later ; certains fichiers QML KDE sont LGPL-2.0-or-later |

## Firefox et ses extensions

Les archives XPI sont récupérées depuis Mozilla Add-ons pendant la préparation
du build, sans modification, puis intégrées à l’ISO.

| Composant | Auteur/projet | Source officielle | Licence |
|---|---|---|---|
| Firefox | Mozilla | [Mozilla Firefox](https://www.mozilla.org/firefox/) | MPL-2.0 et licences tierces incluses |
| uBlock Origin | Raymond Hill et contributeurs | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/ublock-origin/) | GPL-3.0-only |
| KeePassXC-Browser | KeePassXC Team | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/keepassxc-browser/) | GPL-3.0-only |
| Privacy Badger | Electronic Frontier Foundation | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/privacy-badger17/) | GPL-3.0-only |
| To Google Translate | Juan Escobar | [Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/to-google-translate/) | MPL-2.0 |

La liste technique utilisée par le build se trouve dans
[`config/firefox-extensions.conf`](config/firefox-extensions.conf).

## Logiciels et ressources récupérés après installation

Ces éléments sont téléchargés par `xanaos-online-setup`. Ils ne sont pas
relicenciés par XanaOS et peuvent évoluer indépendamment de l’ISO.

| Élément | Source officielle | Licence ou statut |
|---|---|---|
| Smart Video Wallpaper Reborn 2.13.0 | [Dépôt GitHub](https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn) | GPL-2.0 et crédits du dépôt amont |
| SecLists | [Dépôt GitHub](https://github.com/danielmiessler/SecLists) | MIT |
| PolyMC 7.0 AppImage | [Release 7.0](https://github.com/PolyMC/PolyMC/releases/tag/7.0) | Code GPL-3.0-only ; logo CC BY-SA 4.0 |
| Nexterm Connector 1.2.1-BETA | [Dépôt GitHub](https://github.com/gnmyt/Nexterm) | Licence fournie par le projet amont — **à confirmer** |
| Ledger Live Desktop 4.4.0 | [Ledger Live](https://www.ledger.com/ledger-live) | Conditions et licences fournies par Ledger |
| Krita 5.3.3 AppImage | [Krita](https://krita.org/) | GPL-3.0-only et licences tierces incluses |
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
CachyOS, KDE, Mozilla, des auteurs des composants cités ou des ayants droit de
*Code Lyoko*.

## Portée de la licence XanaOS

[`LICENSE.md`](LICENSE.md) s’applique uniquement aux contributions originales
XanaOS pour lesquelles le projet détient les droits nécessaires. Elle ne peut
pas modifier les permissions accordées par une licence GPL, LGPL, MIT, MPL,
Boost ou par les conditions d’un autre titulaire de droits.

Dernière mise à jour : 30 août 2026.
