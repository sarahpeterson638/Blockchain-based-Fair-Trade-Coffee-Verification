(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-stage (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-rating (err u105))

(define-data-var next-batch-id uint u1)

(define-map coffee-batches
  uint
  {
    farm-id: (string-ascii 32),
    farmer: principal,
    origin: (string-ascii 64),
    variety: (string-ascii 32),
    harvest-date: uint,
    processing-method: (string-ascii 32),
    certification-level: uint,
    quantity-kg: uint,
    current-stage: (string-ascii 16),
    fair-trade-premium: uint,
    quality-score: uint,
    created-at: uint
  }
)

(define-map batch-stages
  { batch-id: uint, stage: (string-ascii 16) }
  {
    timestamp: uint,
    location: (string-ascii 64),
    handler: principal,
    temperature: uint,
    humidity: uint,
    notes: (string-ascii 128)
  }
)

(define-map certifications
  uint
  {
    certifier: principal,
    certification-type: (string-ascii 32),
    issued-date: uint,
    expiry-date: uint,
    verified: bool
  }
)

(define-map quality-assessments
  { batch-id: uint, assessor: principal }
  {
    aroma-score: uint,
    acidity-score: uint,
    body-score: uint,
    flavor-score: uint,
    overall-score: uint,
    assessment-date: uint,
    notes: (string-ascii 128)
  }
)

(define-map authorized-handlers principal bool)
(define-map authorized-certifiers principal bool)

(define-public (register-coffee-batch
    (farm-id (string-ascii 32))
    (origin (string-ascii 64))
    (variety (string-ascii 32))
    (harvest-date uint)
    (processing-method (string-ascii 32))
    (quantity-kg uint)
    (fair-trade-premium uint)
  )
  (let ((batch-id (var-get next-batch-id)))
    (asserts! (> quantity-kg u0) (err u106))
    (map-set coffee-batches
      batch-id
      {
        farm-id: farm-id,
        farmer: tx-sender,
        origin: origin,
        variety: variety,
        harvest-date: harvest-date,
        processing-method: processing-method,
        certification-level: u0,
        quantity-kg: quantity-kg,
        current-stage: "harvested",
        fair-trade-premium: fair-trade-premium,
        quality-score: u0,
        created-at: stacks-block-height
      }
    )
    (map-set batch-stages
      { batch-id: batch-id, stage: "harvested" }
      {
        timestamp: stacks-block-height,
        location: origin,
        handler: tx-sender,
        temperature: u20,
        humidity: u60,
        notes: "Initial harvest registration"
      }
    )
    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

(define-public (update-batch-stage
    (batch-id uint)
    (new-stage (string-ascii 16))
    (location (string-ascii 64))
    (temperature uint)
    (humidity uint)
    (notes (string-ascii 128))
  )
  (let ((batch (unwrap! (map-get? coffee-batches batch-id) err-not-found)))
    (asserts! (default-to false (map-get? authorized-handlers tx-sender)) err-unauthorized)
    (map-set coffee-batches
      batch-id
      (merge batch { current-stage: new-stage })
    )
    (map-set batch-stages
      { batch-id: batch-id, stage: new-stage }
      {
        timestamp: stacks-block-height,
        location: location,
        handler: tx-sender,
        temperature: temperature,
        humidity: humidity,
        notes: notes
      }
    )
    (ok true)
  )
)

(define-public (add-certification
    (batch-id uint)
    (certification-type (string-ascii 32))
    (expiry-date uint)
  )
  (let ((batch (unwrap! (map-get? coffee-batches batch-id) err-not-found)))
    (asserts! (default-to false (map-get? authorized-certifiers tx-sender)) err-unauthorized)
    (map-set certifications
      batch-id
      {
        certifier: tx-sender,
        certification-type: certification-type,
        issued-date: stacks-block-height,
        expiry-date: expiry-date,
        verified: true
      }
    )
    (map-set coffee-batches
      batch-id
      (merge batch { certification-level: (+ (get certification-level batch) u1) })
    )
    (ok true)
  )
)

(define-public (assess-quality
    (batch-id uint)
    (aroma-score uint)
    (acidity-score uint)
    (body-score uint)
    (flavor-score uint)
    (notes (string-ascii 128))
  )
  (let (
    (batch (unwrap! (map-get? coffee-batches batch-id) err-not-found))
    (overall-score (/ (+ aroma-score acidity-score body-score flavor-score) u4))
  )
    (asserts! (and (<= aroma-score u10) (<= acidity-score u10) (<= body-score u10) (<= flavor-score u10)) err-invalid-rating)
    (asserts! (and (>= aroma-score u1) (>= acidity-score u1) (>= body-score u1) (>= flavor-score u1)) err-invalid-rating)
    (map-set quality-assessments
      { batch-id: batch-id, assessor: tx-sender }
      {
        aroma-score: aroma-score,
        acidity-score: acidity-score,
        body-score: body-score,
        flavor-score: flavor-score,
        overall-score: overall-score,
        assessment-date: stacks-block-height,
        notes: notes
      }
    )
    (map-set coffee-batches
      batch-id
      (merge batch { quality-score: overall-score })
    )
    (ok overall-score)
  )
)

(define-public (authorize-handler (handler principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-handlers handler true)
    (ok true)
  )
)

(define-public (revoke-handler (handler principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-handlers handler false)
    (ok true)
  )
)

(define-public (authorize-certifier (certifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-certifiers certifier true)
    (ok true)
  )
)

(define-public (revoke-certifier (certifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-certifiers certifier false)
    (ok true)
  )
)

(define-public (transfer-batch-ownership (batch-id uint) (new-owner principal))
  (let ((batch (unwrap! (map-get? coffee-batches batch-id) err-not-found)))
    (asserts! (is-eq tx-sender (get farmer batch)) err-unauthorized)
    (map-set coffee-batches
      batch-id
      (merge batch { farmer: new-owner })
    )
    (ok true)
  )
)

(define-read-only (get-batch-info (batch-id uint))
  (map-get? coffee-batches batch-id)
)

(define-read-only (get-batch-stage-info (batch-id uint) (stage (string-ascii 16)))
  (map-get? batch-stages { batch-id: batch-id, stage: stage })
)

(define-read-only (get-certification-info (batch-id uint))
  (map-get? certifications batch-id)
)

(define-read-only (get-quality-assessment (batch-id uint) (assessor principal))
  (map-get? quality-assessments { batch-id: batch-id, assessor: assessor })
)

(define-read-only (is-handler-authorized (handler principal))
  (default-to false (map-get? authorized-handlers handler))
)

(define-read-only (is-certifier-authorized (certifier principal))
  (default-to false (map-get? authorized-certifiers certifier))
)

(define-read-only (get-next-batch-id)
  (var-get next-batch-id)
)

(define-read-only (verify-batch-authenticity (batch-id uint))
  (let ((batch (unwrap! (map-get? coffee-batches batch-id) err-not-found)))
    (ok {
      batch-id: batch-id,
      farmer: (get farmer batch),
      origin: (get origin batch),
      certification-level: (get certification-level batch),
      quality-score: (get quality-score batch),
      current-stage: (get current-stage batch),
      created-at: (get created-at batch)
    })
  )
)

(define-read-only (get-fair-trade-premium (batch-id uint))
  (let ((batch (unwrap! (map-get? coffee-batches batch-id) err-not-found)))
    (ok (get fair-trade-premium batch))
  )
)
