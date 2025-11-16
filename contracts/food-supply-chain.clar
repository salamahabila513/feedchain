;; FeedChain - Food Supply Chain Tracking System
;; A blockchain-based solution for tracking food authenticity in aid distribution

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-batch-exists (err u102))
(define-constant err-batch-not-found (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-checkpoint-exists (err u105))
(define-constant err-checkpoint-not-found (err u106))
(define-constant err-invalid-quantity (err u107))
(define-constant err-expired-batch (err u108))
(define-constant err-already-certified (err u109))
(define-constant err-invalid-date (err u110))
(define-constant err-not-supplier (err u111))
(define-constant err-not-handler (err u112))
(define-constant err-not-inspector (err u113))

;; Status codes for batch tracking
(define-constant status-registered u1)
(define-constant status-in-transit u2)
(define-constant status-quality-checked u3)
(define-constant status-stored u4)
(define-constant status-distributed u5)
(define-constant status-expired u6)
(define-constant status-flagged u7)

;; Data Variables
(define-data-var batch-id-nonce uint u0)
(define-data-var checkpoint-id-nonce uint u0)

;; Data Maps

;; Role management maps
(define-map admins principal bool)
(define-map suppliers principal bool)
(define-map handlers principal bool)
(define-map quality-inspectors principal bool)

;; Batch information map
(define-map batches
  { batch-id: uint }
  {
    supplier: principal,
    origin: (string-ascii 100),
    product-type: (string-ascii 50),
    quantity: uint,
    production-date: uint,
    expiry-date: uint,
    current-status: uint,
    quality-certified: bool,
    registered-at: uint
  }
)

;; Checkpoint tracking map
(define-map checkpoints
  { batch-id: uint, checkpoint-number: uint }
  {
    handler: principal,
    location: (string-ascii 100),
    timestamp: uint,
    status: uint,
    notes: (string-ascii 200)
  }
)

;; Track number of checkpoints per batch
(define-map batch-checkpoint-count
  { batch-id: uint }
  { count: uint }
)

;; Batch status history
(define-map batch-status-updates
  { batch-id: uint, update-number: uint }
  {
    previous-status: uint,
    new-status: uint,
    updated-by: principal,
    timestamp: uint
  }
)

;; Track number of status updates per batch
(define-map batch-status-update-count
  { batch-id: uint }
  { count: uint }
)

;; Initialize contract owner as admin
(map-set admins contract-owner true)

;; Private Functions

(define-private (is-valid-status (status uint))
  (or
    (is-eq status status-registered)
    (is-eq status status-in-transit)
    (is-eq status status-quality-checked)
    (is-eq status status-stored)
    (is-eq status status-distributed)
    (is-eq status status-expired)
    (is-eq status status-flagged)
  )
)

(define-private (get-checkpoint-count (batch-id uint))
  (default-to u0
    (get count (map-get? batch-checkpoint-count { batch-id: batch-id }))
  )
)

(define-private (get-status-update-count (batch-id uint))
  (default-to u0
    (get count (map-get? batch-status-update-count { batch-id: batch-id }))
  )
)

(define-private (increment-checkpoint-count (batch-id uint))
  (let
    (
      (current-count (get-checkpoint-count batch-id))
      (new-count (+ current-count u1))
    )
    (map-set batch-checkpoint-count
      { batch-id: batch-id }
      { count: new-count }
    )
    new-count
  )
)

(define-private (increment-status-update-count (batch-id uint))
  (let
    (
      (current-count (get-status-update-count batch-id))
      (new-count (+ current-count u1))
    )
    (map-set batch-status-update-count
      { batch-id: batch-id }
      { count: new-count }
    )
    new-count
  )
)

;; Public Functions

;; Administrative Functions

(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-set admins new-admin true))
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (asserts! (not (is-eq admin contract-owner)) err-not-authorized)
    (ok (map-delete admins admin))
  )
)

(define-public (add-supplier (new-supplier principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-set suppliers new-supplier true))
  )
)

(define-public (remove-supplier (supplier principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-delete suppliers supplier))
  )
)

(define-public (add-handler (new-handler principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-set handlers new-handler true))
  )
)

(define-public (remove-handler (handler principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-delete handlers handler))
  )
)

(define-public (add-quality-inspector (new-inspector principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-set quality-inspectors new-inspector true))
  )
)

(define-public (remove-quality-inspector (inspector principal))
  (begin
    (asserts! (is-admin tx-sender) err-not-authorized)
    (ok (map-delete quality-inspectors inspector))
  )
)

;; Supplier Functions

(define-public (register-batch
    (origin (string-ascii 100))
    (product-type (string-ascii 50))
    (quantity uint)
    (production-date uint)
    (expiry-date uint)
  )
  (let
    (
      (new-batch-id (+ (var-get batch-id-nonce) u1))
      (current-time stacks-block-height)
    )
    (asserts! (is-supplier tx-sender) err-not-supplier)
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (< production-date expiry-date) err-invalid-date)
    (asserts! (> expiry-date current-time) err-expired-batch)
    
    (map-set batches
      { batch-id: new-batch-id }
      {
        supplier: tx-sender,
        origin: origin,
        product-type: product-type,
        quantity: quantity,
        production-date: production-date,
        expiry-date: expiry-date,
        current-status: status-registered,
        quality-certified: false,
        registered-at: current-time
      }
    )
    
    (map-set batch-checkpoint-count
      { batch-id: new-batch-id }
      { count: u0 }
    )
    
    (map-set batch-status-update-count
      { batch-id: new-batch-id }
      { count: u0 }
    )
    
    (var-set batch-id-nonce new-batch-id)
    (ok new-batch-id)
  )
)

;; Handler Functions

