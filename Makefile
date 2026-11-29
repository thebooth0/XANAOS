.PHONY: all check test packages iso clean publish publish-essai site publish-iso hooks verifier-publication

all: iso

check:
	./scripts/check.sh

# Tests du serveur de statistiques (site/stats).
test:
	python3 -m unittest discover -s site/stats

packages:
	./scripts/build-packages.sh

iso: check
	./scripts/build-iso.sh

clean:
	./scripts/clean.sh

# Dépôt APT : envoie les paquets (sauf xanaos-media) sur git.xanaos.org.
publish: check test
	./scripts/publish-packages.sh

publish-essai:
	./scripts/publish-packages.sh --essai

# Site et ISO : SITE_SERVEUR=root@xanaos-web (voir site/DEPLOIEMENT.md).
site:
	./scripts/publish-site.sh

publish-iso:
	./scripts/publish-iso.sh "$(ISO)"

# Hook pre-push local : refuse l'envoi de fichiers ou données personnelles.
hooks:
	./scripts/installer-hooks.sh

# Contrôle de tout l'historique (celui que reçoivent git.xanaos.org et GitHub).
verifier-publication:
	python3 -I scripts/verifier-publication.py --tout
