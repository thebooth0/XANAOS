# XanaOS

*[English](README.md) · Français*

XanaOS est une distribution Linux communautaire et expérimentale basée sur
**Debian 13 « trixie »** et KDE Plasma. Elle combine la stabilité de Debian
avec des réglages de latence et de performance inspirés de CachyOS, et sépare
l’usage quotidien en deux bureaux : un bureau **Travail** et un bureau **Jeu**.

> Depuis la version 0.2, XanaOS n’est plus basée sur CachyOS/Arch Linux.
> L’ancienne version 0.1 (archiso, Limine) reste disponible dans l’historique
> Git (commit `c6316f2` et précédents).

## Fonctionnalités

- environnement Live KDE Plasma (Wayland) et installation avec Calamares ;
- chiffrement LUKS2 avec TRIM, ext4 par défaut ou Btrfs, GRUB compatible
  Secure Boot (shim Debian signé) ;
- **deux activités Plasma**, « Travail » et « Jeu », et un **mode jeu**
  (`xanaos-mode`) : profil d’énergie « performance », mise en pause facultative
  des applications choisies, bascule automatique quand GameMode lance un jeu ;
- couche jeu isolée et désactivable : Steam, Heroic, Lutris, ProtonPlus
  (Proton-CachyOS, GE-Proton), MangoHud, Gamescope via Flatpak, pilote NVIDIA
  adapté au GPU, disque `/games` dédié ;
- réglages bas niveau documentés et réversibles (zram zstd, écriture différée,
  ordonnanceur d’E/S, `preempt=full`, `vm.max_map_count`, audio faible
  latence) — voir [`TUNING.md`](packages/xanaos-tuning/usr/share/doc/xanaos-tuning/TUNING.md) ;
- identité XanaOS : os-release, Plymouth « Code Lyoko LUKS », thème SDDM
  KDE-Story-Blue, fond dynamique « XANA Supercalculateur » (KSystemStats),
  menus de démarrage du Live ;