(define-public (update-batch-status
    (batch-id uint)
    (new-status uint)
  )
  (let
    (
      (batch (unwrap! (map-get? batches { batch-id: batch-id }) err-batch-not-found))
      (current-status (get current-status batch))
      (current-time stacks-block-height)
      (update-number (increment-status-update-count batch-id))
    )
    (asserts! (or (is-handler tx-sender) (is-admin tx-sender)) err-not-handler)
    (asserts! (is-valid-status new-status) err-invalid-status)
    
    (map-set batch-status-updates
      { batch-id: batch-id, update-number: update-number }
      {
        previous-status: current-status,
        new-status: new-status,
        updated-by: tx-sender,
        timestamp: current-time
      }
    )
    
    (map-set batches
      { batch-id: batch-id }
      (merge batch { current-status: new-status })
    )
    
    (ok true)
  )
)

(define-public (add-checkpoint
    (batch-id uint)
    (location (string-ascii 100))
    (status uint)
    (notes (string-ascii 200))
  )
  (let
    (
      (batch (unwrap! (map-get? batches { batch-id: batch-id }) err-batch-not-found))
      (checkpoint-number (increment-checkpoint-count batch-id))
      (current-time stacks-block-height)
    )
    (asserts! (or (is-handler tx-sender) (is-admin tx-sender)) err-not-handler)
    (asserts! (is-valid-status status) err-invalid-status)
    
    (map-set checkpoints
      { batch-id: batch-id, checkpoint-number: checkpoint-number }
      {
        handler: tx-sender,
        location: location,
        timestamp: current-time,
        status: status,
        notes: notes
      }
    )
    
    (map-set batches
      { batch-id: batch-id }
      (merge batch { current-status: status })
    )
    
    (ok checkpoint-number)
  )
)

;; Quality Inspector Functions

(define-public (quality-check
    (batch-id uint)
    (passed bool)
  )
  (let
    (
      (batch (unwrap! (map-get? batches { batch-id: batch-id }) err-batch-not-found))
      (current-time stacks-block-height)
    )
    (asserts! (is-quality-inspector tx-sender) err-not-inspector)
    (asserts! (not (get quality-certified batch)) err-already-certified)
    
    (if passed
      (map-set batches
        { batch-id: batch-id }
        (merge batch 
          { 
            quality-certified: true,
            current-status: status-quality-checked
          }
        )
      )
      (map-set batches
        { batch-id: batch-id }
        (merge batch { current-status: status-flagged })
      )
    )
    
    (ok passed)
  )
)

(define-public (flag-batch (batch-id uint) (reason (string-ascii 200)))
  (let
    (
      (batch (unwrap! (map-get? batches { batch-id: batch-id }) err-batch-not-found))
      (checkpoint-number (increment-checkpoint-count batch-id))
      (current-time stacks-block-height)
    )
    (asserts! (or (is-quality-inspector tx-sender) (is-admin tx-sender)) err-not-inspector)
    
    (map-set checkpoints
      { batch-id: batch-id, checkpoint-number: checkpoint-number }
      {
        handler: tx-sender,
        location: "flagged",
        timestamp: current-time,
        status: status-flagged,
        notes: reason
      }
    )
    
    (map-set batches
      { batch-id: batch-id }
      (merge batch { current-status: status-flagged })
    )
    
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (is-admin (account principal))
  (default-to false (map-get? admins account))
)

(define-read-only (is-supplier (account principal))
  (default-to false (map-get? suppliers account))
)

(define-read-only (is-handler (account principal))
  (default-to false (map-get? handlers account))
)

(define-read-only (is-quality-inspector (account principal))
  (default-to false (map-get? quality-inspectors account))
)

(define-read-only (get-batch-info (batch-id uint))
  (map-get? batches { batch-id: batch-id })
)

(define-read-only (get-checkpoint (batch-id uint) (checkpoint-number uint))
  (map-get? checkpoints { batch-id: batch-id, checkpoint-number: checkpoint-number })
)

(define-read-only (get-batch-status (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get current-status batch))
    none
  )
)

(define-read-only (get-batch-supplier (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get supplier batch))
    none
  )
)

(define-read-only (is-batch-certified (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get quality-certified batch))
    none
  )
)

(define-read-only (get-total-checkpoints (batch-id uint))
  (ok (get-checkpoint-count batch-id))
)

(define-read-only (get-status-update (batch-id uint) (update-number uint))
  (map-get? batch-status-updates { batch-id: batch-id, update-number: update-number })
)

(define-read-only (get-total-status-updates (batch-id uint))
  (ok (get-status-update-count batch-id))
)

(define-read-only (is-batch-expired (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch 
      (let
        (
          (expiry (get expiry-date batch))
          (current-time stacks-block-height)
        )
        (some (>= current-time expiry))
      )
    none
  )
)

(define-read-only (get-batch-origin (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get origin batch))
    none
  )
)

(define-read-only (get-batch-product-type (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get product-type batch))
    none
  )
)

(define-read-only (get-batch-quantity (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch (some (get quantity batch))
    none
  )
)

(define-read-only (get-current-batch-id)
  (ok (var-get batch-id-nonce))
)

(define-read-only (verify-batch-authenticity (batch-id uint))
  (match (map-get? batches { batch-id: batch-id })
    batch
      (let
        (
          (is-certified (get quality-certified batch))
          (current-status (get current-status batch))
          (is-not-flagged (not (is-eq current-status status-flagged)))
          (is-not-expired (match (is-batch-expired batch-id)
            expired-status (not expired-status)
            false
          ))
        )
        (some (and (and is-certified is-not-flagged) is-not-expired))
      )
    none
  )
)

;; title: food-supply-chain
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

