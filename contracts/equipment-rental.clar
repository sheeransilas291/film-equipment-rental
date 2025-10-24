;; Film Equipment Rental Smart Contract

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-unavailable (err u104))
(define-constant err-invalid-dates (err u105))

(define-map equipment
  { equipment-id: uint }
  {
    name: (string-ascii 100),
    category: (string-ascii 50),
    daily-rate: uint,
    available: bool,
    owner: principal
  }
)

(define-map reservations
  { reservation-id: uint }
  {
    equipment-id: uint,
    renter: principal,
    start-date: uint,
    end-date: uint,
    total-cost: uint,
    active: bool
  }
)

(define-data-var equipment-counter uint u0)
(define-data-var reservation-counter uint u0)

(define-public (register-equipment (name (string-ascii 100)) (category (string-ascii 50)) (daily-rate uint))
  (let
    (
      (equipment-id (+ (var-get equipment-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set equipment
      { equipment-id: equipment-id }
      {
        name: name,
        category: category,
        daily-rate: daily-rate,
        available: true,
        owner: contract-owner
      }
    )
    (var-set equipment-counter equipment-id)
    (ok equipment-id)
  )
)

(define-public (create-reservation (equipment-id uint) (start-date uint) (end-date uint))
  (let
    (
      (equipment-data (unwrap! (map-get? equipment { equipment-id: equipment-id }) err-not-found))
      (reservation-id (+ (var-get reservation-counter) u1))
      (rental-days (- end-date start-date))
      (total-cost (* rental-days (get daily-rate equipment-data)))
    )
    (asserts! (get available equipment-data) err-unavailable)
    (asserts! (> end-date start-date) err-invalid-dates)
    (map-set equipment
      { equipment-id: equipment-id }
      (merge equipment-data { available: false })
    )
    (map-set reservations
      { reservation-id: reservation-id }
      {
        equipment-id: equipment-id,
        renter: tx-sender,
        start-date: start-date,
        end-date: end-date,
        total-cost: total-cost,
        active: true
      }
    )
    (var-set reservation-counter reservation-id)
    (ok reservation-id)
  )
)

(define-public (complete-reservation (reservation-id uint))
  (let
    (
      (reservation-data (unwrap! (map-get? reservations { reservation-id: reservation-id }) err-not-found))
      (equipment-data (unwrap! (map-get? equipment { equipment-id: (get equipment-id reservation-data) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get renter reservation-data)) err-unauthorized)
    (asserts! (get active reservation-data) err-not-found)
    (map-set reservations
      { reservation-id: reservation-id }
      (merge reservation-data { active: false })
    )
    (map-set equipment
      { equipment-id: (get equipment-id reservation-data) }
      (merge equipment-data { available: true })
    )
    (ok true)
  )
)

(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment { equipment-id: equipment-id })
)

(define-read-only (get-reservation (reservation-id uint))
  (map-get? reservations { reservation-id: reservation-id })
)

(define-read-only (get-equipment-count)
  (ok (var-get equipment-counter))
)

(define-read-only (get-reservation-count)
  (ok (var-get reservation-counter))
)


;; title: equipment-rental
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

