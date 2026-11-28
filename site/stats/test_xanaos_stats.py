"""Tests du serveur de statistiques : python3 -m unittest discover site/stats"""
import importlib.machinery
import importlib.util
import io
import json
import os
import pathlib
import tempfile
import unittest
import uuid

import sys

sys.dont_write_bytecode = True  # pas de __pycache__ dans packages/ (client importé)

import xanaos_stats as s  # noqa: E402

RACINE = pathlib.Path(__file__).resolve().parents[2]
CLIENT = RACINE / "packages/xanaos-telemetry/usr/bin/xanaos-telemetry"


def appel(methode, chemin, corps=None, ip="203.0.113.7", type_contenu="application/json"):
    donnees = b"" if corps is None else (corps if isinstance(corps, bytes) else json.dumps(corps).encode())
    environ = {
        "REQUEST_METHOD": methode, "PATH_INFO": chemin,
        "CONTENT_TYPE": type_contenu, "CONTENT_LENGTH": str(len(donnees)),
        "wsgi.input": io.BytesIO(donnees), "REMOTE_ADDR": "127.0.0.1",
        "HTTP_X_REAL_IP": ip,
    }
    etat = {}
    sortie = b"".join(s.application(environ, lambda st, h: etat.update(code=int(st.split()[0]), h=dict(h))))
    return etat["code"], (json.loads(sortie) if sortie else None), etat["h"]


def rapport(**modifs):
    r = {
        "schema": 1, "id": str(uuid.uuid4()), "xanaos": "0.2.0~dev2",
        "systeme": "XanaOS 0.2 (Debian 13 trixie)", "noyau": "6.12.118+deb13-amd64",
        "materiel": {"processeur": "AMD Ryzen 7 3800X", "coeurs": 16, "ram_gio": 47,
                     "gpu": [{"fabricant": "NVIDIA", "id": "10de:2507",
                              "modele": "GA106 [Geforce RTX 3050]", "pilote": "nvidia"}],
                     "demarrage": "uefi", "secure_boot": False},
        "usage": {"couche_jeu": True, "logiciels_jeu": ["steam", "heroic"], "mode_jeu_7j": 2},
        "plantages_7j": {"plasmashell": 3},
    }
    r.update(modifs)
    return r


