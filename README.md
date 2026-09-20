# XanaOS

XanaOS est une distribution Linux communautaire et expérimentale basée sur
[CachyOS](https://cachyos.org/) et KDE Plasma. Le projet fournit une surcouche
reproductible qui personnalise l’environnement Live et le système installé :
identité XanaOS, installateur Calamares, Plasma, Limine, Plymouth, SDDM,
Firefox et sélection de logiciels.


## Fonctionnalités

- environnement Live KDE Plasma et installation avec Calamares ;
- identité XanaOS appliquée au Live et aux comptes du système final ;
- fond dynamique XANA avec statistiques KSystemStats ;
- interface du fond dynamique en français ou en anglais selon la locale ;
- thème SDDM `KDE-Story-Blue-SDDM-6` intégré hors ligne ;
- menus Limine et animations Plymouth/LUKS personnalisés ;
- extensions Firefox configurables et contenu sponsorisé désactivé ;
- images, vidéos, configuration Plasma et applications déployées pour chaque
  utilisateur ;
- proposition facultative de télécharger XANA dans le dossier `Documents`,
  puis de l’installer et de le lancer ;
- somme SHA-256 générée automatiquement pour chaque ISO.

## État du projet

XanaOS est en développement. Construisez et testez toujours l’image dans une
machine virtuelle avant de l’utiliser sur une machine physique. Une réussite
de compilation ne garantit pas encore le bon fonctionnement de chaque mode de
démarrage, pilote graphique ou schéma de partitionnement.

## Prérequis de compilation

La construction est prévue pour une machine **x86_64 exécutant Arch Linux ou
CachyOS**. Elle n’est pas prise en charge directement depuis Debian, Ubuntu,
WSL ou macOS.

Prévoyez au minimum :

- 25 Gio d’espace disque disponible ;
- 8 Gio de mémoire recommandés ;
- une connexion Internet stable ;
- un compte autorisé à utiliser `sudo`.

Installez les outils nécessaires :

```bash
sudo pacman -S --needed \
    base-devel archiso mkinitcpio-archiso git curl ripgrep \
    squashfs-tools grub libarchive zstd unzip
```

Le script de build vérifie également ses dépendances et propose d’installer
automatiquement les paquets manquants.

## Construire son ISO

### 1. Récupérer le projet

```bash
git clone https://git.joycraft.fr/The_booth/XanaOS.git
cd XanaOS
```

### 2. Vérifier les sources locales

```bash
make check
```

Cette commande contrôle notamment les scripts, les ressources, les paquets,
les animations Plymouth, le thème SDDM et le fond dynamique.

### 3. Lancer la compilation

```bash
make build
```

`make build` réalise automatiquement les opérations suivantes :

1. téléchargement ou actualisation du profil officiel CachyOS Live ISO ;
2. application de la marque et des surcouches XanaOS ;
3. téléchargement des extensions Firefox configurées ;
4. construction de l’environnement Live avec `mkarchiso` ;
5. copie de l’ISO dans `out/` et création de sa somme SHA-256.

La compilation peut prendre plusieurs minutes. Le résultat porte un nom tel
que :

```text
out/XanaOS-0.1-dev-20260830-1430-x86_64.iso
out/XanaOS-0.1-dev-20260830-1430-x86_64.iso.sha256
```

La sortie complète de la dernière compilation est également conservée dans
`build.log`. Si Pacman détecte un paquet corrompu, une signature invalide ou
une désynchronisation temporaire d'un miroir, le script supprime uniquement
le fichier de cache explicitement signalé comme corrompu et effectue une
seconde tentative. Les contrôles de signatures restent activés.

Si `sudo` n'a pas encore été déverrouillé dans le terminal, vous pouvez saisir
le mot de passe avant le build puis lancer la commande :

```bash
sudo -v
make build
```

### 4. Vérifier l’image

```bash
sha256sum --check out/XanaOS-*.iso.sha256
```

S’il existe plusieurs ISO dans `out/`, indiquez le fichier `.sha256` exact au
lieu d’utiliser le joker.

## Tester dans une machine virtuelle

La méthode recommandée est QEMU/KVM avec Virt-Manager :

```bash
sudo pacman -S --needed qemu-desktop libvirt virt-manager edk2-ovmf
sudo systemctl enable --now libvirtd.service
```

Créez ensuite une VM avec au moins :

- 4 processeurs virtuels ;
- 8 Gio de mémoire ;
- un disque virtuel de 50 Gio ;
- l’ISO XanaOS comme lecteur CD-ROM.

Testez séparément le démarrage BIOS/MBR et UEFI/GPT. Après l’installation,
retirez l’ISO du lecteur virtuel avant de redémarrer.

## Commandes disponibles

| Commande | Description |
|---|---|
| `make help` | Affiche les commandes disponibles |
| `make check` | Vérifie la structure et les ressources locales |
| `make prepare` | Télécharge CachyOS et prépare le profil sans compiler l’ISO |
| `make build` | Prépare le profil puis construit l’ISO |
| `make clean` | Supprime `upstream/`, `out/` et `work/` |
| `make release …` | Publie une ISO testée dans une Release Gitea |

> [!WARNING]
> `make clean` supprime les ISO locales présentes dans `out/`. Copiez ailleurs
> toute image que vous souhaitez conserver.

## Personnaliser XanaOS

| Emplacement | Utilisation |
|---|---|
| [`config/packages.extra`](config/packages.extra) | Paquets supplémentaires du Live et du système installé |
| [`config/firefox-extensions.conf`](config/firefox-extensions.conf) | Extensions Firefox intégrées |
| [`overlays/airootfs/`](overlays/airootfs/) | Fichiers copiés dans le Live et le système cible |
| [`assets/`](assets/) | Logos, thèmes, médias, animations et configurations |
| [`wallpaper/`](wallpaper/) | Paquet du fond dynamique Plasma |
| [`scripts/prepare.sh`](scripts/prepare.sh) | Préparation et assemblage du profil CachyOS |
| [`scripts/check.sh`](scripts/check.sh) | Contrôles exécutés par `make check` |
| [`docs/GESTION_DES_FICHIERS.md`](docs/GESTION_DES_FICHIERS.md) | Parcours complet des fichiers, paquets et scripts d’installation |

Pour ajouter une extension Firefox publiée sur Mozilla Add-ons, utilisez le
format suivant dans `config/firefox-extensions.conf` :

```text
identifiant@extension|slug-amo|normal_installed|navbar
```

`normal_installed` laisse l’utilisateur désactiver l’extension. N’utilisez
`force_installed` que lorsqu’elle doit rester imposée.

## Fonctionnement de l’installation

Calamares installe le système puis exécute `xanaos-target-setup`. Ce script
applique XanaOS aux comptes humains déjà créés. `xanaos-firstboot` configure de
la même manière les utilisateurs ajoutés ultérieurement.

À la première ouverture de Plasma sur le système installé, l’utilisateur peut
télécharger le projet [XANA](https://git.joycraft.fr/The_booth/XANA) dans son
dossier `Documents`. Le téléchargement et le lancement sont deux choix séparés :
il est possible de refuser, de conserver seulement les sources, ou d’installer
les dépendances puis de lancer XANA. Le choix peut être rouvert avec :

```bash
xanaos-xana-setup
```

La même action est disponible dans le menu des applications sous le nom
**Installer ou lancer XANA**.

Un guide utilisateur est installé dans `/usr/share/doc/xanaos/README.md` et un
lien `Guide XanaOS.md` est placé dans le dossier `Documents` de chaque compte.
L’architecture détaillée destinée aux personnes qui construisent l’ISO est
décrite dans [docs/GESTION_DES_FICHIERS.md](docs/GESTION_DES_FICHIERS.md).

Le post-installateur configure notamment Limine, Plymouth/LUKS, SDDM, CUPS,
libvirt, les Flatpaks et certaines ressources téléchargées. Son journal est :

```text
/var/log/xanaos-postinstall.log
```

En cas d’échec réseau après l’installation, relancez-le avec :

```bash
sudo xanaos-online-setup
```

Le journal de l’installateur Live est enregistré dans :

```text
/home/liveuser/xanaos-install.log
```

## Nettoyer et reconstruire

Pour repartir d’un clone CachyOS et d’un répertoire de sortie propres :

```bash
make clean
make check
make build
```

Les sources XanaOS, `assets/`, `wallpaper/`, `config/` et `overlays/` ne sont
pas supprimés par `make clean`.

## Publier une Release Gitea

Les ISO et leurs sommes sont ignorées par Git. Après avoir testé l’image et
publié les sources correspondantes sur `origin/main` :

```bash
make release \
    VERSION=v1.0.0 \
    ISO=out/XanaOS-0.1-dev-20260830-1430-x86_64.iso \
    CHANNEL=stable
```

Utilisez `CHANNEL=prerelease` pour une image de test. Le script exige un jeton
Gitea déjà enregistré dans le gestionnaire d’identifiants Git, vérifie le
SHA-256 et refuse la publication si la révision locale diffère de
`origin/main`.

## Licence et crédits

Les contributions originales XanaOS sont distribuées selon les conditions de
[COPYING](COPYING). Les logiciels, thèmes, extensions, polices et médias
tiers conservent leurs licences respectives.

Consultez impérativement :

- [THIRD_PARTY_CREDITS.md](THIRD_PARTY_CREDITS.md) pour les auteurs, liens et
  licences des composants tiers ;
- [assets/media/PROVENANCE.md](assets/media/PROVENANCE.md) pour l’état des
  images et vidéos ;
- [assets/sddm/KDE-Story-Blue-SDDM-6/SOURCE.md](assets/sddm/KDE-Story-Blue-SDDM-6/SOURCE.md)
  pour la provenance exacte du thème SDDM.

La licence AGPL-3.0 de `COPYING` concerne uniquement les créations originales
XanaOS. Elle ne remplace pas les licences GPL, LGPL, MIT, MPL ou les conditions
propres aux ressources tierces.
