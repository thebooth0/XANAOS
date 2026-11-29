.PHONY: all check test packages iso iso-arm64 clean publish publish-dry-run site publish-iso hooks check-publication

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

# ISO ARM 64 bits (UEFI). Sur un PC x86 : qemu-user-static, construction lente.
iso-arm64: check
	ARCH=arm64 ./scripts/build-iso.sh

clean:
	./scripts/clean.sh

# Dépôt APT : envoie les paquets sur git.xanaos.org.
publish: check test
	./scripts/publish-packages.sh

publish-dry-run:
	./scripts/publish-packages.sh --dry-run

# Site et ISO : SITE_SERVEUR=root@xanaos-web (voir site/DEPLOIEMENT.md).
site:
	./scripts/publish-site.sh

publish-iso:
	./scripts/publish-iso.sh "$(ISO)"

# Hook pre-push local : refuse l'envoi de fichiers ou données personnelles.
hooks:
	./scripts/install-hooks.sh

# Contrôle de tout l'historique (celui que reçoivent git.xanaos.org et GitHub).
check-publication:
	python3 -I scripts/check-publication.py --all
