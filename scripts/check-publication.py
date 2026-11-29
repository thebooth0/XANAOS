#!/usr/bin/python3
"""Vérifie qu'aucun fichier ou donnée personnelle n'est publié dans le dépôt XanaOS.

Le dépôt git.xanaos.org est public et recopié sur GitHub : tout ce qui y est
poussé devient public. Ce script examine les commits envoyés et REFUSE la
publication en cas de problème bloquant.

  check-publication.py --hook             hook pre-receive (serveur Gitea)
  check-publication.py --pre-push R URL   hook pre-push (poste local)
  check-publication.py --range A..B       vérifier une plage de commits
  check-publication.py --all              vérifier tout l'historique

Bloquant :
  - fichiers sensibles par leur nom : clés privées, .env, historiques de
    shell, profils de navigateur, trousseaux, bases de données, journaux,
    images disque et ISO, vidages mémoire et rapports de plantage ;
  - contenu : clé privée, chemin /home/<vrai compte>, identifiant personnel
    de la liste privée (e-mail, nom, téléphone…), secret détecté par gitleaks ;
  - fichier de plus de 10 Mio hors Git LFS ;
  - auteur ou committer correspondant à un identifiant personnel.
Avertissement (non bloquant) : adresse IP privée, e-mail personnel inconnu.

Identifiants personnels (jamais dans le dépôt public, un par ligne) :
  serveur : /etc/xanaos/publication/identifiants
  poste   : ~/.config/xanaos/identifiants-publication
Exceptions (« chemin:règle[:détail] », expressions régulières, un par ligne) :
  serveur : /etc/xanaos/publication/exceptions
  poste   : ~/.config/xanaos/exceptions-publication
"""
import fnmatch
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

ZERO = "0" * 40
TAILLE_MAX = 10 * 1024 * 1024        # hors LFS
TAILLE_ANALYSE = 2 * 1024 * 1024      # au-delà, le contenu n'est pas lu
LFS = b"version https://git-lfs.github.com/spec/v1"

# Noms de fichiers sensibles (motifs glob sur le chemin complet, insensibles à la casse).
CHEMINS_INTERDITS = {
    "secret-env": ["*.env", ".env", "*/.env", ".env.*", "*/.env.*"],
    "cle-privee": ["*id_rsa", "*id_dsa", "*id_ecdsa", "*id_ed25519", "*.pem", "*.key", "*.p12",
                   "*.pfx", "*.jks", "*.keystore", "*.ppk", "*.ovpn", "*/.ssh/*", ".ssh/*",
                   "*/.gnupg/*", ".gnupg/*", "*secring*", "*.gpg"],
    "identifiants": ["*.git-credentials", "*.netrc", "*credentials.json", "*/secrets.*", "secrets.*",
                     "*.kdbx", "*.kdb", "*.tfstate", "*.tfstate.*", "*/kwalletd/*", "*.kwl"],
    "historique": ["*.bash_history", "*.zsh_history", "*.python_history", "*.mysql_history",
                   "*.psql_history", "*.lesshst", "*.viminfo", "*.node_repl_history"],
    "navigateur": ["*cookies.sqlite*", "*logins.json", "*key4.db", "*key3.db", "*places.sqlite*",
                   "*/Login Data", "*/Cookies", "*/Local State", "*formhistory.sqlite"],
    "base-de-donnees": ["*.sqlite", "*.sqlite3", "*.db", "*/analytics.json", "*.sql.gz", "*dump.sql"],
    "journal": ["*.log", "*.journal"],
    "image-disque": ["*.iso", "*.qcow2", "*.img", "*.vdi", "*.vmdk", "*.vhd", "*.vhdx", "*.squashfs"],
    "plantage": ["core", "*/core", "core.[0-9]*", "*/core.[0-9]*", "*.dmp", "*.crash",
                 "*.coredump", "*Bug *.txt", "*bug*plasma*.txt"],
    "dossier-perso": ["home/*", "*/Bureau/*", "*/Desktop/*", "*/Téléchargements/*", "*/Downloads/*"],
}
CHEMINS_PERMIS = ["*.env.example", "*/.env.example", "*.env.sample"]

CLE_PRIVEE = re.compile(rb"-----BEGIN (?:[A-Z0-9]+ )?PRIVATE KEY(?: BLOCK)?-----")
CHEMIN_HOME = re.compile(rb"/home/([A-Za-z_][A-Za-z0-9_.-]{1,31})(?=[/\s\"'`:;,)]|$)")
# Comptes génériques ou d'exemple autorisés dans /home/<compte>.
COMPTES_GENERIQUES = {b"liveuser", b"user", b"utilisateur", b"git", b"alice", b"bob", b"un-nom",
                      b"__USERNAME__", b"username", b"nom", b"exemple", b"example", b"xanaos"}
