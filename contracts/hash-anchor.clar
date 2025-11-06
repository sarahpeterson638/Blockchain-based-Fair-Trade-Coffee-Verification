(define-map anchors { key: (buff 32), owner: principal } { hash: (buff 32), timestamp: uint })

(define-public (anchor (key (buff 32)) (hash (buff 32)))
  (let
    (
      (who tx-sender)
      (existing (map-get? anchors { key: key, owner: who }))
    )
    (if (is-some existing)
      (err u100)
      (begin
        (map-set anchors { key: key, owner: who } { hash: hash, timestamp: block-height })
        (ok true)
      )
    )
  )
)

(define-read-only (get-anchor (key (buff 32)) (owner principal))
  (map-get? anchors { key: key, owner: owner })
)

(define-read-only (verify (key (buff 32)) (owner principal) (expected (buff 32)))
  (match (map-get? anchors { key: key, owner: owner })
    data (is-eq (get hash data) expected)
    false
  )
)
