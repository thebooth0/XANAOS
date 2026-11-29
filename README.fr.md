<p align="center">
  <img src="docs/images/banner.webp" alt="XanaOS — le supercalculateur de XANA" width="100%">
</p>

<h1 align="center">XanaOS</h1>

<p align="center">
  <b>Une distribution Linux Debian 13 avec KDE Plasma, réglée pour le jeu, avec une âme Code Lyoko.</b><br>
  <a href="https://xanaos.org">Site web</a> ·
  <a href="docs/README.md">Documentation</a> ·
  <a href="https://git.xanaos.org/The_booth/XanaOS/issues">Tickets</a> ·
  <a href="README.md">English</a>
</p>

<p align="center">
  <img src="docs/images/demo.webp" alt="Déverrouillage du disque chiffré sur l’écran « CODE », puis le bureau XanaOS" width="720">
</p>

XanaOS est une distribution Linux communautaire et expérimentale basée sur
**Debian 13 « trixie »** et KDE Plasma. Elle combine la stabilité de Debian
avec des réglages de latence et de performance inspirés de CachyOS, et sépare
l’usage quotidien en deux bureaux : **Travail** et **Jeu**.

> **État :** en développement (0.2.0~dev2). Essayez-la dans une machine
> virtuelle avant de l’utiliser sur un vrai poste. Depuis la 0.2, XanaOS n’est
> plus basée sur CachyOS/Arch Linux ; la 0.1 reste dans l’historique Git
> (commit `c6316f2` et précédents).

## Captures d’écran

<table>
  <tr>
    <td width="50%"><img src="docs/images/desktop.webp" alt="Bureau avec le fond dynamique « XANA Supercalculateur »"></td>
    <td width="50%"><img src="docs/images/unlock.webp" alt="Écran « CODE » du disque chiffré"></td>
  </tr>
  <tr>
    <td align="center"><sub>Fond dynamique « XANA Supercalculateur » (statistiques en direct)</sub></td>
    <td align="center"><sub>Chiffrement du disque : écran de démarrage Code Lyoko LUKS</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/installer.webp" alt="Installateur XanaOS"></td>
    <td width="50%"><img src="docs/images/installer-games.webp" alt="Choix des logiciels de jeu dans l’installateur"></td>
  </tr>
  <tr>
    <td align="center"><sub>Installateur Calamares</sub></td>
    <td align="center"><sub>Logiciels de jeu choisis pendant l’installation</sub></td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/images/games.webp" alt="Fenêtre Jeux XanaOS"></td>
    <td width="50%"><img src="docs/images/login.webp" alt="Écran de connexion"></td>
  </tr>
  <tr>
    <td align="center"><sub>Jeux XanaOS : couche jeu et mode jeu</sub></td>
    <td align="center"><sub>Écran de connexion (KDE-Story-Blue)</sub></td>
  </tr>
</table>

Captures réalisées dans une machine virtuelle sous XanaOS 0.2 (Debian 13).
D’autres dans la [documentation](docs/README.md).

## Fonctionnalités

