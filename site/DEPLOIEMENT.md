# Déploiement du site et des statistiques XanaOS

Deux conteneurs LXC Debian 13, derrière le proxy HTTPS existant :

| Conteneur | Nom DNS | Rôle | Ressources |
|---|---|---|---|
| `xanaos-web` | `xanaos.org`, `www.xanaos.org` | site statique (`site/web/`) et ISO (`/iso/`) | 1 vCPU, 512 Mio, 20 Gio + 5 Gio par ISO conservée |
| `xanaos-stats` | `stats.xanaos.org` | API de statistiques (`site/stats/`), base SQLite | 1 vCPU, 512 Mio, 4 Gio |

Pourquoi séparer : l'API reçoit des données envoyées par des milliers de
machines (entrées non fiables) et conserve une base. Si elle est saturée ou
compromise, le site et les téléchargements continuent de fonctionner, et la
base n'est pas exposée par le conteneur web. Chaque conteneur a ses propres
sauvegardes. Les conteneurs peuvent être non privilégiés.

Le dépôt APT n'a besoin d'aucun conteneur : il est servi par le registre de
paquets de `git.joycraft.fr` (voir `scripts/publish-packages.sh`).

## Proxy HTTPS en amont

Faire pointer `xanaos.org`, `www.xanaos.org` et `stats.xanaos.org` vers le
proxy, qui transmet en HTTP vers le port 80 de chaque conteneur. Pour le
pays des statistiques, le proxy doit transmettre l'IP du client
(`X-Forwarded-For`) ; dans `nginx-xanaos-stats.conf`, ajouter alors :

```nginx
set_real_ip_from <IP du proxy>;
real_ip_header X-Forwarded-For;
```

Le proxy ne doit pas non plus journaliser les requêtes vers
`stats.xanaos.org` (désactiver son journal d'accès pour ce nom), sinon la
promesse « aucune IP conservée » de `confidentialite.html` n'est pas tenue.

## Conteneur `xanaos-web`

```bash
apt install nginx rsync
install -d -o www-data /srv/xanaos/web /srv/xanaos/iso
cp nginx-xanaos-web.conf /etc/nginx/sites-available/xanaos-web
ln -s ../sites-available/xanaos-web /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx
```

Publication du site depuis le poste de développement :

```bash
make site SITE_SERVEUR=root@xanaos-web     # rsync de site/web/
```

Publication d'une ISO (copie + empreinte + mise à jour de `releases.json`) :

```bash
make publish-iso SITE_SERVEUR=root@xanaos-web ISO=out/XanaOS-….iso
```

## Conteneur `xanaos-stats`

```bash
apt install nginx gunicorn python3
# Facultatif, pour le pays : apt install python3-maxminddb
useradd --system --home /var/lib/xanaos-stats --shell /usr/sbin/nologin xanaos-stats
install -d /opt/xanaos-stats
cp xanaos_stats.py /opt/xanaos-stats/
cp xanaos-stats.service xanaos-stats-purge.service xanaos-stats-purge.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now xanaos-stats.service xanaos-stats-purge.timer
cp nginx-xanaos-stats.conf /etc/nginx/sites-available/xanaos-stats
ln -s ../sites-available/xanaos-stats /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx
curl -s http://127.0.0.1/v1/sante -H 'Host: stats.xanaos.org'   # {"ok": true}
```

### Pays (facultatif)

Télécharger une base pays au format `.mmdb`, par exemple
[DB-IP « IP to Country Lite »](https://db-ip.com/db/download/ip-to-country-lite)
(CC BY 4.0, mise à jour mensuelle ; mentionner « IP geolocation by DB-IP »
sur le site), la placer dans `/var/lib/xanaos-stats/pays.mmdb`, puis
décommenter `XANAOS_STATS_GEOIP` dans `xanaos-stats.service`. Sans base, le
pays vaut « inconnu ».

### Sauvegarde

Seul `/var/lib/xanaos-stats/xanaos-stats.db` est à sauvegarder :

```bash
sqlite3 /var/lib/xanaos-stats/xanaos-stats.db ".backup '/root/xanaos-stats-$(date +%F).db'"
```

Garder les sauvegardes au plus 180 jours, comme la base elle-même.

## Vérifications après déploiement

- `https://xanaos.org/` affiche la liste des versions ;
- `https://stats.xanaos.org/v1/resume` répond en JSON ;
- sur un poste XanaOS : `sudo xanaos-telemetry activer`, puis
  `journalctl -u xanaos-telemetry` (pas d'erreur), puis
  `sudo xanaos-telemetry desactiver` (données effacées).