IP_PRIVEE = re.compile(rb"(?<![\d.])(?:10\.\d{1,3}|172\.(?:1[6-9]|2\d|3[01])|192\.168)\.\d{1,3}\.\d{1,3}(?![\d.])")
EMAIL_PERSO = re.compile(rb"[A-Za-z0-9._%+-]+@(?:gmail|googlemail|hotmail|outlook|live|yahoo|icloud|"
                         rb"protonmail|proton|free|orange|wanadoo|sfr|laposte|gmx|aol)\.[a-z.]{2,6}", re.I)


def git(*args, entree=None):
    r = subprocess.run(["git", *args], input=entree, capture_output=True)
    if r.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} : {r.stderr.decode(errors='replace').strip()}")
    return r.stdout


def lire_liste(*chemins):
    lignes = []
    for c in chemins:
        c = os.path.expanduser(c)
        if os.path.isfile(c):
            with open(c, encoding="utf-8") as f:
                lignes += [l.strip() for l in f if l.strip() and not l.lstrip().startswith("#")]
    return lignes


IDENTIFIANTS = [i.lower().encode() for i in lire_liste("/etc/xanaos/publication/identifiants",
                                                      "~/.config/xanaos/identifiants-publication")]
EXCEPTIONS = []
for ligne in lire_liste("/etc/xanaos/publication/exceptions", "~/.config/xanaos/exceptions-publication"):
    morceaux = ligne.split(":", 2)
    if len(morceaux) < 2:
        continue
    try:
        EXCEPTIONS.append((re.compile(morceaux[0] or ".*"), morceaux[1],
                           re.compile(morceaux[2]) if len(morceaux) == 3 else None))
    except re.error:
        pass


class Rapport:
    def __init__(self):
        self.bloquants, self.avertissements = [], []

    def ajouter(self, bloquant, regle, chemin, detail, commit=""):
        if any(r == regle and p.search(chemin) and (d is None or d.search(detail))
               for p, r, d in EXCEPTIONS):
            return
        ligne = (regle, chemin, detail, commit[:10])
        cible = self.bloquants if bloquant else self.avertissements
        if ligne not in cible:
            cible.append(ligne)


def correspond(chemin, motifs):
    c = chemin.lower()
    return any(fnmatch.fnmatchcase(c, m.lower()) for m in motifs)


def verifier_chemin(rapport, chemin, commit):
    if correspond(chemin, CHEMINS_PERMIS):
        return
    for regle, motifs in CHEMINS_INTERDITS.items():
        if correspond(chemin, motifs):
            rapport.ajouter(True, regle, chemin, "nom de fichier sensible", commit)
            return


def masquer(valeur):
    v = valeur.decode(errors="replace")
    return v if len(v) <= 6 else v[:3] + "…" + v[-2:]


def verifier_contenu(rapport, chemin, donnees, commit):
    if donnees.startswith(LFS):
        return                                   # pointeur LFS : le fichier est vérifié par son nom
    if len(donnees) > TAILLE_MAX:
        rapport.ajouter(True, "gros-fichier", chemin, f"{len(donnees) // 1048576} Mio hors Git LFS", commit)
    extrait = donnees[:TAILLE_ANALYSE]
    if CLE_PRIVEE.search(extrait):
        rapport.ajouter(True, "cle-privee", chemin, "bloc de clé privée", commit)
    if b"\0" in extrait[:8000]:
        return                                   # binaire : pas d'analyse de texte
    bas = extrait.lower()
    for ident in IDENTIFIANTS:
        if ident in bas:
            rapport.ajouter(True, "identifiant-perso", chemin, f"« {masquer(ident)} »", commit)
    for m in CHEMIN_HOME.finditer(extrait):
        if m.group(1) not in COMPTES_GENERIQUES and not m.group(1).startswith(b"$"):
            rapport.ajouter(True, "chemin-perso", chemin, f"/home/{m.group(1).decode(errors='replace')}", commit)
    for m in set(IP_PRIVEE.findall(extrait)):
        rapport.ajouter(False, "ip-privee", chemin, m.decode(), commit)
    for m in set(EMAIL_PERSO.findall(extrait)):
        rapport.ajouter(False, "email", chemin, masquer(m), commit)


def verifier_meta(rapport, commit):
    meta = git("show", "-s", "--format=%an <%ae>%n%cn <%ce>", commit).lower()
    for ident in IDENTIFIANTS:
        if ident in meta:
            rapport.ajouter(True, "auteur-perso", "(métadonnées du commit)", f"« {masquer(ident)} »", commit)


def commits_de(plages):
    vus, liste = set(), []
    for plage in plages:
        for c in git("rev-list", "--reverse", *plage).decode().split():
            if c not in vus:
                vus.add(c)
                liste.append(c)
    return liste


