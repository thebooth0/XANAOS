# Mises à jour

[← Documentation](README.md) · [English](en/updates.md)

XanaOS est une Debian 13 : le système, les paquets `xanaos-*` et les
applications Flatpak se mettent à jour sans réinstaller.

## Avec Discover

Ouvrez **Discover → Mises à jour**. Il regroupe les paquets Debian, les paquets
XanaOS et les Flatpak.

## En ligne de commande

```bash
sudo apt update && sudo apt full-upgrade
flatpak update
```

## Le dépôt XanaOS

Les paquets `xanaos-*` (commandes, barre des tâches, mode jeu, réglages…)
viennent du dépôt signé `git.xanaos.org`, déclaré dans
`/etc/apt/sources.list.d/xanaos.sources` par le paquet
`xanaos-archive-keyring`.

Les postes installés avec l’ISO **0.2.0~dev1** doivent l’ajouter une fois :
la procédure est sur <https://xanaos.org/mises-a-jour.php>. Ensuite, chaque
correctif arrive par Discover ou `sudo apt full-upgrade`. Utilisez `full-upgrade` plutôt
qu’`upgrade` : une version de XanaOS peut ajouter un paquet (par exemple
`xanaos-telemetry` en 0.2.0~dev2), et `apt upgrade` laisserait alors de côté
les paquets qui en dépendent.

Ce dépôt ne publie que des paquets indépendants de l’architecture. Si `apt`
affiche « la source ne prend pas en charge l’architecture i386/amd64 », ajoutez
la ligne `Architectures: all` sous `Components: main` dans le fichier
`xanaos.sources` (c’est fait d’office à partir de la version 0.2.0~dev3).

## Vérifier sa version

```bash
grep VERSION= /etc/os-release
dpkg -l 'xanaos-*'
```
