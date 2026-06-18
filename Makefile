# Makefile for goblins-game-lab -- convenience wrappers around the stack.
#
# Every recipe runs inside the project's Guix environment via $(RUN), so these
# work whether or not direnv has loaded the env (redundant guix-shell calls are
# cached and fast).  From Emacs: M-x projectile-compile-project (C-c p c), or
# M-x compile.
#
# Phase tags below refer to LEARNING-PLAN.md.

RUN     := guix shell -m manifest.scm --
GAME    ?= game.scm        # Hoot game entry point        (Phase 2+)
WASM    ?= game.wasm
MODULES ?= modules         # extra -L dir for hoot         (Phase 2+)
PORT    ?= 8088

.DEFAULT_GOAL := help

help: ## list targets
	@echo "goblins-game-lab:"
	@echo "  make repl            interactive Guile REPL w/ Goblins      [Phase 1]"
	@echo "  make run FILE=x.scm  run a Guile script in the env          [any]"
	@echo "  make env             show resolved tool versions"
	@echo "  make wasm            compile $(GAME) -> $(WASM) (+bundle)   [Phase 2+]"
	@echo "  make serve           Hoot dev server on :$(PORT)           [Phase 2+]"
	@echo "  make bundle          zip the game for upload               [Phase 2+]"
	@echo "  make clean           remove build artifacts"

repl: ## interactive Guile REPL (Goblins on the load path)
	@$(RUN) guile

run: ## run an arbitrary Guile file: make run FILE=server.scm
	@test -n "$(FILE)" || { echo "usage: make run FILE=path.scm"; exit 2; }
	@$(RUN) guile -L . $(FILE)

env: ## print tool versions in the project env
	@$(RUN) sh -c 'guile --version | head -1; printf "hoot "; hoot --version 2>/dev/null | head -1; guile -c "(use-modules (goblins)) (display \"goblins: loads OK\n\")"'

wasm: ## compile the Hoot game to WebAssembly
	@test -f $(GAME) || { echo "no $(GAME) yet -- create it in Phase 2"; exit 2; }
	$(RUN) hoot compile -L $(MODULES) -L . --bundle -o $(WASM) $(GAME)

serve: ## Hoot dev web server (serves cwd; browser REPL proxy)
	$(RUN) hoot server -p $(PORT)

bundle: wasm ## zip everything for itch.io etc.
	rm -f game.zip
	$(RUN) zip game.zip -r assets/ *.js *.css *.wasm index.html

clean: ## remove build artifacts
	rm -f *.wasm *.zip reflect.js reflect.wasm wtf8.wasm

.PHONY: help repl run env wasm serve bundle clean
