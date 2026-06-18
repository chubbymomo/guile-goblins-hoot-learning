;;; Development environment for the goblins-game-lab.
;;; Use it with:   guix shell -m manifest.scm
;;; or, to materialize a persistent profile (used by the Geiser wrapper):
;;;   guix package -p .guix-profile -m manifest.scm
;;;
;;; Provides everything for REPL exploration (Phases 1+) and for building the
;;; Hoot browser game (Phase 2+): Guile, Goblins, Hoot (+ the `hoot` CLI),
;;; Fibers, GnuTLS and WebSocket for OCapN networking, plus make/zip to build
;;; and bundle the wasm.

(specifications->manifest
 (list "guile"            ; 3.0.11 — matches the system Guile
       "guile-goblins"    ; the actor / ocap framework
       "guile-hoot"       ; Guile -> WebAssembly toolchain + `hoot` CLI
       "guile-fibers"     ; vat event loop / async
       "guile-gnutls"     ; TLS for the WebSocket netlayer
       "guile-websocket"  ; OCapN WebSocket transport
       "make"             ; build the template
       "zip"))            ; bundle for itch.io etc.
