(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-stage (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-rating (err u105))
(define-constant err-insufficient-points (err u106))
(define-constant err-invalid-purchase (err u107))
(define-constant err-batch-already-purchased (err u108))
(define-constant err-invalid-redemption-level (err u109))

(define-data-var next-batch-id uint u1)
(define-data-var next-purchase-id uint u1)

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

;; Consumer Rewards System Maps
(define-map consumer-profiles
  principal
  {
    total-points: uint,
    lifetime-purchases: uint,
    membership-level: uint,
    joined-date: uint,
    last-purchase-date: uint
  }
)

(define-map coffee-purchases
  uint
  {
    buyer: principal,
    batch-id: uint,
    quantity-purchased: uint,
    points-earned: uint,
    purchase-date: uint,
    verified-purchase: bool
  }
)

(define-map batch-purchase-records
  { batch-id: uint, buyer: principal }
  {
    purchase-id: uint,
    quantity: uint,
    timestamp: uint
  }
)

(define-map redemption-levels
  uint
  {
    level-name: (string-ascii 32),
    points-threshold: uint,
    multiplier: uint,
    benefits-description: (string-ascii 128)
  }
)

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
    (asserts! (> quantity-kg u0) (err u110))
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

;; Consumer Rewards System Functions

(define-public (initialize-redemption-levels)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set redemption-levels u1 {
      level-name: "Bronze",
      points-threshold: u0,
      multiplier: u1,
      benefits-description: "Base rewards level - 1x points"
    })
    (map-set redemption-levels u2 {
      level-name: "Silver", 
      points-threshold: u500,
      multiplier: u2,
      benefits-description: "Silver level - 2x points multiplier"
    })
    (map-set redemption-levels u3 {
      level-name: "Gold",
      points-threshold: u1500,
      multiplier: u3,
      benefits-description: "Gold level - 3x points and exclusive access"
    })
    (map-set redemption-levels u4 {
      level-name: "Platinum",
      points-threshold: u5000,
      multiplier: u5,
      benefits-description: "Platinum level - 5x points and premium benefits"
    })
    (ok true)
  )
)

(define-public (register-consumer-profile)
  (let (
    (existing-profile (map-get? consumer-profiles tx-sender))
  )
    (asserts! (is-none existing-profile) err-already-exists)
    (map-set consumer-profiles tx-sender {
      total-points: u0,
      lifetime-purchases: u0,
      membership-level: u1,
      joined-date: stacks-block-height,
      last-purchase-date: u0
    })
    (ok true)
  )
)

(define-public (purchase-coffee-batch (batch-id uint) (quantity-kg uint))
  (let (
    (batch (unwrap! (map-get? coffee-batches batch-id) err-not-found))
    (purchase-id (var-get next-purchase-id))
    (consumer-profile (default-to 
      { total-points: u0, lifetime-purchases: u0, membership-level: u1, joined-date: stacks-block-height, last-purchase-date: u0 }
      (map-get? consumer-profiles tx-sender)
    ))
    (existing-purchase (map-get? batch-purchase-records { batch-id: batch-id, buyer: tx-sender }))
  )
    (asserts! (> quantity-kg u0) err-invalid-purchase)
    (asserts! (<= quantity-kg (get quantity-kg batch)) err-invalid-purchase)
    (asserts! (is-none existing-purchase) err-batch-already-purchased)
    
    ;; Calculate points based on quality score, certification level, and membership multiplier
    (let (
      (base-points (* quantity-kg u10))
      (quality-bonus (* (get quality-score batch) u5))
      (cert-bonus (* (get certification-level batch) u25))
      (membership-multiplier (get-membership-multiplier (get membership-level consumer-profile)))
      (total-points (* (+ base-points quality-bonus cert-bonus) membership-multiplier))
      (new-total-points (+ (get total-points consumer-profile) total-points))
      (new-lifetime-purchases (+ (get lifetime-purchases consumer-profile) u1))
      (new-membership-level (calculate-membership-level new-total-points))
    )
      
      ;; Record the purchase
      (map-set coffee-purchases purchase-id {
        buyer: tx-sender,
        batch-id: batch-id,
        quantity-purchased: quantity-kg,
        points-earned: total-points,
        purchase-date: stacks-block-height,
        verified-purchase: true
      })
      
      ;; Update batch purchase records
      (map-set batch-purchase-records { batch-id: batch-id, buyer: tx-sender } {
        purchase-id: purchase-id,
        quantity: quantity-kg,
        timestamp: stacks-block-height
      })
      
      ;; Update consumer profile
      (map-set consumer-profiles tx-sender {
        total-points: new-total-points,
        lifetime-purchases: new-lifetime-purchases,
        membership-level: new-membership-level,
        joined-date: (get joined-date consumer-profile),
        last-purchase-date: stacks-block-height
      })
      
      ;; Increment purchase ID
      (var-set next-purchase-id (+ purchase-id u1))
      
      (ok { purchase-id: purchase-id, points-earned: total-points, new-level: new-membership-level })
    )
  )
)

(define-public (redeem-points (points-to-redeem uint))
  (let (
    (consumer-profile (unwrap! (map-get? consumer-profiles tx-sender) err-not-found))
  )
    (asserts! (>= (get total-points consumer-profile) points-to-redeem) err-insufficient-points)
    (asserts! (> points-to-redeem u0) err-invalid-purchase)
    
    (let ((new-points (- (get total-points consumer-profile) points-to-redeem)))
      (map-set consumer-profiles tx-sender
        (merge consumer-profile { total-points: new-points })
      )
      (ok { remaining-points: new-points, redeemed: points-to-redeem })
    )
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

;; Consumer Rewards System Helper Functions

(define-read-only (get-membership-multiplier (level uint))
  (if (is-eq level u1) u1
    (if (is-eq level u2) u2
      (if (is-eq level u3) u3
        (if (is-eq level u4) u5 u1)
      )
    )
  )
)

(define-read-only (calculate-membership-level (total-points uint))
  (if (>= total-points u5000) u4
    (if (>= total-points u1500) u3
      (if (>= total-points u500) u2 u1)
    )
  )
)

;; Consumer Rewards System Read-Only Functions

(define-read-only (get-consumer-profile (consumer principal))
  (map-get? consumer-profiles consumer)
)

(define-read-only (get-purchase-info (purchase-id uint))
  (map-get? coffee-purchases purchase-id)
)

(define-read-only (get-batch-purchase-record (batch-id uint) (buyer principal))
  (map-get? batch-purchase-records { batch-id: batch-id, buyer: buyer })
)

(define-read-only (get-redemption-level-info (level uint))
  (map-get? redemption-levels level)
)

(define-read-only (get-consumer-points (consumer principal))
  (let ((profile (map-get? consumer-profiles consumer)))
    (match profile
      some-profile (ok (get total-points some-profile))
      (ok u0)
    )
  )
)

(define-read-only (get-next-purchase-id)
  (var-get next-purchase-id)
)

(define-read-only (check-purchase-eligibility (batch-id uint) (buyer principal))
  (let (
    (batch (unwrap! (map-get? coffee-batches batch-id) err-not-found))
    (existing-purchase (map-get? batch-purchase-records { batch-id: batch-id, buyer: buyer }))
  )
    (ok {
      batch-exists: true,
      already-purchased: (is-some existing-purchase),
      batch-quantity: (get quantity-kg batch),
      current-stage: (get current-stage batch)
    })
  )
)
