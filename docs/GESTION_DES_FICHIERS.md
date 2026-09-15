# Gestion des fichiers et des installations de XanaOS

Ce document explique où modifier XanaOS et comment une modification arrive
dans le Live, dans le système installé, puis dans le compte de l’utilisateur.

## Le parcours en une minute

```text
Sources XanaOS
      │
      ▼
scripts/prepare.sh ──► profil ArchISO CachyOS dans upstream/
      │
      ▼
scripts/customize-airootfs.sh ──► environnement Live
      │
      ▼
Calamares ──► installation sur le disque
      │
      ▼
xanaos-target-setup ──► réglages système
      │
      ▼
xanaos-user-setup + xanaos-firstboot ──► réglages personnels
```

`upstream/` et `out/` sont générés. Une correction durable doit être faite dans
`config/`, `assets/`, `wallpaper/`, `overlays/` ou `scripts/`, jamais seulement
dans `upstream/`.

## Les dossiers importants

| Dossier ou fichier | Rôle |
|---|---|
| `config/packages.extra` | Paquets ajoutés au Live et à l’installation finale |
| `config/firefox-extensions.conf` | Extensions et emplacement des boutons Firefox |
| `assets/` | Logos, médias, animations, configuration Plasma et thème SDDM |
| `wallpaper/` | Paquet QML du fond dynamique Plasma |
| `overlays/airootfs/` | Arborescence copiée dans le Live et dans le système final |
| `scripts/prepare.sh` | Assemble les sources XanaOS avec le profil CachyOS |
| `scripts/customize-airootfs.sh` | Termine le système Live après l’installation des paquets |
| `scripts/check.sh` | Vérifie la structure avant compilation |
| `upstream/` | Clone CachyOS préparé automatiquement ; ne pas modifier à la main |
| `out/` | ISO et sommes SHA-256 générées |

## Les quatre types d’installation

### 1. Ajouter un paquet système

Ajoutez son nom, sans numéro de version, dans `config/packages.extra` :

```text
nom-du-paquet
```

`prepare.sh` ajoute ce paquet au Live et à la liste transmise à Calamares. Le
paquet sera donc présent pendant l’essai du Live et après installation.

Utilisez cette méthode pour une application qui doit fonctionner hors ligne dès
le premier démarrage. Chaque paquet augmente la taille de l’ISO.

### 2. Ajouter un fichier système

Reproduisez son chemin final sous `overlays/airootfs/`. Exemple :

```text
overlays/airootfs/etc/mon-logiciel/config.conf
```

devient :

```text
/etc/mon-logiciel/config.conf
```

La surcouche est volontairement appliquée après Pacman afin d’éviter les
conflits de fichiers avec les paquets officiels.

Les outils réservés au Live doivent être ajoutés à la liste de suppression du
système cible dans `scripts/prepare.sh`.

### 3. Ajouter un fichier personnel

N’écrivez jamais directement dans `/home/un-nom`. Le nom du compte final n’est
pas connu pendant la compilation.

Placez le modèle dans `/usr/share/xanaos/` via la surcouche, puis copiez-le ou
liez-le depuis `xanaos-user-setup`. Ce script utilise les dossiers XDG et
fonctionne donc avec `Documents`, `Images` ou `Vidéos`, même lorsque leurs noms
sont traduits.

Les fichiers de configuration Plasma sont, par exemple, conservés dans :

```text
/usr/share/xanaos/plasma/
```

puis installés pour chaque compte dans :

```text
~/.config/
```

### 4. Ajouter un téléchargement facultatif

Un contenu volumineux, personnel ou dépendant du réseau ne doit pas forcément
être inclus dans l’ISO.

- `xanaos-online-setup` gère les téléchargements système exécutés en root ;
- `xanaos-firstboot` gère les choix propres à un utilisateur ;
- un assistant séparé permet de réafficher plus tard une proposition refusée.

XANA utilise cette dernière méthode.

## Comment XANA est géré

Le code de XANA n’est pas embarqué dans l’ISO. Au premier démarrage du système
installé, `xanaos-firstboot` appelle :

```bash
xanaos-xana-setup --firstboot
```

L’utilisateur choisit alors :

1. **Ne pas installer** : aucun dépôt n’est téléchargé ;
2. **Télécharger puis garder seulement** : le dépôt reste dans le dossier
   `Documents/XANA`, sans lancer l’installation lourde ;
3. **Installer et lancer** : une fenêtre Konsole exécute `setup.sh`, puis
   `start.sh` si l’installation réussit.

Le clone utilise toujours cette adresse :

```text
https://git.joycraft.fr/The_booth/XANA.git
```

Le dépôt Git est léger. En revanche, `setup.sh` peut télécharger plusieurs
gigaoctets de modèles et de dépendances. C’est pourquoi cette étape n’est jamais
lancée sans confirmation.

Après un refus, l’utilisateur peut changer d’avis avec :

```bash
xanaos-xana-setup
```

Le script se trouve dans
`overlays/airootfs/usr/local/bin/xanaos-xana-setup`. XANA doit reconnaître
`ID=xanaos` comme un système compatible Arch dans son propre `setup.sh`.

## Ordre réel pendant l’installation

### Préparation et Live

1. `prepare.sh` clone ou actualise CachyOS dans `upstream/`.
2. Les paquets de `config/packages.extra` sont ajoutés au profil.
3. Les extensions Firefox, le thème SDDM et le fond dynamique sont assemblés.
4. Une archive `target-overlay.tar.zst` est créée pour le futur système.
5. ArchISO installe les paquets du Live.
6. `customize-airootfs.sh` applique la surcouche après Pacman.

### Système final

1. Calamares installe les paquets sur le disque.
2. Calamares copie l’archive cible et appelle `xanaos-target-setup`.
3. Le script applique l’identité, Limine, Plymouth, SDDM et les services.
4. `xanaos-user-setup` prépare les comptes déjà créés.
5. À la première session Plasma, `xanaos-firstboot` applique le fond et propose
   XANA.

## Marqueurs et répétition des scripts

Les choix déjà terminés sont enregistrés dans :

```text
~/.local/state/xanaos/
```

| Marqueur | Signification |
|---|---|
| `user-setup-complete` | fichiers personnels principaux installés |
| `plasma-firstboot-complete` | fond dynamique appliqué |
| `xana-choice-complete` | proposition XANA traitée |

Le marqueur XANA empêche une question à chaque connexion. Il ne bloque pas la
commande manuelle `xanaos-xana-setup`, également proposée dans le menu des
applications.

## Documentation accessible à l’utilisateur

Le guide utilisateur source est :

```text
overlays/airootfs/usr/share/doc/xanaos/README.md
```

Il est installé dans `/usr/share/doc/xanaos/README.md`. `xanaos-user-setup`
place dans le dossier `Documents` un lien nommé `Guide XanaOS.md` afin qu’il
soit accessible sans chercher dans les dossiers système.

## Journaux utiles

| Problème | Journal ou commande |
|---|---|
| Installation Calamares | `/home/liveuser/xanaos-install.log` |
| Configuration du système final | `/var/log/xanaos-postinstall.log` |
| Avertissements post-installation | `/var/lib/xanaos/postinstall-warnings` |
| Premier démarrage utilisateur | `journalctl --user -b` |
| Vérifier les sources | `make check` |

## Vérifier une modification

Exécutez toujours :

```bash
make check
```

Pour un changement de parcours utilisateur, testez ensuite une installation
complète avec un compte neuf. Supprimer seulement un marqueur dans
`~/.local/state/xanaos/` permet de rejouer l’étape correspondante dans une VM.
