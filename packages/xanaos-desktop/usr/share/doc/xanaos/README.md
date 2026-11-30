# Guide utilisateur de XanaOS

Ce guide indique où XanaOS (base Debian 13) place vos fichiers et comment gérer
les installations proposées après l’installation du système.

## Vos fichiers personnels

XanaOS utilise les dossiers personnels définis par votre langue et votre
session. Ils ne sont jamais placés dans le compte d’un autre utilisateur.

| Contenu | Emplacement habituel |
|---|---|
| Ce guide | `Documents/Guide XanaOS.md` |
| Dépôt facultatif XANA | `Documents/XANA/` |
| AppImages téléchargées | `Documents/Appimages/` |
| Fonds d’écran statiques | `Images/` |
| Fonds d’écran vidéo | `Vidéos/Live_Wallpaper/` |
| Configuration Plasma et Firefox | dossiers cachés sous `~/.config/` |

Le chemin réel est déterminé avec les dossiers XDG. Il reste donc correct si
`Documents`, `Images` ou `Vidéos` porte un autre nom dans votre langue.

Les ressources communes au système se trouvent sous `/usr/share/xanaos/` et
`/usr/share/wallpapers/XanaOS/`. Elles appartiennent au système : ne les
supprimez pas pour retirer une simple copie personnelle.

## Ce qui se passe à la première connexion

Lors de la première ouverture de Plasma, XanaOS :

1. termine la configuration de votre compte ;
2. applique le fond dynamique XanaOS ;
3. vous demande si vous souhaitez télécharger XANA ;
4. propose le pilote graphique recommandé (cartes NVIDIA) ;
5. propose la couche jeu (Steam Flatpak, ProtonPlus, MangoHud, Gamescope).

Chaque compte répond séparément. Refuser XANA ne provoque aucune erreur et ne
télécharge rien.

## Installer ou conserver XANA

XANA est un assistant vocal local et libre. XanaOS propose trois possibilités :

- **Ne pas installer** : aucun dossier XANA n’est créé ;
- **Garder seulement** : le dépôt Git est téléchargé dans `Documents/XANA`,
  mais les modèles et dépendances ne sont pas installés ;
- **Installer et lancer** : le dépôt est téléchargé, puis Konsole exécute son
  installation avant de lancer l’assistant.

L’installation complète de XANA nécessite Internet, peut demander votre mot de
passe administrateur et peut télécharger plusieurs gigaoctets. Le dépôt seul
reste beaucoup plus léger.

Si vous avez refusé ou fermé la proposition, ouvrez Konsole et exécutez :

```bash
xanaos-xana-setup
```

Vous pouvez également rechercher **Installer ou lancer XANA** dans le menu des
applications.

### Lancer XANA plus tard

```bash
cd "$(xdg-user-dir DOCUMENTS)/XANA"
bash start.sh
```

Si XANA indique que son environnement n’est pas installé :

```bash
cd "$(xdg-user-dir DOCUMENTS)/XANA"
bash setup.sh
bash start.sh
```

### Mettre XANA à jour

Fermez XANA, puis exécutez :

```bash
git -C "$(xdg-user-dir DOCUMENTS)/XANA" pull --ff-only
```

Git refusera la mise à jour si elle risque d’écraser vos modifications locales.

### Retirer XANA

Dans Dolphin, placez le dossier `Documents/XANA` dans la corbeille. Depuis
Konsole, l’équivalent récupérable est :

```bash
gio trash "$(xdg-user-dir DOCUMENTS)/XANA"
```

Les paquets système éventuellement installés par `setup.sh` ne sont pas retirés
automatiquement.

## Relancer la configuration du compte

Pour recopier les réglages et ressources XanaOS dans votre compte :

```bash
xanaos-user-setup --force
```

Cette commande ne réinstalle pas le système d’exploitation.

## Jeu et pilotes graphiques

| Besoin | Commande |
|---|---|
| Installer Steam, ProtonPlus, MangoHud, Gamescope | `sudo xanaos-gaming-setup --install` |
| Installer le pilote NVIDIA adapté à la carte | `sudo xanaos-gpu-setup --install` |
| Voir ce que le script détecte, sans rien changer | `xanaos-gpu-setup --detect` |
| Mesa plus récent (backports Debian, AMD/Intel) | `sudo xanaos-gpu-setup --mesa-backports` |

Dans Steam, ouvrez **ProtonPlus** pour ajouter Proton-CachyOS ou Proton-GE,
puis choisissez-le dans les propriétés du jeu (*Compatibilité*). Pour activer
GameMode et MangoHud sur un jeu : `gamemoderun mangohud %command%` dans ses
options de lancement.

## Fermer une application figée

| Situation | Que faire |
|---|---|
| La fenêtre ne répond plus | **Ctrl+Alt+Échap**, puis cliquer sur la fenêtre (Échap pour annuler) |
| Jeu en plein écran, appli sans fenêtre | **Ctrl+Maj+Échap** : **Forcer la fermeture**, choisir dans la liste |
| Voir ce qui consomme le processeur ou la mémoire | **Meta+Échap** : Surveillance du système |
| Depuis un terminal | `xanaos-force-quit NOM` (comme `pkill`) |

Ce qui n’était pas enregistré dans l’application est perdu.

## Diagnostic

```bash
xanaos-diag
```

affiche la pression CPU, mémoire et disque, le pilote graphique, le noyau,
l’état du TRIM à travers LUKS, les réglages actifs et le gouverneur CPU. Joignez
sa sortie à tout signalement de problème.

## Mises à jour

XanaOS est une Debian 13 : les mises à jour passent par **Discover** ou par

```bash
sudo apt update && sudo apt full-upgrade
flatpak update
```

Les paquets `xanaos-*` sont mis à jour par apt lorsque le dépôt XanaOS est
configuré (`/etc/apt/sources.list.d/xanaos.sources`).

## Dépannage de l’installation du système

Le journal de l’installation Calamares est copié sur le système installé :

```text
/var/log/xanaos-install.log
```

Les opérations de fin d’installation XanaOS sont consignées dans :

```text
/var/log/xanaos-postinstall.log
```

Si certains téléchargements facultatifs ont échoué faute de réseau :

```bash
sudo xanaos-online-setup
```

Cette commande concerne les ressources système. Pour le dépôt personnel XANA,
utilisez `xanaos-xana-setup` sans `sudo`.

Au démarrage, le menu GRUB propose toujours l’entrée
**XanaOS — secours (noyau Debian, sans réglages XanaOS)**.
