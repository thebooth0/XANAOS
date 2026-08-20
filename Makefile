.DEFAULT_GOAL := help

.PHONY: help prepare build check clean release

help:
	@printf '%s\n' \
		'make prepare  Télécharge CachyOS et applique XanaOS' \
		'make build    Construit l ISO (Arch/CachyOS x86_64 requis)' \
		'make check    Vérifie les scripts et les fichiers locaux' \
		'make release  Publie une ISO avec VERSION=, ISO= et CHANNEL=' \
		'make clean    Supprime uniquement le clone amont et les sorties locales'

prepare:
	@./scripts/prepare.sh

build:
	@./scripts/build.sh

check:
	@./scripts/check.sh

release:
	@test -n "$(VERSION)" || { printf '%s\n' 'VERSION est requis (ex. v0.1-dev-20260818-1907)' >&2; exit 2; }
	@test -n "$(ISO)" || { printf '%s\n' 'ISO est requis (ex. out/XanaOS-...iso)' >&2; exit 2; }
	@./scripts/publish-release.sh "$(VERSION)" "$(ISO)" "$(or $(CHANNEL),prerelease)"

clean:
	@./scripts/clean.sh
