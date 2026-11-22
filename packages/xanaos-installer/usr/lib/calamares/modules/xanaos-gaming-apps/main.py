#!/usr/bin/env python3
# Logiciels de jeu choisis sur la page « Jeux » (Steam, Heroic…),
# téléchargés à leur dernière version pendant l'installation, directement
# dans le système cible.
#
# Flatpak du Live (réseau et GnuPG fonctionnels, contrairement au chroot)
# avec une installation nommée qui pointe sur /var/lib/flatpak de la cible.
# Plusieurs Gio sont téléchargés : la progression et le logiciel en cours
# sont affichés, sans délai limite. Sans réseau, ou en cas d'échec, la liste
# reste dans /var/lib/xanaos/gaming-apps-pending et xanaos-gaming-apps.timer
# reprend au premier démarrage connecté. N'échoue jamais : un jeu manquant ne
# doit pas faire échouer l'installation du système.
import os
import re
import subprocess

import libcalamares

FLATHUB = "https://dl.flathub.org/repo/flathub.flatpakrepo"
CONF = "/etc/flatpak/installations.d/xanaos-target.conf"
_status = "Logiciels de jeu"
_progress = 0.0

# Noms lisibles des références Flatpak les plus lourdes.
NAMES = {
    "com.valvesoftware.Steam": "Steam",
    "com.heroicgameslauncher.hgl": "Heroic",
    "com.vysp3r.ProtonPlus": "ProtonPlus",
    "org.freedesktop.Platform.GL": "pilotes graphiques Mesa",
    "org.freedesktop.Platform.GL32": "pilotes graphiques Mesa 32 bits",
    "org.freedesktop.Platform.Compat.i386": "bibliothèques 32 bits",
    "org.freedesktop.Platform": "environnement Freedesktop",
    "org.gnome.Platform": "environnement GNOME",
    "org.kde.Platform": "environnement KDE",
}


# Noms affichés pour les logiciels de la page « Jeux ».
LABELS = {"steam": "Steam", "heroic": "Heroic", "lutris": "Lutris", "bottles": "Bottles",
          "protontricks": "Protontricks", "discord": "Discord", "prism": "Prism Launcher",
          "polymc": "PolyMC", "sober": "Sober", "retroarch": "RetroArch", "obs": "OBS Studio"}


def pretty_name():
    # Calamares 3.3 lit ce texte une seule fois, au début de l'étape (il n'est
    # pas mis à jour pendant l'exécution) : il doit tout dire d'emblée.
    apps = (libcalamares.globalstorage.value("xanaos_gaming_apps") or "").split()
    if not apps:
        return "Logiciels de jeu : aucun choisi"
    names = ", ".join(LABELS.get(a, a) for a in apps)
    return ("Téléchargement de %s depuis Flathub (plusieurs Gio, "
            "quelques minutes selon la connexion)" % names)


def pretty_status_message():
    return _status


def _readable(ref):
    # runtime/org.freedesktop.Platform.GL.default/x86_64/26.08 → nom lisible
    parts = ref.split("/")
    ident = parts[1] if len(parts) > 1 else ref
    for prefix in sorted(NAMES, key=len, reverse=True):
        if ident == prefix or ident.startswith(prefix + "."):
            return NAMES[prefix]
    return ident


def _set(status, progress=None):
    global _status, _progress
    _status = status
    if progress is not None:
        _progress = progress
    libcalamares.job.setprogress(_progress)


def run():
    gs = libcalamares.globalstorage
    apps = (gs.value("xanaos_gaming_apps") or "").split()
    root = gs.value("rootMountPoint")
    marker = os.path.join(root, "var/lib/xanaos/gaming-apps-pending")
    if not apps:
        libcalamares.utils.debug("Aucun logiciel de jeu choisi.")
        if os.path.exists(marker):
            os.remove(marker)
        return None

    os.makedirs(os.path.dirname(marker), exist_ok=True)
    with open(marker, "w", encoding="utf-8") as f:
        f.write(" ".join(apps) + "\n")

    _set("Connexion à Flathub…", 0.02)
    if subprocess.run(["curl", "-fsS", "--max-time", "20", "-o", "/dev/null", FLATHUB]).returncode != 0:
        libcalamares.utils.warning("Flathub injoignable : logiciels de jeu reportés au premier démarrage.")
        _set("Pas d'accès à Internet : installation au premier démarrage connecté", 1.0)
        return None

    os.makedirs(os.path.dirname(CONF), exist_ok=True)
    os.makedirs(os.path.join(root, "var/lib/flatpak"), exist_ok=True)
    with open(CONF, "w", encoding="utf-8") as f:
        f.write('[Installation "xanaos-target"]\n'
                "Path=%s/var/lib/flatpak\n"
                "DisplayName=XanaOS (système en cours d'installation)\n"
                "StorageType=harddisk\n" % root)

    env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8")
    cmd = ["stdbuf", "-oL", "-eL", "/usr/sbin/xanaos-gaming-setup", "installer",
           *apps, "--oui", "--installation=xanaos-target"]
    libcalamares.utils.debug("Commande : " + " ".join(cmd))
    count = 0
    try:
        proc = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                text=True, bufsize=1, env=env)
        for line in proc.stdout:
            line = line.strip()
            if not line:
                continue
            libcalamares.utils.debug(line)
            m = re.match(r"Installing (\S+)", line)
            if m:
                count += 1
                # Nombre total d'éléments inconnu à l'avance : progression
                # qui se rapproche de 95 % à chaque élément téléchargé.
                _set("Téléchargement (%d) : %s" % (count, _readable(m.group(1))),
                     min(0.95, 0.05 + 0.9 * (1 - 0.85 ** count)))
            elif line.startswith("==> "):
                _set(line[4:])
        rc = proc.wait()
    except OSError as exc:
        libcalamares.utils.warning("xanaos-gaming-setup : %s" % exc)
        rc = 1
    finally:
        if os.path.exists(CONF):
            os.remove(CONF)

    if rc == 0:
        os.remove(marker)
        _set("Logiciels de jeu installés", 1.0)
    else:
        libcalamares.utils.warning("Échec du téléchargement (code %d) : nouvel essai au premier démarrage." % rc)
        _set("Échec du téléchargement : nouvel essai au premier démarrage connecté", 1.0)
    return None
