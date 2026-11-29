"""Serveur de statistiques anonymes XanaOS (application WSGI, sans dépendance).

  POST   /v1/rapport          rapport hebdomadaire d'un poste (xanaos-telemetry)
  DELETE /v1/rapport/<id>     effacement des données d'un poste
  GET    /v1/resume           agrégats publics (page Statistiques du site)
  GET    /v1/sante            vérification de fonctionnement

Principes :
- seul le dernier rapport de chaque poste est conservé ; un poste qui ne
  donne plus de nouvelles est supprimé après RETENTION_JOURS ;
- l'adresse IP n'est jamais enregistrée : elle sert seulement à déduire le
  pays (base GeoIP facultative) au moment de la réception ;
- les rapports sont validés champ par champ : tout champ inconnu est ignoré ;
- les agrégats publics masquent les groupes de moins de SEUIL_ANONYMAT postes.

Configuration (variables d'environnement) :
  XANAOS_STATS_DB      chemin de la base SQLite (défaut : ./xanaos-stats.db)
  XANAOS_STATS_GEOIP   base pays au format MaxMind .mmdb (facultatif,
                       nécessite python3-maxminddb)
  XANAOS_STATS_ORIGIN  origine autorisée pour /v1/resume (CORS), par exemple
                       https://xanaos.org

Lancement : gunicorn --bind 127.0.0.1:8081 xanaos_stats:application
Purge     : python3 xanaos_stats.py purge
Test      : python3 xanaos_stats.py dev-server   (http://127.0.0.1:8081, essais uniquement)
"""
import datetime
import json
import os
import re
import sqlite3
import sys
import threading

SCHEMA = 1
TAILLE_MAX = 16 * 1024
RETENTION_JOURS = 180
ACTIFS_JOURS = 30
SEUIL_ANONYMAT = 5

ID_RE = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$")
GPU_ID_RE = re.compile(r"^[0-9a-f]{4}:[0-9a-f]{4}$")
FABRICANTS = {"NVIDIA", "AMD", "Intel", "autre"}
DEMARRAGES = {"uefi", "bios"}
LOGICIELS = {"steam", "heroic", "lutris", "protonplus", "protontricks", "discord",
             "sober", "polymc", "prism", "bottles", "retroarch", "obs"}
COMPOSANTS = {"plasmashell", "kwin_wayland", "kwin_x11", "Xwayland", "ksmserver",
              "kded6", "sddm", "sddm-greeter-qt6", "xdg-desktop-portal-kde",
              "systemsettings", "dolphin", "konsole", "discover", "calamares", "autre"}
PILOTE_RE = re.compile(r"^[a-z0-9_-]{1,32}$")


class Invalide(ValueError):
    pass


# --- validation -------------------------------------------------------------

def texte(v, longueur, vide=True):
    if v is None and vide:
        return ""
    if not isinstance(v, str):
        raise Invalide("texte attendu")
    v = "".join(c for c in v if c.isprintable()).strip()
    return v[:longueur]


def entier(v, mini, maxi):
    if isinstance(v, bool) or not isinstance(v, int) or not mini <= v <= maxi:
        raise Invalide("entier hors limites")
    return v


def valider(rapport):
    """Retourne (id, données nettoyées) ou lève Invalide."""
    if not isinstance(rapport, dict) or rapport.get("schema") != SCHEMA:
        raise Invalide("schéma inconnu")
    ident = rapport.get("id")
    if not isinstance(ident, str) or not ID_RE.match(ident):
        raise Invalide("identifiant invalide")
    mat = rapport.get("materiel") or {}
    usage = rapport.get("usage") or {}
    plantages = rapport.get("plantages_7j") or {}
    if not all(isinstance(x, dict) for x in (mat, usage, plantages)):
        raise Invalide("structure invalide")

    gpus = []
    for g in (mat.get("gpu") or [])[:4]:
        if not isinstance(g, dict):
            raise Invalide("gpu invalide")
        fab = g.get("fabricant")
        gid = g.get("id")
        pilote = g.get("pilote")
        gpus.append({
            "fabricant": fab if fab in FABRICANTS else "autre",
            "id": gid if isinstance(gid, str) and GPU_ID_RE.match(gid) else "",
            "modele": texte(g.get("modele"), 100),
            "pilote": pilote if isinstance(pilote, str) and PILOTE_RE.match(pilote) else None,
        })

    sb = mat.get("secure_boot")
    demarrage = mat.get("demarrage")
    logiciels = usage.get("logiciels_jeu") or []
    if not isinstance(logiciels, list):
        raise Invalide("logiciels invalides")

    propre = {
        "xanaos": texte(rapport.get("xanaos"), 40),
        "systeme": texte(rapport.get("systeme"), 80),
        "noyau": texte(rapport.get("noyau"), 80),
        "materiel": {
            "processeur": texte(mat.get("processeur"), 100),
            "coeurs": entier(mat.get("coeurs") or 0, 0, 1024),
            "ram_gio": entier(mat.get("ram_gio") or 0, 0, 65536),
            "gpu": gpus,
            "demarrage": demarrage if demarrage in DEMARRAGES else None,
            "secure_boot": sb if isinstance(sb, bool) else None,
        },
        "usage": {
            "couche_jeu": usage.get("couche_jeu") is True,
            "logiciels_jeu": sorted({l for l in logiciels if l in LOGICIELS}),
            "mode_jeu_7j": entier(usage.get("mode_jeu_7j") or 0, 0, 100000),
        },
        "plantages_7j": {
            k: entier(v, 0, 100000) for k, v in plantages.items() if k in COMPOSANTS
        },
    }
    return ident, propre


