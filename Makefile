.PHONY: all check packages iso clean

all: iso

check:
	./scripts/check.sh

packages:
	./scripts/build-packages.sh

iso: check
	./scripts/build-iso.sh

clean:
	./scripts/clean.sh
