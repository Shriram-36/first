;; Community Badges Contract
;; A contract for creating, awarding, and managing community badges.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-badge-not-exist (err u101))
(define-constant err-already-has-badge (err u102))
(define-constant err-not-has-badge (err u103))
(define-constant err-invalid-id (err u104))

;; Badge data
(define-map badges uint
  {
    name: (string-ascii 32),
    description: (string-ascii 150)
  })

;; Tracks which principals own which badge IDs
(define-map badge-ownership {owner: principal, badge-id: uint} bool)

;; Tracks the total number of badges created
(define-data-var total-badges uint u0)

;; ----------------------------
;; FUNCTIONS
;; ----------------------------

;; Create a new badge type (owner only)
(define-public (create-badge (name (string-ascii 32)) (description (string-ascii 150)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (let ((new-id (+ u1 (var-get total-badges))))
      (map-set badges new-id {name: name, description: description})
      (var-set total-badges new-id)
      (ok new-id)
    )
  )
)

;; Award a badge to a user (owner only)
(define-public (award-badge (badge-id uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= badge-id (var-get total-badges)) err-badge-not-exist)
    (asserts! (not (default-to false (map-get? badge-ownership {owner: recipient, badge-id: badge-id}))) err-already-has-badge)
    (map-set badge-ownership {owner: recipient, badge-id: badge-id} true)
    (ok true)
  )
)

;; Revoke a badge from a user (owner only)
(define-public (revoke-badge (badge-id uint) (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= badge-id (var-get total-badges)) err-badge-not-exist)
    (asserts! (default-to false (map-get? badge-ownership {owner: user, badge-id: badge-id})) err-not-has-badge)
    (map-delete badge-ownership {owner: user, badge-id: badge-id})
    (ok true)
  )
)

;; ----------------------------
;; READ-ONLY FUNCTIONS
;; ----------------------------

;; Get badge details by ID
(define-read-only (get-badge (badge-id uint))
  (ok (map-get? badges badge-id))
)

;; Check if a user owns a badge
(define-read-only (has-badge (badge-id uint) (user principal))
  (ok (default-to false (map-get? badge-ownership {owner: user, badge-id: badge-id})))
)

;; Get total number of badge types created
(define-read-only (get-total-badges)
  (ok (var-get total-badges))
)