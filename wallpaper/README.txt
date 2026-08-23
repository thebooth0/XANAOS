XANA Supercalculateur — fond d'écran dynamique Plasma 6
=======================================================

Ce paquet utilise directement les capteurs KDE KSystemStats depuis QML.
Il n'exécute pas de script Python en arrière-plan.

Données réelles affichées :
- heure et date locales ;
- utilisation CPU ;
- utilisation RAM ;
- occupation disque ;
- température CPU moyenne si le capteur est disponible ;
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
  kstatsviewer network/all/download
  kstatsviewer network/all/upload

Si kstatsviewer n'existe pas, vérifie que les paquets KDE suivants sont présents :
ksystemstats, libksysguard et plasma-systemmonitor.

Note : selon le matériel, certains capteurs (notamment la température CPU ou
le réseau agrégé) peuvent être indisponibles. Les autres éléments continuent
de fonctionner.


Version 1.1.0: corrections d'alignement et de clipping pour l'heure, les capteurs coeur virtuel, les débits réseau et l'affichage I/O.
