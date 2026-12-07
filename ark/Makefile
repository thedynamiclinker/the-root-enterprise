.DEFAULT_GOAL := iso

FORK ?= https://github.com/yhwhs-sacred-landfill/wnixpkgs.git
FORK_BRANCH ?= ark
UPSTREAM ?= https://github.com/NixOS/nixpkgs.git
NIXPKGS ?= $(abspath $(if $(wildcard src/nixos/default.nix),src,src/nixpkgs))

.PHONY: iso source pull clean

iso: source
	nix-build "$(NIXPKGS)/nixos" -I "nixpkgs=$(NIXPKGS)" \
		-I "nixos-config=$(CURDIR)/iso.nix" -A config.system.build.isoImage -o result
	@find -L result/iso -maxdepth 1 -name '*.iso' -print

source:
	@if test ! -d src; then \
		set -eu; \
		stage=$$(mktemp -d .src.XXXXXXXX); \
		trap 'rm -rf -- "$$stage"' EXIT; \
		git clone --depth 1 --branch "$(FORK_BRANCH)" "$(FORK)" "$$stage/nixpkgs"; \
		git -C "$$stage/nixpkgs" remote add upstream "$(UPSTREAM)"; \
		mv -T --no-clobber -- "$$stage" src; \
	fi

pull: source
	./bin/gits -C src -- pull --ff-only

clean:
	@if test -L result; then unlink result; fi
