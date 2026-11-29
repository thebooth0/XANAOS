# Jouer sur XanaOS

[← Documentation](README.md) · [English](en/gaming.md)

La couche jeu est **facultative et isolée** : les lanceurs sont des Flatpak
(dépôt Flathub), installés seulement si vous le demandez. Le système Debian
n’est pas modifié par l’installation d’un jeu.

## Installer les logiciels de jeu

Le plus simple : ouvrez **Jeux XanaOS** (`xanaos-games`) et cochez ce que vous
voulez. En ligne de commande :

```bash
sudo xanaos-gaming-setup list                       # catalogue et état
sudo xanaos-gaming-setup plan steam heroic          # ce qui serait fait, sans rien faire
sudo xanaos-gaming-setup install steam heroic       # montre le plan, demande confirmation
```

Logiciels disponibles : `steam`, `heroic`, `lutris`, `protonplus`,
`protontricks`, `bottles`, `discord`, `sober`, `polymc`, `prism`, `retroarch`,
`obs`.

Pour Steam, Heroic et Lutris, XanaOS ajoute aussi **ProtonPlus** et les couches
Vulkan **MangoHud** et **Gamescope** correspondant à leur version.

## Proton-CachyOS et GE-Proton

1. Ouvrez **ProtonPlus**, choisissez le lanceur (Steam, Heroic ou Lutris) et
   installez **Proton-CachyOS** ou **GE-Proton**.
2. Redémarrez le lanceur.
3. Dans Steam : *Propriétés du jeu → Compatibilité*, cochez « Forcer
   l’utilisation… » et choisissez la version installée.

Pour activer GameMode (et donc le mode jeu) et l’affichage MangoHud sur un jeu
Steam, ajoutez dans ses options de lancement :

```text
gamemoderun mangohud %command%
```

## Pilote graphique

- **AMD et Intel** : le pilote libre Mesa est déjà installé. Pour une version
  plus récente (backports Debian) :
  `sudo xanaos-gpu-setup --mesa-backports` ; retour en arrière :
  `sudo xanaos-gpu-setup --mesa-stable`.
- **NVIDIA** : XanaOS choisit le pilote selon la génération de la carte.

```bash
xanaos-gpu-setup --detect         # ce qui est détecté, sans rien changer
sudo xanaos-gpu-setup --install   # installe le pilote recommandé
```

| Carte NVIDIA | Pilote installé |
|---|---|
| Turing et plus récentes (GTX 16xx, RTX) | `nvidia-open`, dépôt officiel NVIDIA |
| Maxwell, Pascal, Volta (GTX 9xx, 10xx) | `nvidia-driver` 550 de Debian |
| Kepler et plus anciennes | aucun pilote maintenu : le pilote libre `nouveau` est conservé |

Redémarrez après l’installation du pilote. Avec Secure Boot, une clé de
signature (MOK) peut être demandée au redémarrage suivant.

## Un disque dédié aux jeux

`xanaos-games-disk` prépare un disque entier (ou une partition) et le monte sur
`/games`, accessible aux lanceurs Flatpak :

```bash
lsblk                                   # repérer le bon disque
sudo xanaos-games-disk /dev/sdX         # LUKS2 + ext4, ouvert automatiquement au démarrage
sudo xanaos-games-disk /dev/sdX --plain # ext4 sans chiffrement
```

> **Toutes les données du disque choisi sont effacées.**

Le déverrouillage automatique n’est proposé que si le disque système est
lui-même chiffré. Le TRIM est activé (option `discard` dans `/etc/crypttab`,
`fstrim` hebdomadaire).

## Sur ARM

Steam, Heroic, Lutris, Bottles, Discord, Sober et OBS ne sont publiés sur
Flathub que pour x86_64 : ils ne sont pas proposés sur l’ISO arm64, et il n’y a
pas de pilote NVIDIA de bureau. ProtonPlus, Protontricks, PolyMC, Prism et
RetroArch restent disponibles.
