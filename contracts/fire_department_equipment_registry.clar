;; title: fire_department_equipment_registry
;; version: 1.0.0
;; summary: Smart contract for Fire Department Equipment Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-STATUS u400)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant CONTRACT-OWNER tx-sender)

(define-data-var equipment-counter uint u0)
(define-data-var total-equipment uint u0)

(define-map equipment
  { equipment-id: uint }
  {
    name: (string-ascii 100),
    equipment-type: (string-ascii 50),
    status: (string-ascii 20),
    location: (string-ascii 100),
    purchase-date: uint,
    last-maintenance: uint,
    registered-by: principal
  }
)

(define-map equipment-by-location
  { location: (string-ascii 100) }
  { count: uint }
)

(define-map maintenance-log
  { equipment-id: uint, maintenance-id: uint }
  {
    maintenance-date: uint,
    performed-by: principal,
    description: (string-ascii 200)
  }
)

(define-private (is-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-public (register-equipment
  (name (string-ascii 100))
  (equipment-type (string-ascii 50))
  (location (string-ascii 100))
  (purchase-date uint))
  (begin
    (asserts! (is-owner) (err ERR-UNAUTHORIZED))
    (let ((equipment-id (+ (var-get equipment-counter) u1)))
      (map-set equipment
        { equipment-id: equipment-id }
        {
          name: name,
          equipment-type: equipment-type,
          status: "active",
          location: location,
          purchase-date: purchase-date,
          last-maintenance: burn-block-height,
          registered-by: tx-sender
        }
      )
      (var-set equipment-counter equipment-id)
      (var-set total-equipment (+ (var-get total-equipment) u1))
      (ok equipment-id)
    )
  )
)

(define-public (update-equipment-status
  (equipment-id uint)
  (new-status (string-ascii 20)))
  (begin
    (asserts! (is-owner) (err ERR-UNAUTHORIZED))
    (let ((current-equipment (unwrap! (map-get? equipment { equipment-id: equipment-id }) (err ERR-NOT-FOUND))))
      (map-set equipment
        { equipment-id: equipment-id }
        (merge current-equipment { status: new-status })
      )
      (ok true)
    )
  )
)

(define-public (log-maintenance
  (equipment-id uint)
  (description (string-ascii 200)))
  (begin
    (let ((current-equipment (unwrap! (map-get? equipment { equipment-id: equipment-id }) (err ERR-NOT-FOUND)))
          (maintenance-id u1))
      (map-set maintenance-log
        { equipment-id: equipment-id, maintenance-id: maintenance-id }
        {
          maintenance-date: burn-block-height,
          performed-by: tx-sender,
          description: description
        }
      )
      (map-set equipment
        { equipment-id: equipment-id }
        (merge current-equipment { last-maintenance: burn-block-height })
      )
      (ok true)
    )
  )
)

(define-read-only (get-equipment-details (equipment-id uint))
  (map-get? equipment { equipment-id: equipment-id })
)

(define-read-only (get-total-equipment)
  (ok (var-get total-equipment))
)

(define-read-only (get-equipment-by-status (status (string-ascii 20)))
  (ok (var-get equipment-counter))
)
