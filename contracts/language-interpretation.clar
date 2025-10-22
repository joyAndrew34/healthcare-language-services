;; Healthcare Language Interpretation Platform

(define-map interpreter-profiles
  { interpreter: principal }
  {
    languages: (string-ascii 100),
    mode: (string-ascii 30),
    rating: uint,
    active: bool
  }
)

(define-map interpretation-requests
  { request-id: uint }
  {
    requester: principal,
    language: (string-ascii 30),
    mode: (string-ascii 30),
    scheduled-time: uint,
    status: (string-ascii 20),
    assigned: (optional principal)
  }
)

(define-map document-translations
  { doc-id: uint }
  {
    requester: principal,
    source-language: (string-ascii 30),
    target-language: (string-ascii 30),
    document-hash: (buff 32),
    status: (string-ascii 20)
  }
)

(define-map cultural-mediations
  { session-id: uint }
  {
    requester: principal,
    interpreter: principal,
    context: (string-ascii 100),
    notes: (string-ascii 200),
    date: uint
  }
)

(define-data-var request-counter uint u0)
(define-data-var doc-counter uint u0)
(define-data-var session-counter uint u0)

(define-constant err-not-found (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-invalid (err u102))

(define-public (register-interpreter
  (languages (string-ascii 100))
  (mode (string-ascii 30))
  (rating uint))
  (begin
    (map-set interpreter-profiles { interpreter: tx-sender }
      { languages: languages, mode: mode, rating: rating, active: true })
    (ok true)
  )
)

(define-public (create-interpretation-request
  (language (string-ascii 30))
  (mode (string-ascii 30))
  (scheduled-time uint))
  (let ((new-id (+ (var-get request-counter) u1)))
    (map-set interpretation-requests { request-id: new-id }
      { requester: tx-sender, language: language, mode: mode, scheduled-time: scheduled-time, status: "open", assigned: none })
    (var-set request-counter new-id)
    (ok new-id)
  )
)

(define-public (assign-interpreter
  (request-id uint)
  (interpreter principal))
  (let ((req (unwrap! (map-get? interpretation-requests { request-id: request-id }) err-not-found)))
    (asserts! (is-eq (get requester req) tx-sender) err-unauthorized)
    (map-set interpretation-requests { request-id: request-id }
      (merge req { assigned: (some interpreter), status: "assigned" }))
    (ok true)
  )
)

(define-public (complete-interpretation
  (request-id uint))
  (let ((req (unwrap! (map-get? interpretation-requests { request-id: request-id }) err-not-found)))
    (asserts! (is-some (get assigned req)) err-invalid)
    (map-set interpretation-requests { request-id: request-id }
      (merge req { status: "completed" }))
    (ok true)
  )
)

(define-public (request-document-translation
  (source-language (string-ascii 30))
  (target-language (string-ascii 30))
  (document-hash (buff 32)))
  (let ((new-id (+ (var-get doc-counter) u1)))
    (map-set document-translations { doc-id: new-id }
      { requester: tx-sender, source-language: source-language, target-language: target-language, document-hash: document-hash, status: "queued" })
    (var-set doc-counter new-id)
    (ok new-id)
  )
)

(define-public (mark-translation-complete (doc-id uint))
  (let ((doc (unwrap! (map-get? document-translations { doc-id: doc-id }) err-not-found)))
    (asserts! (is-eq (get requester doc) tx-sender) err-unauthorized)
    (map-set document-translations { doc-id: doc-id } (merge doc { status: "completed" }))
    (ok true)
  )
)

(define-public (log-cultural-mediation
  (interpreter principal)
  (context (string-ascii 100))
  (notes (string-ascii 200))
  (date uint))
  (let ((new-id (+ (var-get session-counter) u1)))
    (map-set cultural-mediations { session-id: new-id }
      { requester: tx-sender, interpreter: interpreter, context: context, notes: notes, date: date })
    (var-set session-counter new-id)
    (ok new-id)
  )
)

(define-read-only (get-request (request-id uint))
  (map-get? interpretation-requests { request-id: request-id })
)

(define-read-only (get-document (doc-id uint))
  (map-get? document-translations { doc-id: doc-id })
)

(define-read-only (get-session (session-id uint))
  (map-get? cultural-mediations { session-id: session-id })
)


;; title: language-interpretation
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

