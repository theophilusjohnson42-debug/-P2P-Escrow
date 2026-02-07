(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-state (err u104))
(define-constant err-insufficient-amount (err u105))
(define-constant err-timeout-not-reached (err u106))
(define-constant err-invalid-party (err u107))

(define-constant state-created u0)
(define-constant state-funded u1)
(define-constant state-disputed u2)
(define-constant state-completed u3)
(define-constant state-refunded u4)

(define-map escrows
  { escrow-id: uint }
  {
    buyer: principal,
    seller: principal,
    amount: uint,
    state: uint,
    created-at: uint,
    timeout-blocks: uint,
    arbiter: (optional principal)
  }
)

(define-data-var escrow-nonce uint u0)

(define-read-only (get-escrow (escrow-id uint))
  (map-get? escrows { escrow-id: escrow-id })
)

(define-read-only (get-escrow-nonce)
  (ok (var-get escrow-nonce))
)

(define-public (create-escrow (seller principal) (amount uint) (timeout-blocks uint) (arbiter (optional principal)))
  (let
    (
      (escrow-id (var-get escrow-nonce))
      (buyer tx-sender)
    )
    (asserts! (> amount u0) err-insufficient-amount)
    (asserts! (> timeout-blocks u0) err-invalid-state)
    (asserts! (not (is-eq buyer seller)) err-invalid-party)
    (map-set escrows
      { escrow-id: escrow-id }
      {
        buyer: buyer,
        seller: seller,
        amount: amount,
        state: state-created,
        created-at: block-height,
        timeout-blocks: timeout-blocks,
        arbiter: arbiter
      }
    )
    (var-set escrow-nonce (+ escrow-id u1))
    (ok escrow-id)
  )
)

(define-public (fund-escrow (escrow-id uint))
  (let
    (
      (escrow (unwrap! (get-escrow escrow-id) err-not-found))
      (amount (get amount escrow))
    )
    (asserts! (is-eq tx-sender (get buyer escrow)) err-unauthorized)
    (asserts! (is-eq (get state escrow) state-created) err-invalid-state)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow { state: state-funded })
    )
    (ok true)
  )
)

(define-public (release-to-seller (escrow-id uint))
  (let
    (
      (escrow (unwrap! (get-escrow escrow-id) err-not-found))
      (amount (get amount escrow))
      (seller (get seller escrow))
    )
    (asserts! (is-eq tx-sender (get buyer escrow)) err-unauthorized)
    (asserts! (is-eq (get state escrow) state-funded) err-invalid-state)
    (try! (as-contract (stx-transfer? amount tx-sender seller)))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow { state: state-completed })
    )
    (ok true)
  )
)

(define-public (mutual-release (escrow-id uint))
  (let
    (
      (escrow (unwrap! (get-escrow escrow-id) err-not-found))
      (amount (get amount escrow))
      (seller (get seller escrow))
      (buyer (get buyer escrow))
    )
    (asserts! (or (is-eq tx-sender buyer) (is-eq tx-sender seller)) err-unauthorized)
    (asserts! (is-eq (get state escrow) state-funded) err-invalid-state)
    (try! (as-contract (stx-transfer? amount tx-sender seller)))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow { state: state-completed })
    )
    (ok true)
  )
)

(define-public (raise-dispute (escrow-id uint))
  (let
    (
      (escrow (unwrap! (get-escrow escrow-id) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get buyer escrow)) (is-eq tx-sender (get seller escrow))) err-unauthorized)
    (asserts! (is-eq (get state escrow) state-funded) err-invalid-state)
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow { state: state-disputed })
    )
    (ok true)
  )
)

(define-public (arbitrate-release (escrow-id uint) (release-to-seller bool))
  (let
    (
      (escrow (unwrap! (get-escrow escrow-id) err-not-found))
      (amount (get amount escrow))
      (seller (get seller escrow))
      (buyer (get buyer escrow))
      (arbiter-principal (unwrap! (get arbiter escrow) err-unauthorized))
    )
    (asserts! (is-eq tx-sender arbiter-principal) err-unauthorized)
    (asserts! (is-eq (get state escrow) state-disputed) err-invalid-state)
    (if release-to-seller
      (try! (as-contract (stx-transfer? amount tx-sender seller)))
      (try! (as-contract (stx-transfer? amount tx-sender buyer)))
    )
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow { state: (if release-to-seller state-completed state-refunded) })
    )
    (ok true)
  )
)

(define-public (timeout-refund (escrow-id uint))
  (let
    (
      (escrow (unwrap! (get-escrow escrow-id) err-not-found))
      (amount (get amount escrow))
      (buyer (get buyer escrow))
      (created-at (get created-at escrow))
      (timeout-blocks (get timeout-blocks escrow))
    )
    (asserts! (is-eq (get state escrow) state-funded) err-invalid-state)
    (asserts! (>= block-height (+ created-at timeout-blocks)) err-timeout-not-reached)
    (try! (as-contract (stx-transfer? amount tx-sender buyer)))
    (map-set escrows
      { escrow-id: escrow-id }
      (merge escrow { state: state-refunded })
    )
    (ok true)
  )
)

(define-read-only (get-escrow-state (escrow-id uint))
  (ok (get state (unwrap! (get-escrow escrow-id) err-not-found)))
)

(define-read-only (is-escrow-active (escrow-id uint))
  (match (get-escrow escrow-id)
    escrow (ok (or (is-eq (get state escrow) state-created) (is-eq (get state escrow) state-funded)))
    (ok false)
  )
)

(define-read-only (can-timeout-refund (escrow-id uint))
  (match (get-escrow escrow-id)
    escrow (ok (and 
      (is-eq (get state escrow) state-funded)
      (>= block-height (+ (get created-at escrow) (get timeout-blocks escrow)))
    ))
    (ok false)
  )
)