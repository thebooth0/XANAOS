XANA Supercalculateur — fond d'écran dynamique Plasma 6
=======================================================

Ce paquet utilise les capteurs KDE KSystemStats depuis QML. Un petit script
Bash inclus dans le paquet lit la route locale toutes les 30 secondes pour
détecter automatiquement l'interface active. Il n'effectue aucune connexion
Internet et n'exécute pas de service permanent en arrière-plan.

Données réelles affichées :
- heure et date locales ;
- utilisation CPU ;
- utilisation RAM ;
- occupation disque ;
- température CPU moyenne si le capteur est disponible ;
- charge GPU et utilisation de la VRAM si les capteurs sont disponibles ;
- swap, fréquence et pression CPU ;
- nom d'hôte, système, noyau, version Plasma et uptime ;
- interface réseau active, IPv4 locale, passerelle et DNS ;
- lecture / écriture disque ;
- débit réseau descendant / montant.

Installation :
  ./install.sh

Ou manuellement :
  kpackagetool6 -t Plasma/Wallpaper -i ./org.xanaos.supercomputer

Après une mise à jour :
  kpackagetool6 -t Plasma/Wallpaper -u ./org.xanaos.supercomputer

Si le plugin n'apparaît pas immédiatement :
  systemctl --user restart plasma-plasmashell.service

Vérification des capteurs :
  kstatsviewer cpu/all/usage
  kstatsviewer memory/physical/usedPercent
  kstatsviewer disk/all/usedPercent
  kstatsviewer cpu/all/averageTemperature
  kstatsviewer gpu/all/usage
  kstatsviewer gpu/all/usedVram
  kstatsviewer gpu/all/totalVram
  kstatsviewer pressure/cpu/some10Sec
  kstatsviewer network/all/download
  kstatsviewer network/all/upload
  ./org.xanaos.supercomputer/contents/scripts/network-info

Si kstatsviewer n'existe pas, vérifie que les paquets KDE suivants sont présents :
ksystemstats, libksysguard et plasma-systemmonitor.

Note : selon le matériel, certains capteurs (notamment le GPU ou la
température CPU) peuvent être indisponibles. Ils affichent alors « -- » et les
autres éléments continuent de fonctionner.


Version 1.1.0: corrections d'alignement et de clipping pour l'heure, les capteurs coeur virtuel, les débits réseau et l'affichage I/O.
Version 1.4.0 : suppression des métriques dupliquées, ajout GPU/VRAM/swap,
identité système, IPv4 locale, passerelle, DNS et interface active.
Version 1.5.0 : réalignement complet des informations sur le nouveau gabarit,
sans modifier les fichiers de sauvegarde du fond et du QML.