# --- base de données --------------------------------------------------------

_verrou = threading.Lock()


def connexion():
    chemin = os.environ.get("XANAOS_STATS_DB", "xanaos-stats.db")
    db = sqlite3.connect(chemin, timeout=10)
    db.execute("""CREATE TABLE IF NOT EXISTS postes (
        id TEXT PRIMARY KEY,
        recu TEXT NOT NULL,          -- date du dernier rapport (jour seulement)
        pays TEXT,                   -- code ISO 3166-1, ou NULL
        donnees TEXT NOT NULL)""")
    return db


def aujourdhui():
    return datetime.date.today().isoformat()


def purge(db):
    limite = (datetime.date.today() - datetime.timedelta(days=RETENTION_JOURS)).isoformat()
    with db:
        return db.execute("DELETE FROM postes WHERE recu < ?", (limite,)).rowcount


_geoip = None


def pays(ip):
    """Pays de l'adresse IP (jamais conservée), si une base GeoIP est fournie."""
    global _geoip
    chemin = os.environ.get("XANAOS_STATS_GEOIP")
    if not chemin or not ip:
        return None
    try:
        if _geoip is None:
            import maxminddb  # python3-maxminddb
            _geoip = maxminddb.open_database(chemin)
        info = _geoip.get(ip) or {}
        code = (info.get("country") or {}).get("iso_code")
        return code if isinstance(code, str) and re.match(r"^[A-Z]{2}$", code) else None
    except Exception:  # base absente ou illisible : pas de pays
        return None


def enregistrer(db, ident, donnees, code_pays):
    with _verrou, db:
        db.execute("""INSERT INTO postes (id, recu, pays, donnees) VALUES (?, ?, ?, ?)
                      ON CONFLICT(id) DO UPDATE SET recu = excluded.recu,
                      pays = excluded.pays, donnees = excluded.donnees""",
                   (ident, aujourdhui(), code_pays, json.dumps(donnees, ensure_ascii=False)))


def effacer(db, ident):
    with _verrou, db:
        return db.execute("DELETE FROM postes WHERE id = ?", (ident,)).rowcount


# --- agrégats publics -------------------------------------------------------

def tranche_ram(gio):
    for borne in (4, 8, 16, 32, 64):
        if gio <= borne:
            return f"≤ {borne} Gio"
    return "> 64 Gio"


