# Vie privée

[← Documentation](README.md) · [English](en/privacy.md)

## Le système n’envoie rien par défaut

XanaOS propose des statistiques anonymes (version, matériel, usage, plantages)
pour orienter le développement. Elles sont **désactivées tant qu’un
administrateur ne les a pas explicitement autorisées** : la question est posée
une fois à la première connexion, et sans réponse rien n’est envoyé. La
session Live n’envoie jamais rien.

```bash
xanaos-telemetry status            # état de l'envoi
xanaos-telemetry preview           # données exactes qui seraient envoyées
sudo xanaos-telemetry enable       # autoriser l'envoi (hebdomadaire)
sudo xanaos-telemetry disable      # arrêter et effacer les données déjà envoyées
```

L’identifiant envoyé est aléatoire : ce n’est pas le `machine-id`. Le serveur
ne conserve pas les adresses IP. Le détail des données et leur durée de
conservation sont publiés sur <https://xanaos.org/confidentialite.php>, et le
code du serveur est dans [`site/stats/`](../site/stats/).

## Autres connexions

- **Firefox ESR** est livré avec le contenu sponsorisé désactivé.
- Les **mises à jour** contactent les dépôts Debian, `git.xanaos.org` et
  Flathub, comme toute distribution.
- **XANA**, les pilotes NVIDIA et les logiciels de jeu ne sont téléchargés que
  si vous l’acceptez.
