# Développement

[← Documentation](README.md) · [English](en/development.md)

## Organisation du dépôt

| Emplacement | Contenu |
|---|---|
| [`packages/`](../packages/) | Les paquets Debian `xanaos-*`, chacun sous la forme de l’arborescence installée plus son dossier `DEBIAN/` |
| [`live/`](../live/) | Configuration [live-build](https://salsa.debian.org/live-team/live-build) de l’ISO (`auto/config`, listes de paquets, hooks, menus de démarrage) |
| [`scripts/`](../scripts/) | Construction des paquets et de l’ISO, vérifications, publication |
| [`site/`](../site/) | Pages statiques (`web/`), serveur de statistiques anonymes (`stats/`), déploiement ([`DEPLOIEMENT.md`](../site/DEPLOIEMENT.md)) |
| [`docs/`](.) | Cette documentation et ses captures (`images/`, Git LFS) |
| [`VERSION`](../VERSION) | Version du système (ISO, `/usr/share/xanaos/version`) ; chaque paquet a la sienne |

### Les paquets

| Paquet | Rôle |
|---|---|
| `xanaos-branding` | os-release (dérivation dpkg), Plymouth, SDDM, fond dynamique, nom GRUB |
| `xanaos-desktop` | Réglages Plasma/KWin/KRunner, Firefox ESR, configuration des comptes au premier démarrage, XANA ; les applications sont en *Recommends* |
| `xanaos-gaming` | `xanaos-mode`, `xanaos-games`, `xanaos-gaming-setup`, `xanaos-gpu-setup`, `xanaos-games-disk`, GameMode, Flathub, mises à jour Flatpak |
| `xanaos-tuning` | zram, sysctl, udev, entrées GRUB, `xanaos-diag`, `xanaos-audio-lowlatency` |
| `xanaos-infra` | Outils d’administration et de virtualisation, `xanaos-infra-setup` |
| `xanaos-installer` | Calamares et ses modules XanaOS ; Live uniquement, retiré du système installé |
| `xanaos-archive-keyring` | Dépôt APT XanaOS et sa clé de signature |
| `xanaos-telemetry` | Statistiques anonymes, désactivées par défaut |

Chaque fichier d’un paquet se trouve dans `packages/<paquet>/` au chemin où il
sera installé (par exemple `packages/xanaos-gaming/usr/bin/xanaos-mode`). Le
dossier `DEBIAN/` contient `control` (sans `Version` ni `Installed-Size`,
ajoutés à la construction), `conffiles` et les scripts du mainteneur. La
version du paquet est celle de la première entrée de son changelog,
`packages/<paquet>/usr/share/doc/<paquet>/changelog` (format Debian). Les
sections « Automatically added by dh_… » de ces scripts viennent de debhelper
et sont conservées telles quelles.

## Construire

La construction se fait sur **Debian 13** (machine, VM ou conteneur
privilégié), amd64, avec un compte autorisé à utiliser `sudo`. Prévoir 30 Gio
libres et une connexion stable.

```bash
sudo apt install live-build debootstrap xorriso squashfs-tools \
    dosfstools mtools git git-lfs shellcheck gitleaks
git clone https://git.xanaos.org/The_booth/XanaOS.git
cd XanaOS
git lfs install && git lfs pull
make hooks
```

| Commande | Effet |
|---|---|
| `make check` | Vérifie la syntaxe des scripts et la cohérence des paquets |
| `make packages` | Construit les `.deb` dans `out/packages/` (sans root) |
| `make iso` | Construit les paquets puis l’ISO dans `out/` (demande `sudo`) |
| `make iso-arm64` | Même chose pour l’ISO ARM 64 bits |
| `make clean` | Supprime `build/` et `out/packages/` (les ISO sont conservées) |
| `make test` | Tests du serveur de statistiques |
| `make hooks` | Installe la vérification locale des données personnelles avant chaque `git push` |
| `make check-publication` | Vérifie tout l’historique (ce que reçoivent `git.xanaos.org` et GitHub) |

L’ISO est nommée comme `out/XanaOS-0.2.0-dev2-20261128-2146-amd64.iso`, avec
son fichier `.sha256`.

### ISO ARM 64 bits (expérimentale)

L’ISO arm64 démarre **uniquement en UEFI** : machines virtuelles ARM, serveurs
et cartes UEFI, portables ARM pris en charge par le noyau Debian. Sur un PC
x86, la construction émule le processeur ARM avec qemu-user (compter 1 à
3 heures) :

```bash
sudo apt install qemu-user-static
make iso-arm64
```

Limites : voir [Jeux](jeux.md#sur-arm). Le reste (Plasma, mode jeu, réglages,
infrastructure, mises à jour APT) est identique, car les paquets `xanaos-*` sont
indépendants de l’architecture.

### Tester un paquet sans reconstruire l’ISO

```bash
make packages
sudo apt install ./out/packages/xanaos-gaming_*_all.deb
```

## Tester dans une machine virtuelle

```bash
sudo apt install virt-manager qemu-system-x86 ovmf
scripts/test-vm.sh out/XanaOS-…-amd64.iso   # Live puis installation (UEFI, Secure Boot, TPM 2.0)
scripts/test-vm.sh                          # démarre le système installé
```

Pour une ISO arm64, le script crée une machine ARM « virt » (paquets
`qemu-system-arm qemu-efi-aarch64`), émulée donc lente sur un PC x86. Options utiles : `--bios` (démarrage BIOS), `--no-sb` (UEFI sans
Secure Boot), `--new` (disque vierge). La liste de vérification complète est
dans [`TESTS.md`](../TESTS.md).

## Publier

### Une mise à jour des paquets

Les paquets sont servis par le registre Debian de `git.xanaos.org`, qui garde
toutes les versions publiées. Comme dans Debian, **chaque paquet a sa
propre version** : corriger une application ne demande pas de nouvelle
version de XanaOS.

1. Pour chaque paquet modifié, ajouter une version à son changelog :

   ```bash
   make bump PKG=xanaos-desktop MSG="Ajout de Forcer la fermeture"
   ```

   La version passe de `0.2.0~dev2` à `0.2.0~dev2+1`, puis `+2`… (`V=0.3.0`
   pour en choisir une). Un poste n’installe qu’une version supérieure.
2. `make publish-dry-run` : construit, compare au dépôt, n’envoie rien.
3. `make publish` : vérifie, teste, puis envoie **seulement** les paquets dont
   la version est nouvelle. Un paquet déjà publié dont le contenu a changé
   sans nouvelle version est refusé, avec la commande `make bump` à lancer.
4. Commiter et pousser.

[`VERSION`](../VERSION) est la version du système : elle ne change que pour
une nouvelle ISO (par exemple `0.2.0~dev3`). Elle est livrée par
`xanaos-branding` dans `/usr/share/xanaos/version`, qu’il faut donc publier
de nouveau (`make bump PKG=xanaos-branding …`).

Les identifiants viennent du gestionnaire d’identifiants de Git, ou de
`GITEA_USER`/`GITEA_TOKEN` (jeton avec `write:package`).

### Une ISO

```bash
SITE_SERVEUR=root@xanaos-web make publish-iso ISO=out/XanaOS-….iso
```

Le script envoie l’ISO et son empreinte, puis ajoute la version en tête de
`site/web/releases.json`, à commiter ensuite.

## Contribuer

- Le dépôt principal est `git.xanaos.org` ; GitHub est un miroir en lecture
  seule.
- Messages de commit en anglais, courts et préfixés :
  `desktop: add XanaOS logo to new panels`.
- Le serveur refuse tout envoi contenant des fichiers ou données personnels
  (`scripts/check-publication.py`) ; `make hooks` installe la même vérification
  en local.
- Les médias (`*.png`, `*.webp`, `*.mp4`…) passent par Git LFS : installer
  `git-lfs` avant le premier `git add`.
- Les tickets et discussions en français sont les bienvenus.