| | |
|---|---|
| 🖥️ **Bureau** | KDE Plasma (Wayland), session Live, installateur Calamares, Firefox ESR sans contenu sponsorisé |
| 🎮 **Jeu** | Deux activités Plasma et un **mode jeu** (profil performance, pause facultative d’applications, automatique avec GameMode) ; Steam, Heroic, Lutris, ProtonPlus (Proton-CachyOS, GE-Proton), MangoHud, Gamescope en Flatpak ; pilote NVIDIA adapté au GPU ; disque `/games` dédié |
| ⚙️ **Réglages** | zram zstd, écriture différée, ordonnanceur d’E/S, `preempt=full`, `vm.max_map_count`, audio faible latence — documentés et réversibles ([TUNING.md](packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md)) |
| 🔒 **Sécurité** | Chiffrement LUKS2 avec TRIM, ext4 ou Btrfs, GRUB compatible Secure Boot (shim Debian signé), entrée de secours |
| 🔄 **Mises à jour** | Dépôt APT signé : les correctifs `xanaos-*` arrivent par Discover ou `apt full-upgrade`, sans réinstaller |
| 🛠️ **Infrastructure** | Podman, Ansible, libvirt/QEMU, virt-manager en option ; Docker CE, OpenTofu et kubectl à la demande |
| 🤖 **XANA** | Assistant vocal local [XANA](https://git.joycraft.fr/The_booth/XANA), proposé à la première connexion |
| 🕵️ **Vie privée** | Statistiques anonymes **désactivées tant qu’un administrateur ne les a pas autorisées** |
| 🧩 **ARM** | ISO arm64 expérimentale (UEFI uniquement) |

## Démarrage rapide

1. Procurez-vous l’ISO : aucune image n’est encore publique, construisez-la
   avec `make iso` (voir [Construire](#construire)) ; les versions seront
   publiées sur <https://xanaos.org>. Vérifiez-la avec
   `sha256sum -c XanaOS-*-amd64.iso.sha256`.
2. Écrivez-la sur une clé USB (8 Go ou plus) avec le graveur d’images de votre
   distribution, balenaEtcher ou Rufus — ou démarrez-la dans une VM
   (4 processeurs, 8 Gio, 50 Gio).
3. Démarrez la session Live, puis lancez **Installer XanaOS**.

Configuration : processeur 64 bits, 2 Gio de mémoire (8 Gio conseillés),
30 Gio de disque, BIOS ou UEFI. Pas à pas : [Installation](docs/installation.md).

## Documentation

| Utiliser XanaOS | Contribuer |
|---|---|
| [Installation](docs/installation.md) | [Développement : dépôt, construction, tests, publication](docs/developpement.md) |
| [Premiers pas : bureaux, mode jeu, commandes](docs/premiers-pas.md) | [Liste de tests](TESTS.md) |
| [Jeux : lanceurs, Proton, NVIDIA, `/games`](docs/jeux.md) | [Déploiement du site](site/DEPLOIEMENT.md) |
| [Mises à jour](docs/mises-a-jour.md) | [Réglages système](packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md) |
| [Dépannage](docs/depannage.md) · [Vie privée](docs/vie-privee.md) | |

### Commandes courantes

| Commande | Usage |
|---|---|
| `xanaos-mode game` / `work` / `toggle` | Mode jeu, retour au bureau Travail, bascule |
| `xanaos-games` | Interface de la couche jeu |
| `sudo xanaos-gaming-setup list` | Logiciels de jeu disponibles et installés |
| `sudo xanaos-gpu-setup --install` | Pilote graphique recommandé |
| `xanaos-diag` | État réel des réglages XanaOS |
| `xanaos-telemetry preview` | Données exactes qui seraient envoyées (rien par défaut) |

## Construire

Sur Debian 13 (amd64) avec `sudo` :

```bash
sudo apt install live-build debootstrap xorriso squashfs-tools \
    dosfstools mtools git git-lfs shellcheck gitleaks
git clone https://git.xanaos.org/The_booth/XanaOS.git && cd XanaOS
git lfs install && git lfs pull
make iso          # ou : make packages, make iso-arm64, make check, make test
```

Détails, tests en VM et publication : [docs/developpement.md](docs/developpement.md).

## Contribuer

Le dépôt principal est <https://git.xanaos.org/The_booth/XanaOS> ;
[GitHub](https://github.com/thebooth0/XANAOS) est un miroir en lecture seule.
Les messages de commit sont en anglais (`desktop: add XanaOS logo to new
panels`) ; les tickets et discussions en français sont les bienvenus. Lancez
`make hooks` une fois : le serveur refuse les envois contenant des fichiers ou
données personnels.

## Licence

XanaOS est distribuée sous licence AGPL-3.0-or-later (voir
[`COPYING`](COPYING)). Les composants tiers gardent leur propre licence : voir
[`THIRD_PARTY_CREDITS.md`](THIRD_PARTY_CREDITS.md).

Projet de fan inspiré de Code Lyoko, sans lien avec les ayants droit de la
série.
