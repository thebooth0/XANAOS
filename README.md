# XanaOS

XanaOS est une distribution personnelle basée sur l'ISO officielle CachyOS KDE.
Ce dépôt contient uniquement la surcouche XanaOS : il récupère la source amont
au moment du build et ne modifie jamais une ISO publiée.

## Organisation

- `assets/` : toutes les ressources XanaOS utilisées par le build (marque,
  Plasma, médias utilisateurs, Plymouth, Fastfetch et ajouts Bash) ;
- `wallpaper/` : paquet Plasma 6 du fond dynamique XANA Supercalculateur ;
- `overlays/airootfs/` : fichiers injectés dans l'environnement Live et dans le système installé ;
- `config/packages.extra` : paquets installés dans le Live et dans le système cible ;
- `scripts/` : préparation, compilation et validation ;
- `upstream/`, `out/`, `work/` : fichiers générés, ignorés par Git.

## Étapes de travail

1. Éditer les ressources et la liste de paquets.
2. Lancer `make check`.
3. Depuis CachyOS/Arch x86_64, lancer `make build`.
4. Tester l'ISO dans une machine virtuelle avant toute écriture sur clé USB.

Le build nécessite une connexion internet et au moins 20 Go d'espace libre.
Le résultat est copié dans `out/` avec un horodatage dans son nom, par exemple
`XanaOS-0.1-dev-20260816-1600-x86_64.iso`. Utilise toujours le fichier le plus
récent dans la VM ; une somme SHA-256 est créée à côté.

## Publication d'une ISO

Les ISO restent dans `out/` et ne sont jamais ajoutées à Git. Après avoir testé
l'image et publié les sources sur `origin/main`, crée une Release Gitea avec :

```bash
make release \
    VERSION=v0.1-dev-20260818-1907 \
    ISO=out/XanaOS-0.1-dev-20260818-1907-x86_64.iso \
    CHANNEL=prerelease
```

Le script vérifie la somme SHA-256, récupère le jeton HTTPS depuis le
gestionnaire d'identifiants Git, crée d'abord un brouillon, envoie l'ISO et son
checksum, puis rend la Release publique. Utilise `CHANNEL=stable` uniquement
pour une image validée destinée aux utilisateurs finaux.

La dernière version stable est exposée par l'API Gitea à l'adresse
`https://git.joycraft.fr/api/v1/repos/The_booth/XanaOS/releases/latest`. Le site
web peut lire son champ `assets[].browser_download_url` pour rediriger le bouton
de téléchargement vers l'ISO courante.

Pour publier directement la version stable `v1.0`, après avoir commité et poussé
les sources, utilise :

```bash
./scripts/publish-v1.0.sh
```

Le script sélectionne la dernière ISO présente dans `out/` et demande une
confirmation. Il est aussi possible d’indiquer explicitement l’image :

```bash
./scripts/publish-v1.0.sh out/XanaOS-0.1-dev-AAAAMMJJ-HHMM-x86_64.iso
```

Pendant l'installation, Calamares transfère une archive XanaOS dans le nouveau
système et exécute `xanaos-target-setup` après l'installation du bootloader. Le
script configure tous les comptes humains déjà créés. Au premier lancement de
Plasma, `xanaos-firstboot` fait la même chose pour les comptes ajoutés plus tard.
Le nom d’hôte proposé par défaut dans Calamares est `xanaos`.

Pour chaque utilisateur, XanaOS installe notamment :

- la configuration Plasma, le logo et le fond dynamique XANA par défaut ;
- les images dans le dossier XDG Images ;
- les vidéos dans le dossier XDG Vidéos, sous `Live_Wallpaper` ;
- le plugin Plasma Smart Video Wallpaper Reborn, disponible comme option ;
- Fastfetch, les ajouts Bash et les AppImages téléchargées ;
- un fichier d'autostart masquant CachyOS Hello.

Le post-installateur configure également Limine, Plymouth/LUKS, ses animations
de démarrage et d’arrêt, libvirt, CUPS,
les Flatpaks, SecLists et le thème SDDM. Son journal se trouve dans
`/var/log/xanaos-postinstall.log`. Si un téléchargement externe échoue, il peut
être relancé avec `sudo xanaos-online-setup`.

Le média Live lance la version de Calamares intégrée à l'ISO, sans mise à jour
partielle au démarrage. Une compatibilité Boost privée et limitée à Calamares
est fournie dans `assets/compat/` tant que le paquet CachyOS 3.4.2-13 reste lié
à Boost 1.91 ; elle n'est pas installée sur le système final.

## Ressources XanaOS

Le projet est autonome : toutes les données nécessaires se trouvent dans
`assets/` et `wallpaper/`. Les images, vidéos, le fond dynamique, le thème
Plymouth, le logo Fastfetch et les ajouts Bash sont empaquetés dans l'archive
cible. Vérifie les droits de redistribution des médias avant de publier l'ISO.

Les 159 images de démarrage et les 55 images d’arrêt Plymouth sont conservées
dans `assets/plymouth/animation_success` et
`assets/plymouth/animation_shutdown`. Le build vérifie la présence de chaque
image et adapte leur numérotation au format attendu par le thème Code Lyoko.
