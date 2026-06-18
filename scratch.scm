;;; scratch.scm --- First Goblins REPL session  -*- geiser-scheme-implementation: guile -*-
;;;
;;; HOW TO USE THIS FILE
;;; 1. Open it in Emacs (envrc loads the project env automatically).
;;; 2. M-x geiser  (or C-c C-z) to start a Guile REPL.
;;; 3. Eval forms top-to-bottom: point at a form and press
;;;       C-x C-e   -> eval the form before point
;;;       C-M-x     -> eval the whole top-level definition point is inside
;;;       C-c C-b   -> eval the entire buffer
;;;
;;; Read the comments as you go. The whole point of Phase 1 is to FEEL the
;;; actor model, not memorize it. Poke at things.

(use-modules (goblins)
             (ice-9 format))


;;; ---------------------------------------------------------------------------
;;; 0. A vat to live in
;;; ---------------------------------------------------------------------------
;; Actors run inside a "vat" (an event loop). `define-vat-run` makes a fresh vat
;; and gives us a helper -- `vrun` -- to run code inside it. Spawning and
;; messaging actors must happen within the vat, so we wrap those in `(vrun ...)`.

(define-vat-run vrun)


;;; ---------------------------------------------------------------------------
;;; 1. A greeter -- spawn + synchronous call ($)
;;; ---------------------------------------------------------------------------
;; An actor is made by a CONSTRUCTOR (conventionally named with a ^ prefix).
;; The constructor's FIRST argument is always `bcom` ("become"); the rest are
;; the actor's initial state. It returns the actor's BEHAVIOR -- a procedure
;; that handles incoming messages.

(define (^greeter bcom my-name)
  (lambda (your-name)
    (format #f "Hello ~a, I'm ~a!" your-name my-name)))

;; Spawn one (inside the vat) and keep the reference around:
(define alice (vrun (spawn ^greeter "Alice")))

;; `$` is a SYNCHRONOUS call -- send a message, get the return value right back.
;; Eval this; it should return "Hello Bob, I'm Alice!"
(vrun ($ alice "Bob"))


;;; ---------------------------------------------------------------------------
;;; 2. A counter -- state as "the behavior you become next" (bcom)
;;; ---------------------------------------------------------------------------
;; Actors don't mutate variables. To change state, an actor calls `bcom` with
;; the NEW behavior it should have next time. `(bcom new-behavior return-value)`
;; means: "become new-behavior, and return return-value for THIS call."
;;
;; This is exactly the Scheme Primer's "closures" chapter in disguise -- read
;; that if it feels slippery. The counter below returns its current value and
;; becomes a counter that's one higher.

(define (^counter bcom n)
  (lambda ()
    (bcom (^counter bcom (1+ n))   ; next time, be a counter at n+1
          n)))                     ; ...but return n now

(define tally (vrun (spawn ^counter 0)))

;; Eval these one at a time -- watch it climb: 0, 1, 2, ...
(vrun ($ tally))
(vrun ($ tally))
(vrun ($ tally))


;;; ---------------------------------------------------------------------------
;;; 3. Asynchronous messages -- <- and on (promises / "vows")
;;; ---------------------------------------------------------------------------
;; `<-` sends a message asynchronously and immediately returns a PROMISE (a
;; "vow"). `on` registers a callback to run WHEN the vow resolves. This is the
;; same machinery that, later, carries messages across the network -- local and
;; remote look identical from here.
;;
;; The result prints a moment later, from inside the vat's turn:

(vrun
 (on (<- alice "Carol")
     (lambda (result)
       (format #t "async greeting resolved: ~a~%" result))))


;;; ---------------------------------------------------------------------------
;;; 4. A referee in miniature -- validation + "operations, not state"
;;; ---------------------------------------------------------------------------
;; This is the seed of the whole game architecture. Notice: callers never set
;; the balance directly. They send an OPERATION (deposit/withdraw), and the
;; actor VALIDATES it, then computes the new state with bcom. An illegal op is
;; refused. Swap "balance" for "board" and "deposit/withdraw" for "place piece"
;; and you have your tic-tac-toe referee.

(define (^account bcom balance)
  (lambda (op amount)
    (cond
     ((and (eq? op 'deposit) (positive? amount))
      (let ((new (+ balance amount)))
        (bcom (^account bcom new) new)))
     ((and (eq? op 'withdraw) (<= 0 amount balance))
      (let ((new (- balance amount)))
        (bcom (^account bcom new) new)))
     (else
      (error "illegal operation" op amount)))))

(define acct (vrun (spawn ^account 100)))

(vrun ($ acct 'deposit 50))     ; => 150
(vrun ($ acct 'withdraw 30))    ; => 120
;; This one is refused by the referee -- eval it and read the error:
(vrun ($ acct 'withdraw 9999))


;;; ---------------------------------------------------------------------------
;;; Next: try writing your own actor. A good first exercise -- a `^toggle` that
;;; flips between 'on and 'off each time it's called and returns the new state.
;;; ---------------------------------------------------------------------------
