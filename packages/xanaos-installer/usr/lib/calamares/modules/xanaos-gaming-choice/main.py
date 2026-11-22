#!/usr/bin/env python3
# Choix de la page « Jeux » (module netinstall) : les entrées flatpak:<nom>
# ne sont pas des paquets Debian. Elles sont retirées de la file du module
# packages (sinon apt tenterait de les installer) et rangées dans la clé
# GlobalStorage xanaos_gaming_apps, lue par l'étape xanaos-gaming-apps.
# Doit s'exécuter avant le module packages.
import libcalamares

PREFIX = "flatpak:"


def pretty_name():
    return "Choix des logiciels de jeu"


def _name(item):
    if isinstance(item, str):
        return item
    if isinstance(item, dict):
        return str(item.get("package") or item.get("name") or "")
    return ""


def run():
    gs = libcalamares.globalstorage
    operations = gs.value("packageOperations") or []
    chosen, kept = [], []
    for op in operations:
        if not isinstance(op, dict) or not str(op.get("source", "")).startswith("netinstall"):
            kept.append(op)
            continue
        new_op = {k: v for k, v in op.items() if k not in ("install", "try_install")}
        for key in ("install", "try_install"):
            others = []
            for item in op.get(key) or []:
                name = _name(item)
                if name.startswith(PREFIX):
                    if name[len(PREFIX):] not in chosen:
                        chosen.append(name[len(PREFIX):])
                else:
                    others.append(item)
            if others:
                new_op[key] = others
        if "install" in new_op or "try_install" in new_op:
            kept.append(new_op)
    gs.insert("packageOperations", kept)
    gs.insert("xanaos_gaming_apps", " ".join(chosen))
    libcalamares.utils.debug("Logiciels de jeu choisis : " + (" ".join(chosen) or "aucun"))
    return None