def resume(db):
    limite = (datetime.date.today() - datetime.timedelta(days=ACTIFS_JOURS)).isoformat()
    lignes = db.execute("SELECT pays, donnees FROM postes WHERE recu >= ?", (limite,)).fetchall()
    total = len(lignes)
    compteurs = {k: {} for k in ("versions", "fabricants_gpu", "pilotes_gpu", "ram",
                                 "demarrage", "secure_boot", "couche_jeu",
                                 "logiciels_jeu", "pays")}
    plantages = {}
    postes_plantage = {}
    mode_jeu = 0

    def compter(cle, valeur):
        compteurs[cle][valeur] = compteurs[cle].get(valeur, 0) + 1

    for code_pays, brut in lignes:
        d = json.loads(brut)
        m, u = d["materiel"], d["usage"]
        compter("versions", d["xanaos"] or "inconnue")
        for fab in sorted({g["fabricant"] for g in m["gpu"]}) or ["aucun"]:
            compter("fabricants_gpu", fab)
        for pil in sorted({g["pilote"] or "aucun" for g in m["gpu"]}):
            compter("pilotes_gpu", pil)
        compter("ram", tranche_ram(m["ram_gio"]))
        compter("demarrage", m["demarrage"] or "inconnu")
        compter("secure_boot", {True: "activé", False: "désactivé"}.get(m["secure_boot"], "inconnu"))
        compter("couche_jeu", "oui" if u["couche_jeu"] else "non")
        for l in u["logiciels_jeu"]:
            compter("logiciels_jeu", l)
        compter("pays", code_pays or "inconnu")
        mode_jeu += 1 if u["mode_jeu_7j"] > 0 else 0
        for comp, n in d["plantages_7j"].items():
            plantages[comp] = plantages.get(comp, 0) + n
            postes_plantage[comp] = postes_plantage.get(comp, 0) + (1 if n else 0)

    def anonymiser(table):
        """Regroupe les valeurs portées par moins de SEUIL_ANONYMAT postes."""
        sortie, autres = {}, 0
        for k, v in sorted(table.items(), key=lambda kv: -kv[1]):
            if v >= SEUIL_ANONYMAT:
                sortie[k] = v
            else:
                autres += v
        if autres:
            sortie["autres"] = autres
        return sortie

    return {
        "genere_le": aujourdhui(),
        "periode_jours": ACTIFS_JOURS,
        "postes_actifs": total if total >= SEUIL_ANONYMAT else 0,
        "seuil_anonymat": SEUIL_ANONYMAT,
        **({k: anonymiser(v) for k, v in compteurs.items()} if total >= SEUIL_ANONYMAT else {}),
        **({"mode_jeu_utilise": mode_jeu,
            "plantages_7j": {c: {"plantages": plantages[c], "postes": postes_plantage[c]}
                             for c in sorted(plantages) if postes_plantage[c] >= SEUIL_ANONYMAT}}
           if total >= SEUIL_ANONYMAT else {}),
    }


# --- WSGI -------------------------------------------------------------------

def reponse(start, code, corps=None, entetes=()):
    textes = {200: "OK", 204: "No Content", 400: "Bad Request", 404: "Not Found",
              405: "Method Not Allowed", 413: "Payload Too Large", 415: "Unsupported Media Type"}
    donnees = b"" if corps is None else json.dumps(corps, ensure_ascii=False).encode()
    h = [("Content-Type", "application/json; charset=utf-8"),
         ("Content-Length", str(len(donnees))),
         ("Cache-Control", "no-store"), *entetes]
    start(f"{code} {textes.get(code, '')}", h)
    return [donnees]


def application(environ, start):
    methode = environ.get("REQUEST_METHOD", "GET")
    chemin = environ.get("PATH_INFO", "/")
    db = connexion()
    try:
        if chemin == "/v1/sante":
            return reponse(start, 200, {"ok": True})

        if chemin == "/v1/resume":
            if methode != "GET":
                return reponse(start, 405)
            origine = os.environ.get("XANAOS_STATS_ORIGIN")
            cors = [("Access-Control-Allow-Origin", origine)] if origine else []
            return reponse(start, 200, resume(db), cors)

        if chemin == "/v1/rapport":
            if methode != "POST":
                return reponse(start, 405)
            if not environ.get("CONTENT_TYPE", "").startswith("application/json"):
                return reponse(start, 415)
            try:
                taille = int(environ.get("CONTENT_LENGTH") or 0)
            except ValueError:
                taille = 0
            if taille <= 0 or taille > TAILLE_MAX:
                return reponse(start, 413 if taille > TAILLE_MAX else 400)
            try:
                rapport = json.loads(environ["wsgi.input"].read(taille))
                ident, donnees = valider(rapport)
            except (ValueError, KeyError, TypeError) as e:
                return reponse(start, 400, {"erreur": str(e)[:100]})
            # Derrière nginx : X-Real-IP posé par le proxy. Utilisée ici pour
            # le pays, puis oubliée (rien n'est journalisé).
            ip = environ.get("HTTP_X_REAL_IP") or environ.get("REMOTE_ADDR")
            enregistrer(db, ident, donnees, pays(ip))
            return reponse(start, 204)

        if chemin.startswith("/v1/rapport/"):
            if methode != "DELETE":
                return reponse(start, 405)
            ident = chemin.rsplit("/", 1)[1]
            if not ID_RE.match(ident):
                return reponse(start, 400)
            effacer(db, ident)
            return reponse(start, 204)  # même réponse si l'identifiant est inconnu

        return reponse(start, 404)
    finally:
        db.close()


if __name__ == "__main__":
    if sys.argv[1:] in (["purge"], ["purger"]):
        print(f"{purge(connexion())} poste(s) supprimé(s) (sans nouvelles depuis {RETENTION_JOURS} jours).")
    elif sys.argv[1:] in (["dev-server"], ["serveur-test"]):
        from wsgiref.simple_server import make_server
        print("http://127.0.0.1:8081/v1/resume")
        make_server("127.0.0.1", 8081, application).serve_forever()
    else:
        print(__doc__)
