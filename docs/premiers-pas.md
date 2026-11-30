# Premiers pas

[← Documentation](README.md) · [English](en/first-steps.md)

![Bureau XanaOS avec le fond dynamique « XANA Supercalculateur »](images/desktop.webp)

## La première connexion

À la première ouverture de Plasma, XanaOS termine la configuration de votre
compte (`xanaos-firstboot`). Chaque compte répond séparément :

1. le fond dynamique **XANA Supercalculateur** est appliqué : ses panneaux
   affichent en direct le processeur, la mémoire, le disque et le réseau ;
2. XanaOS propose de télécharger l’assistant vocal [XANA](#xana) ;
3. si une carte NVIDIA est détectée, le pilote recommandé est proposé (voir
   [Jeux](jeux.md#pilote-graphique)) ;
4. la couche jeu est proposée (Steam, ProtonPlus, MangoHud, Gamescope) ;
5. une seule question porte sur les statistiques anonymes : sans réponse, elles
   restent désactivées (voir [Vie privée](vie-privee.md)).

![Première connexion : proposition de XANA](images/first-login.webp)

![Question unique sur les statistiques anonymes](images/telemetry.webp)

Refuser une proposition ne provoque aucune erreur ; tout peut être fait plus
tard avec les commandes ci-dessous.

## Deux bureaux : Travail et Jeu

XanaOS crée deux **activités Plasma** : « Travail » et « Jeu ». Chacune a ses
propres fenêtres et widgets. Le **mode jeu** passe de l’une à l’autre :

| En mode jeu | En revenant au mode Travail |
|---|---|
| profil d’énergie « performance » | profil d’énergie précédent |
| applications choisies mises en pause (aucune par défaut) | applications reprises |
| activité « Jeu » | activité « Travail » |

Le mode jeu s’active tout seul quand GameMode démarre un jeu, et se désactive
à sa fermeture. On peut aussi le commander :

```bash
xanaos-mode game      # passer en mode jeu
xanaos-mode work      # revenir au bureau Travail
xanaos-mode toggle    # l'un ou l'autre (bouton « Mode jeu »)
xanaos-mode status    # mode actuel et applications en pause
```

![Jeux XanaOS : logiciels de jeu et réglages du mode jeu](images/games.webp)

Les applications à mettre en pause se choisissent dans **Jeux XanaOS**
(`xanaos-games`) ou dans `~/.config/xanaos/mode-jeu.conf`. Une application en
pause ne consomme plus de processeur, mais ne fait plus rien du tout : un appel
Discord est coupé, un téléchargement s’arrête.

## XANA

XANA est un assistant vocal local et libre. Trois choix sont proposés :

- **Ne pas installer** : rien n’est téléchargé ;
- **Garder seulement** : le dépôt est copié dans `Documents/XANA`, sans les
  modèles ;
- **Installer et lancer** : installation complète (plusieurs gigaoctets) puis
  lancement.

Pour changer d’avis : `xanaos-xana-setup`, ou **Installer ou lancer XANA**
dans le menu des applications.

## Où sont mes fichiers

| Contenu | Emplacement |
|---|---|
| Guide installé | `Documents/Guide XanaOS.md` |
| XANA | `Documents/XANA/` |
| AppImages téléchargées | `Documents/Appimages/` |
| Fonds d’écran | `Images/`, `Vidéos/Live_Wallpaper/` |
| Réglages du mode jeu | `~/.config/xanaos/mode-jeu.conf` |

Pour réappliquer les réglages XanaOS à votre compte (sans réinstaller) :

```bash
xanaos-user-setup --force
```

## Commandes utiles

| Commande | Usage |
|---|---|
| `xanaos-games` | Interface de la couche jeu et du mode jeu |
| `xanaos-force-quit` | Fermer de force une application figée (Ctrl+Alt+Échap : cliquer sur la fenêtre) |
| `xanaos-mode game` / `work` / `toggle` | Mode jeu |
| `sudo xanaos-gaming-setup list` | Logiciels de jeu disponibles et installés |
| `xanaos-gpu-setup --detect` | Carte graphique et pilote recommandé |
| `xanaos-diag` | État réel des réglages XanaOS |
| `xanaos-audio-lowlatency on` / `off` / `status` | Audio faible latence |
| `xanaos-xana-setup` | Installer ou lancer XANA |
| `xanaos-telemetry status` | État des statistiques anonymes |
| `sudo xanaos-infra-setup` | Docker CE, OpenTofu, kubectl (dépôts officiels) |

Les anciennes commandes françaises (`xanaos-jeux`, `xanaos-mode jeu`…) restent
acceptées.