class TestServeur(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        os.environ["XANAOS_STATS_DB"] = os.path.join(self.tmp.name, "t.db")
        os.environ.pop("XANAOS_STATS_GEOIP", None)

    def tearDown(self):
        self.tmp.cleanup()

    def lignes(self):
        db = s.connexion()
        try:
            return db.execute("SELECT id, recu, pays, donnees FROM postes").fetchall()
        finally:
            db.close()

    def test_rapport_enregistre_sans_ip(self):
        code, _, _ = appel("POST", "/v1/rapport", rapport())
        self.assertEqual(code, 204)
        (ligne,) = self.lignes()
        self.assertNotIn("203.0.113.7", json.dumps(ligne))
        self.assertIsNone(ligne[2])  # pas de base GeoIP : pas de pays

    def test_un_seul_rapport_par_poste(self):
        r = rapport()
        appel("POST", "/v1/rapport", r)
        r["usage"]["mode_jeu_7j"] = 9
        appel("POST", "/v1/rapport", r)
        (ligne,) = self.lignes()
        self.assertEqual(json.loads(ligne[3])["usage"]["mode_jeu_7j"], 9)

    def test_champs_inconnus_ignores(self):
        r = rapport(nom_utilisateur="alice")
        r["materiel"]["adresse_mac"] = "00:11:22:33:44:55"
        r["plantages_7j"]["/home/alice/secret"] = 1
        self.assertEqual(appel("POST", "/v1/rapport", r)[0], 204)
        brut = self.lignes()[0][3]
        for interdit in ("alice", "adresse_mac", "00:11"):
            self.assertNotIn(interdit, brut)

    def test_rejets(self):
        self.assertEqual(appel("POST", "/v1/rapport", rapport(id="pas-un-uuid"))[0], 400)
        self.assertEqual(appel("POST", "/v1/rapport", rapport(schema=99))[0], 400)
        self.assertEqual(appel("POST", "/v1/rapport", b"{pas du json")[0], 400)
        self.assertEqual(appel("POST", "/v1/rapport", b"x" * (s.TAILLE_MAX + 1))[0], 413)
        self.assertEqual(appel("POST", "/v1/rapport", rapport(), type_contenu="text/plain")[0], 415)
        r = rapport()
        r["materiel"]["coeurs"] = -1
        self.assertEqual(appel("POST", "/v1/rapport", r)[0], 400)
        self.assertEqual(appel("GET", "/v1/rapport")[0], 405)
        self.assertEqual(appel("GET", "/ailleurs")[0], 404)
        self.assertEqual(self.lignes(), [])

    def test_effacement(self):
        r = rapport()
        appel("POST", "/v1/rapport", r)
        self.assertEqual(appel("DELETE", f"/v1/rapport/{r['id']}")[0], 204)
        self.assertEqual(self.lignes(), [])
        self.assertEqual(appel("DELETE", f"/v1/rapport/{uuid.uuid4()}")[0], 204)
        self.assertEqual(appel("DELETE", "/v1/rapport/../../etc")[0], 400)

    def test_resume_masque_petits_groupes(self):
        for _ in range(s.SEUIL_ANONYMAT - 1):
            appel("POST", "/v1/rapport", rapport())
        code, res, _ = appel("GET", "/v1/resume")
        self.assertEqual(code, 200)
        self.assertEqual(res["postes_actifs"], 0)
        self.assertNotIn("versions", res)

        appel("POST", "/v1/rapport", rapport())
        r = rapport()
        r["materiel"]["gpu"][0]["fabricant"] = "AMD"  # un seul poste AMD
        appel("POST", "/v1/rapport", r)
        res = appel("GET", "/v1/resume")[1]
        self.assertEqual(res["postes_actifs"], s.SEUIL_ANONYMAT + 1)
        self.assertEqual(res["fabricants_gpu"], {"NVIDIA": s.SEUIL_ANONYMAT, "autres": 1})
        self.assertEqual(res["plantages_7j"]["plasmashell"]["postes"], s.SEUIL_ANONYMAT + 1)
        self.assertEqual(res["logiciels_jeu"]["steam"], s.SEUIL_ANONYMAT + 1)

    def test_purge(self):
        appel("POST", "/v1/rapport", rapport())
        db = s.connexion()
        with db:
            db.execute("UPDATE postes SET recu = '2000-01-01'")
        self.assertEqual(s.purger(db), 1)
        db.close()
        self.assertEqual(self.lignes(), [])

    def test_cors(self):
        os.environ["XANAOS_STATS_ORIGIN"] = "https://xanaos.org"
        try:
            h = appel("GET", "/v1/resume")[2]
            self.assertEqual(h["Access-Control-Allow-Origin"], "https://xanaos.org")
        finally:
            del os.environ["XANAOS_STATS_ORIGIN"]

    @unittest.skipUnless(CLIENT.exists(), "client xanaos-telemetry absent")
    def test_rapport_du_vrai_client(self):
        """Le rapport collecté par xanaos-telemetry sur cette machine est accepté tel quel."""
        chargeur = importlib.machinery.SourceFileLoader("client_telemetry", str(CLIENT))
        spec = importlib.util.spec_from_loader("client_telemetry", chargeur)
        client = importlib.util.module_from_spec(spec)
        chargeur.exec_module(client)
        r = client.collecter(str(uuid.uuid4()))
        self.assertEqual(appel("POST", "/v1/rapport", r)[0], 204)
        _, propre = s.valider(r)
        self.assertEqual(propre["materiel"], r["materiel"])
        self.assertEqual(propre["usage"], r["usage"])


if __name__ == "__main__":
    unittest.main()
