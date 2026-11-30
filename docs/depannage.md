# Dépannage

[← Documentation](README.md) · [English](en/troubleshooting.md)

## Le diagnostic XanaOS

```bash
xanaos-diag
```

Affiche la pression processeur, mémoire et disque, le pilote graphique, le
noyau, l’état du TRIM à travers LUKS, les réglages actifs et le gouverneur
processeur. **Joignez sa sortie à tout signalement de problème.**

## Les journaux

| Quoi | Où |
|---|---|
| Installation (Calamares) | `/var/log/xanaos-install.log` |
| Fin d’installation XanaOS | `/var/log/xanaos-postinstall.log` |
| Démarrage actuel | `journalctl -b -p warning` |
| Démarrage précédent | `journalctl -b -1 -p warning` |

## L’entrée de secours

Si le système ne démarre plus après une mise à jour ou un changement de pilote,
choisissez dans le menu GRUB :

**XanaOS — secours (noyau Debian, sans réglages XanaOS)**

![Menu GRUB du système installé, avec l’entrée de secours](images/grub-menu.webp)

Elle démarre le noyau Debian sans les options de performance XanaOS. Le menu
reste affiché 5 secondes à chaque démarrage.

## Questions fréquentes

**L’écran reste noir après l’installation du pilote NVIDIA.**
Démarrez sur l’entrée de secours, puis vérifiez avec
`xanaos-gpu-setup --detect`. Avec Secure Boot, la clé MOK doit avoir été
acceptée au redémarrage qui suit l’installation (écran bleu « MOK
management »).

**Des téléchargements facultatifs ont échoué pendant l’installation (pas de
réseau).**
Relancez-les : `sudo xanaos-online-setup`.

**Un jeu Steam ne se lance pas.**
Essayez une autre version de Proton (voir [Jeux](jeux.md#proton-cachyos-et-ge-proton)),
puis lancez Steam depuis Konsole (`flatpak run com.valvesoftware.Steam`) pour
lire les erreurs.

**Mes réglages Plasma sont cassés.**
`xanaos-user-setup --force` réapplique les réglages XanaOS à votre compte.

**`apt` signale une architecture non prise en charge pour git.xanaos.org.**
Voir [Mises à jour](mises-a-jour.md#le-dépôt-xanaos).

**Une application ou un jeu est figé et ne se ferme pas.**
Appuyez sur **Ctrl+Alt+Échap** (ou Meta+Ctrl+Échap) : le curseur devient une
tête de mort, cliquez sur la fenêtre figée pour la fermer de force (Échap pour
annuler). Sans fenêtre à viser, **Ctrl+Maj+Échap** ouvre **Forcer la
fermeture**, qui liste les applications ouvertes. Dans un terminal :
`xanaos-force-quit NOM` (comme `pkill`). Ce qui n’était pas enregistré est
perdu. Fermer Steam ferme aussi le jeu qu’il a lancé.

**Le son a du retard (musique, appels, jeux de rythme).**
`xanaos-audio-lowlatency on` active un profil PipeWire faible latence pour
votre compte (vérifiable avec `pw-top`). Si le son se met à craquer, revenez au
profil par défaut avec `xanaos-audio-lowlatency off`.

## Signaler un problème

Ouvrez un ticket sur <https://git.xanaos.org/The_booth/XanaOS/issues>, en
français ou en anglais, avec :

- la version (`grep VERSION= /etc/os-release`) ;
- la sortie de `xanaos-diag` ;
- ce que vous faisiez et ce qui s’est passé.

Relisez les journaux avant de les joindre : ils peuvent contenir le nom de
votre compte ou de votre machine.
