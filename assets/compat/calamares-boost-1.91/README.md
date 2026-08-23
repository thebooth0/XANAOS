# Compatibilité Calamares / Boost 1.91

`cachyos-calamares-next` 3.4.2-13 dépend de
`libboost_python314.so.1.91.0`, alors que le Live construit avec les dépôts
Arch courants contient Boost 1.92.

Ce dossier contient uniquement la fermeture de dépendances Boost nécessaire à
`libcalamares.so.3.4.1` :

- `libboost_python314.so.1.91.0` ;
- `libboost_container.so.1.91.0` ;
- `libboost_graph.so.1.91.0`.

Les fichiers proviennent du paquet Arch Linux officiel
`boost-libs-1.91.0-2-x86_64.pkg.tar.zst`, dont la somme SHA-256 est :

```text
62cfd278b0260bd2ce5c93f6ab4669d2eefe840eab19e2c3854762f295924655
```

Ils sont chargés exclusivement par `/usr/local/bin/xanaos-calamares` et sont
exclus de la surcouche du système installé. Cette compatibilité pourra être
supprimée lorsque le paquet CachyOS sera reconstruit avec Boost 1.92 ou plus
récent.

Ces bibliothèques sont distribuées sous Boost Software License 1.0 ; le texte
est reproduit dans `LICENSE`.
