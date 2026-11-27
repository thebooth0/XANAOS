// Exécuté par Plasma chaque fois que ce menu est ajouté (nouveau panneau,
// ajout manuel du widget) : remplace l'icône KDE par le logo XanaOS.
applet.currentConfigGroup = ["General"];
applet.writeConfig("icon", "/usr/share/xanaos/logo_xana.png");
applet.reloadConfig();
