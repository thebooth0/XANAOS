# Installer XanaOS

[← Documentation](README.md) · [English](en/installation.md)

> XanaOS est en développement. Essayez-le d’abord dans une machine virtuelle ou
> en session Live, et sauvegardez vos données avant d’installer sur un vrai
> disque.

## Configuration requise

| | Minimum | Conseillé |
|---|---|---|
| Processeur | 64 bits (amd64) | 4 cœurs ou plus |
| Mémoire | 2 Gio (vérifié par l’installateur) | 8 Gio, 16 Gio pour jouer |
| Disque | 30 Gio (vérifié par l’installateur) | SSD de 100 Gio ou plus |
| Démarrage | BIOS ou UEFI, Secure Boot accepté | UEFI |
| Réseau | Facultatif | Recommandé (pilotes, jeux, XANA) |

Une ISO **arm64** expérimentale existe pour les machines ARM en UEFI : voir
[Développement](developpement.md#iso-arm-64-bits-expérimentale). Les Raspberry
Pi ne démarrent pas une ISO sans micrologiciel UEFI ajouté.

## 1. Télécharger et vérifier l’ISO

Les images seront publiées sur <https://xanaos.org>, chacune avec son fichier
`.sha256`. **Aucune ISO n’est encore publique** : en attendant, construisez-la
vous-même avec `make iso` (voir [Développement](developpement.md#construire)).
Vérifiez l’empreinte avant d’écrire la clé :

```bash
sha256sum -c XanaOS-*-amd64.iso.sha256
```

La commande doit afficher `Réussi` (ou `OK`).

## 2. Créer une clé USB

Il faut une clé d’au moins 8 Go ; **son contenu sera effacé**.

- **Sous Linux** : l’outil « Graveur d’images » de votre distribution, ou en
  ligne de commande (remplacez `/dev/sdX` par la clé, vérifiée avec `lsblk`) :

  ```bash
  sudo dd if=XanaOS-…-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
  ```

- **Sous Windows ou macOS** : [balenaEtcher](https://etcher.balena.io) ou
  [Rufus](https://rufus.ie) (mode « image DD » si Rufus le demande).

Une ISO XanaOS est aussi utilisable directement par une machine virtuelle
(virt-manager, GNOME Boxes, VirtualBox) : prévoyez 4 processeurs, 8 Gio de
mémoire et un disque de 50 Gio.

## 3. Démarrer en Live

Démarrez sur la clé (touche F12, F11, F8 ou Échap selon le fabricant). Le menu
de démarrage XanaOS apparaît :

![Menu de démarrage du Live XanaOS](images/live-menu.webp)

La première entrée lance la session Live KDE Plasma en français (clavier
français, fuseau Europe/Paris). Rien n’est écrit sur le disque tant que vous
n’avez pas lancé l’installation. Le sous-menu **Utilitaires** permet de
vérifier l’intégrité de la clé ou d’ouvrir les réglages du micrologiciel UEFI.

## 4. Installer

Lancez **Installer XanaOS** sur le bureau Live. L’installateur (Calamares)
demande, dans l’ordre :

![Accueil de l’installateur XanaOS](images/installer.webp)

1. la langue et la région ;
2. la disposition du clavier ;
3. le partitionnement :
   - **Effacer le disque** : le plus simple, recommandé pour un disque dédié ;
   - **Installer à côté** d’un autre système (double démarrage) ;
   - **Partitionnement manuel** pour les utilisateurs avertis ;
4. le **chiffrement** (LUKS2, recommandé sur un portable) et le système de
   fichiers : ext4 par défaut, Btrfs au choix ;
5. votre compte et le nom de la machine ;
6. les logiciels de jeu à installer d’office (Steam, Heroic…), facultatif ;
7. un résumé : rien n’est modifié avant votre confirmation.

![Partitionnement : effacer le disque, chiffrement LUKS2](images/installer-partitions.webp)

![Choix des logiciels de jeu pendant l’installation](images/installer-games.webp)

Avec le chiffrement, l’écran « CODE » demande la phrase secrète à chaque
démarrage :

![Écran de déverrouillage du disque chiffré](images/unlock.webp)

À la fin, retirez la clé USB et redémarrez. L’écran de connexion apparaît :

![Écran de connexion](images/login.webp)

Continuez avec les [premiers pas](premiers-pas.md).

## En cas d’échec

Le journal de l’installation est conservé dans `/var/log/xanaos-install.log`
sur le système installé (ou dans `~/.cache/calamares/session.log` en Live).
Voir [Dépannage](depannage.md).
