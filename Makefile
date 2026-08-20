.DEFAULT_GOAL := help

.PHONY: help prepare build check clean

help:
	@printf '%s\n' \
		'make prepare  Télécharge CachyOS et applique XanaOS' \
		'make build    Construit l ISO (Arch/CachyOS x86_64 requis)' \
		'make check    Vérifie les scripts et les fichiers locaux' \
		'make clean    Supprime uniquement le clone amont et les sorties locales'

prepare:
	@./scripts/prepare.sh

build:
	@./scripts/build.sh

check:
	@./scripts/check.sh

clean:
	@./scripts/clean.sh