- Firefox ESR avec extensions intégrées et contenu sponsorisé désactivé ;
- proposition facultative de télécharger l’assistant
  [XANA](https://git.joycraft.fr/The_booth/XANA) à la première connexion ;
- outils d’infrastructure facultatifs (Podman, Ansible, libvirt/QEMU,
  virt-manager ; Docker CE, OpenTofu et kubectl à la demande).

## Organisation du dépôt

| Emplacement | Contenu |
|---|---|
| [`packages/`](packages/) | Les paquets Debian `xanaos-*`, chacun sous la forme de l’arborescence installée plus son dossier `DEBIAN/` |
| [`live/`](live/) | Configuration [live-build](https://salsa.debian.org/live-team/live-build) de l’ISO (`auto/config`, listes de paquets, hooks, menus de démarrage) |
| [`scripts/`](scripts/) | Construction des paquets et de l’ISO, vérifications, publication |
| [`site/`](site/) | Site `xanaos.org` (`web/`), serveur de statistiques anonymes (`stats/`), déploiement LXC ([`site/DEPLOIEMENT.md`](site/DEPLOIEMENT.md)) |
| [`VERSION`](VERSION) | Version des paquets et de l’ISO |

### Les paquets

| Paquet | Rôle |
|---|---|
| `xanaos-branding` | os-release (dérivation dpkg), Plymouth, SDDM, fond dynamique, nom GRUB |
| `xanaos-desktop` | Réglages Plasma/KWin/KRunner, Firefox ESR, configuration des comptes au premier démarrage, XANA ; les applications sont en *Recommends* |
| `xanaos-gaming` | `xanaos-mode`, `xanaos-games`, `xanaos-gaming-setup`, `xanaos-gpu-setup`, `xanaos-games-disk`, GameMode, Flathub, mises à jour Flatpak |
| `xanaos-tuning` | zram, sysctl, udev, entrées GRUB, `xanaos-diag`, `xanaos-audio-lowlatency` |
| `xanaos-infra` | Outils d’administration et de virtualisation, `xanaos-infra-setup` |
| `xanaos-installer` | Calamares et ses modules XanaOS ; Live uniquement, retiré du système installé |
| `xanaos-archive-keyring` | Dépôt APT XanaOS et sa clé : les postes installés reçoivent les mises à jour `xanaos-*` |
| `xanaos-telemetry` | Statistiques anonymes, **désactivées tant qu’un administrateur ne les a pas autorisées** |

Chaque fichier d’un paquet se trouve dans `packages/<paquet>/` au chemin où il
sera installé (par exemple `packages/xanaos-gaming/usr/bin/xanaos-mode`). Le
dossier `DEBIAN/` contient `control` (sans `Version` ni `Installed-Size`,
ajoutés au build), `conffiles` et les scripts de maintenance. Les sections
« Automatically added by dh_… » de ces scripts proviennent de debhelper et
sont conservées telles quelles.

## Construire

La construction se fait sur **Debian 13** (machine réelle, VM ou conteneur
privilégié), architecture amd64, avec un compte autorisé à utiliser `sudo`.
Prévoyez 30 Gio d’espace libre et une connexion Internet stable.

```bash
sudo apt install live-build debootstrap xorriso squashfs-tools \
    dosfstools mtools git git-lfs shellcheck
git clone https://git.xanaos.org/The_booth/XanaOS.git
cd XanaOS
git lfs install && git lfs pull
```

| Commande | Effet |
|---|---|
| `make check` | Vérifie la syntaxe des scripts et la cohérence des paquets |
| `make packages` | Construit les `.deb` dans `out/packages/` (sans root) |
| `make iso` | Construit les paquets puis l’ISO dans `out/` (demande `sudo`) |
| `make iso-arm64` | Même chose pour l’ISO ARM 64 bits (voir ci-dessous) |
| `make clean` | Supprime `build/` et `out/packages/` (les ISO sont conservées) |
| `make test` | Tests du serveur de statistiques |
| `make hooks` | Installe le contrôle local des données personnelles avant chaque `git push` |
| `make check-publication` | Vérifie tout l’historique (ce que reçoivent `git.xanaos.org` et GitHub) |

Le résultat porte un nom tel que
`out/XanaOS-0.2.0-dev2-20261128-2146-amd64.iso`, accompagné de son fichier
`.sha256`.

### ISO ARM 64 bits (expérimental)

L’ISO arm64 démarre en **UEFI uniquement** (pas de BIOS) : machines virtuelles
ARM, serveurs et cartes UEFI, PC portables ARM pris en charge par le noyau
Debian. Les Raspberry Pi ne démarrent pas une ISO sans micrologiciel UEFI
ajouté.

Sur un PC x86, la construction émule le processeur ARM avec qemu-user
(compter 1 à 3 h) :

```bash
sudo apt install qemu-user-static
make iso-arm64
```

Limites sur ARM : Steam, Heroic, Lutris, Bottles, Discord, Sober et OBS
n’existent qu’en x86_64 sur Flathub et ne sont pas proposés ; pas de pilote
NVIDIA de bureau (Mesa seulement) ; pas d’AppImage x86 dans
`xanaos-online-setup`. Le reste du système (Plasma, mode jeu, réglages,
infrastructure, mises à jour APT) est identique, les paquets `xanaos-*`
étant indépendants de l’architecture.

### Tester un paquet sans reconstruire l’ISO

```bash
make packages
sudo apt install ./out/packages/xanaos-gaming_*_all.deb
```

## Publier une mise à jour

Les paquets sont servis par le registre Debian de `git.xanaos.org` ; les
postes installés les reçoivent par Discover ou `sudo apt upgrade`.

1. Augmenter la version dans [`VERSION`](VERSION) (par exemple
   `0.2.0~dev2` → `0.2.0~dev3`) : un poste n’installe une mise à jour que si
   sa version est plus élevée, et le registre refuse de remplacer une
   version déjà publiée.
2. `make publish-dry-run` : construit et vérifie sans rien envoyer.
3. `make publish` : vérifications, tests, puis envoi de tous les paquets.
4. Commiter et pousser.

Les identifiants utilisés sont ceux enregistrés pour Git, ou
`GITEA_USER`/`GITEA_TOKEN` (jeton avec le droit `write:package`). Les postes
installés depuis l’ISO 0.2.0~dev1 doivent ajouter le dépôt une fois : voir
[`site/web/mises-a-jour.html`](site/web/mises-a-jour.html).

## Tester dans une machine virtuelle

```bash
sudo apt install virt-manager qemu-system-x86 ovmf
```

Créez une VM avec au moins 4 processeurs, 8 Gio de mémoire et 50 Gio de
disque. Testez séparément le démarrage BIOS et UEFI. Retirez l’ISO avant de
redémarrer sur le système installé.

`scripts/test-vm.sh` lance directement une VM de test (UEFI + Secure Boot,
TPM 2.0). Pour une ISO arm64, il crée une machine ARM « virt » (paquets
`qemu-system-arm qemu-efi-aarch64`) ; sur un PC x86 elle est émulée, donc
lente :

```bash
scripts/test-vm.sh out/XanaOS-…-arm64.iso      # Live puis installation
scripts/test-vm.sh --arm64                     # démarre le système installé
```

## Après l’installation

À la première ouverture de Plasma, chaque compte est configuré
(`xanaos-firstboot`) : fond XANA, proposition de XANA, du pilote
NVIDIA recommandé et de la couche jeu, puis une seule question sur les
statistiques anonymes (sans réponse, elles restent désactivées). Le guide utilisateur est installé dans
`/usr/share/doc/xanaos/README.md` et lié dans `Documents/Guide XanaOS.md`.

| Commande | Usage |
|---|---|
| `xanaos-mode game` / `work` / `toggle` | Mode jeu et retour au bureau Travail |
| `xanaos-games` | Interface graphique de la couche jeu |
| `sudo xanaos-gaming-setup list` | Logiciels de jeu disponibles et installés |
| `sudo xanaos-gpu-setup` | Pilote graphique recommandé |
| `xanaos-diag` | État effectif des réglages XanaOS |
| `xanaos-xana-setup` | Télécharger, installer ou lancer XANA |
| `xanaos-telemetry status` / `preview` | État des statistiques anonymes, données exactes qui seraient envoyées |
| `sudo xanaos-telemetry enable` / `disable` | Autoriser l’envoi / l’arrêter et effacer les données envoyées |

## État du projet

XanaOS est en développement (0.2.0~dev2). Testez toujours l’image dans une
machine virtuelle avant de l’utiliser sur une machine physique.

## Contribuer

- Le dépôt principal est `git.xanaos.org` ; [GitHub](https://github.com/thebooth0/XANAOS) en est un miroir.
- Les messages de commit s’écrivent en anglais (`desktop: add XanaOS logo to new panels`).
- Le serveur refuse tout push contenant des fichiers ou données personnelles
  (`scripts/check-publication.py`) ; lancez `make hooks` pour le même contrôle en local.

## Licence

XanaOS est distribué sous licence AGPL-3.0-or-later (voir [`COPYING`](COPYING)).
Les composants tiers conservent leur licence : voir
[`THIRD_PARTY_CREDITS.md`](THIRD_PARTY_CREDITS.md).

Projet de fans inspiré de Code Lyoko, sans affiliation avec les ayants droit
de l’œuvre.