def analyser(plages, avec_gitleaks=True):
    rapport = Rapport()
    commits = commits_de(plages)
    blobs = {}
    for c in commits:
        verifier_meta(rapport, c)
        sortie = git("diff-tree", "-r", "-z", "--no-commit-id", "--root", "-M", "--diff-filter=AMRC", c)
        champs = sortie.split(b"\0")
        i = 0
        while i < len(champs) - 1:
            entete = champs[i].decode()
            if not entete.startswith(":"):
                i += 1
                continue
            _, _, _, sha, statut = entete[1:].split(" ")
            chemin = champs[i + (2 if statut[0] in "RC" else 1)].decode(errors="replace")
            i += 3 if statut[0] in "RC" else 2
            verifier_chemin(rapport, chemin, c)
            blobs.setdefault(sha, (chemin, c))
    # Contenus, en un seul appel à git cat-file.
    if blobs:
        shas = list(blobs)
        sortie = git("cat-file", "--batch", entree=("\n".join(shas) + "\n").encode())
        pos = 0
        for sha in shas:
            fin = sortie.index(b"\n", pos)
            entete = sortie[pos:fin].split()
            taille = int(entete[2]) if len(entete) == 3 else 0
            donnees = sortie[fin + 1:fin + 1 + taille]
            pos = fin + 1 + taille + 1
            chemin, c = blobs[sha]
            verifier_contenu(rapport, chemin, donnees, c)
    if avec_gitleaks and commits:
        lancer_gitleaks(rapport, plages)
    return rapport, len(commits)


def lancer_gitleaks(rapport, plages):
    if not shutil.which("gitleaks"):
        rapport.ajouter(False, "gitleaks", "(outil)", "gitleaks absent : détection de secrets limitée")
        return
    for plage in plages:
        opts = " ".join(plage)
        with tempfile.NamedTemporaryFile(suffix=".json") as f:
            r = subprocess.run(["gitleaks", "detect", "--source", ".", "--log-opts", opts, "--redact",
                                "--no-banner", "--exit-code", "0", "--report-format", "json",
                                "--report-path", f.name], capture_output=True)
            try:
                resultats = json.load(open(f.name)) if os.path.getsize(f.name) else []
            except (ValueError, OSError):
                resultats = []
            if r.returncode not in (0, 1) and not resultats:
                rapport.ajouter(False, "gitleaks", "(outil)", r.stderr.decode(errors="replace").strip()[:200])
            for res in resultats:
                rapport.ajouter(True, "secret", res.get("File", "?"),
                                f"{res.get('RuleID', 'secret')} (ligne {res.get('StartLine', '?')})",
                                res.get("Commit", ""))


def afficher(rapport, nb):
    sortie = sys.stderr
    if rapport.avertissements:
        print(f"⚠  Vérification de publication : {len(rapport.avertissements)} avertissement(s)", file=sortie)
        for regle, chemin, detail, c in rapport.avertissements[:30]:
            print(f"   [{regle}] {chemin} : {detail}" + (f" ({c})" if c else ""), file=sortie)
    if rapport.bloquants:
        print("✖  PUBLICATION REFUSÉE : données personnelles ou sensibles détectées.", file=sortie)
        for regle, chemin, detail, c in rapport.bloquants[:50]:
            print(f"   [{regle}] {chemin} : {detail}" + (f" (commit {c})" if c else ""), file=sortie)
        print("   Retirez ces fichiers de l'historique (git rm, git commit --amend ou git rebase -i),\n"
              "   ou ajoutez une exception justifiée par l'administrateur.", file=sortie)
        return 1
    print(f"✔  Vérification de publication : {nb} commit(s) sans donnée personnelle détectée.", file=sortie)
    return 0


def plages_hook():
    """Lignes « ancien nouveau ref » (pre-receive) → plages de commits nouveaux."""
    plages = []
    for ligne in sys.stdin.read().splitlines():
        if not ligne.strip():
            continue
        ancien, nouveau, ref = ligne.split()
        if nouveau == ZERO:
            continue                              # suppression de branche
        if ancien == ZERO:
            plages.append([nouveau, "--not", "--all"])
        else:
            plages.append([f"{ancien}..{nouveau}"])
    return plages


def plages_pre_push():
    """Lignes « ref_locale sha_local ref_distante sha_distant » (pre-push)."""
    plages = []
    for ligne in sys.stdin.read().splitlines():
        if not ligne.strip():
            continue
        _, local, _, distant = ligne.split()
        if local == ZERO:
            continue
        if distant == ZERO:
            plages.append([local, "--not", "--remotes"])
        else:
            plages.append([f"{distant}..{local}"])
    return plages


def main():
    args = sys.argv[1:]
    if not args or args[0] in ("-h", "--help"):
        print(__doc__)
        return 0
    if args[0] == "--hook":
        plages = plages_hook()
    elif args[0] == "--pre-push":
        plages = plages_pre_push()
    elif args[0] in ("--range", "--plage") and len(args) == 2:
        plages = [[args[1]]]
    elif args[0] in ("--all", "--tout"):
        plages = [["--all"]]
    else:
        print(__doc__, file=sys.stderr)
        return 2
    if not plages:
        return 0
    try:
        rapport, nb = analyser(plages)
    except RuntimeError as e:
        print(f"✖  Vérification de publication impossible : {e}", file=sys.stderr)
        return 1                                  # en cas de doute, on ne publie pas
    return afficher(rapport, nb)


if __name__ == "__main__":
    sys.exit(main())
