;; Fleet Management System Smart Contract
;; Comprehensive vehicle, driver, and maintenance tracking

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VEHICLE-NOT-FOUND (err u101))
(define-constant ERR-DRIVER-NOT-FOUND (err u102))
(define-constant ERR-VEHICLE-ALREADY-EXISTS (err u103))
(define-constant ERR-DRIVER-ALREADY-EXISTS (err u104))
(define-constant ERR-VEHICLE-IN-USE (err u105))
(define-constant ERR-INVALID-STATUS (err u106))
(define-constant ERR-MAINTENANCE-NOT-FOUND (err u107))
(define-constant ERR-INVALID-INPUT (err u108))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data structures
(define-map vehicles
  { vehicle-id: uint }
  {
    make: (string-ascii 50),
    model: (string-ascii 50),
    year: uint,
    license-plate: (string-ascii 20),
    status: (string-ascii 20),
    current-driver: (optional principal),
    mileage: uint,
    fuel-level: uint,
    created-at: uint
  }
)

(define-map drivers
  { driver-id: principal }
  {
    name: (string-ascii 100),
    license-number: (string-ascii 50),
    phone: (string-ascii 20),
    status: (string-ascii 20),
    current-vehicle: (optional uint),
    total-trips: uint,
    created-at: uint
  }
)

(define-map maintenance-records
  { record-id: uint }
  {
    vehicle-id: uint,
    maintenance-type: (string-ascii 50),
    description: (string-ascii 200),
    cost: uint,
    performed-at: uint,
    next-due: uint,
    mechanic: (string-ascii 100)
  }
)

(define-map trips
  { trip-id: uint }
  {
    vehicle-id: uint,
    driver-id: principal,
    start-location: (string-ascii 100),
    end-location: (string-ascii 100),
    start-time: uint,
    end-time: (optional uint),
    distance: uint,
    fuel-consumed: uint,
    status: (string-ascii 20)
  }
)

;; Data variables
(define-data-var next-vehicle-id uint u1)
(define-data-var next-record-id uint u1)
(define-data-var next-trip-id uint u1)

;; Validation functions
(define-private (is-valid-year (year uint))
  (and (>= year u1900) (<= year u2100))
)

(define-private (is-valid-string (input (string-ascii 200)))
  (> (len input) u0)
)

(define-private (is-valid-fuel (fuel uint))
  (<= fuel u100)
)

;; Authorization check
(define-private (is-authorized)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Vehicle management functions
(define-public (register-vehicle (make (string-ascii 50)) (model (string-ascii 50)) 
                                (year uint) (license-plate (string-ascii 20)))
  (let ((vehicle-id (var-get next-vehicle-id)))
    (if (and (is-authorized)
             (is-valid-string make)
             (is-valid-string model)
             (is-valid-year year)
             (is-valid-string license-plate))
      (if (is-none (map-get? vehicles { vehicle-id: vehicle-id }))
        (begin
          (map-set vehicles
            { vehicle-id: vehicle-id }
            {
              make: make,
              model: model,
              year: year,
              license-plate: license-plate,
              status: "available",
              current-driver: none,
              mileage: u0,
              fuel-level: u100,
              created-at: block-height
            }
          )
          (var-set next-vehicle-id (+ vehicle-id u1))
          (ok vehicle-id)
        )
        ERR-VEHICLE-ALREADY-EXISTS
      )
      (if (not (is-authorized)) ERR-NOT-AUTHORIZED ERR-INVALID-INPUT)
    )
  )
)

(define-public (update-vehicle-status (vehicle-id uint) (new-status (string-ascii 20)))
  (if (and (is-authorized) (> vehicle-id u0) (is-valid-string new-status))
    (match (map-get? vehicles { vehicle-id: vehicle-id })
      vehicle-data
      (begin
        (map-set vehicles
          { vehicle-id: vehicle-id }
          (merge vehicle-data { status: new-status })
        )
        (ok true)
      )
      ERR-VEHICLE-NOT-FOUND
    )
    (if (not (is-authorized)) ERR-NOT-AUTHORIZED ERR-INVALID-INPUT)
  )
)

(define-public (update-vehicle-mileage (vehicle-id uint) (new-mileage uint))
  (if (and (is-authorized) (> vehicle-id u0))
    (match (map-get? vehicles { vehicle-id: vehicle-id })
      vehicle-data
      (begin
        (map-set vehicles
          { vehicle-id: vehicle-id }
          (merge vehicle-data { mileage: new-mileage })
        )
        (ok true)
      )
      ERR-VEHICLE-NOT-FOUND
    )
    (if (not (is-authorized)) ERR-NOT-AUTHORIZED ERR-INVALID-INPUT)
  )
)

;; Driver management functions
(define-public (register-driver (driver-id principal) (name (string-ascii 100)) 
                               (license-number (string-ascii 50)) (phone (string-ascii 20)))
  (if (and (is-authorized) 
           (is-valid-string name)
           (is-valid-string license-number)
           (is-valid-string phone))
    (if (is-none (map-get? drivers { driver-id: driver-id }))
      (begin
        (map-set drivers
          { driver-id: driver-id }
          {
            name: name,
            license-number: license-number,
            phone: phone,
            status: "active",
            current-vehicle: none,
            total-trips: u0,
            created-at: block-height
          }
        )
        (ok true)
      )
      ERR-DRIVER-ALREADY-EXISTS
    )
    (if (not (is-authorized)) ERR-NOT-AUTHORIZED ERR-INVALID-INPUT)
  )
)

(define-public (assign-vehicle-to-driver (vehicle-id uint) (driver-id principal))
  (if (and (is-authorized) (> vehicle-id u0))
    (let ((vehicle-data (map-get? vehicles { vehicle-id: vehicle-id }))
          (driver-data (map-get? drivers { driver-id: driver-id })))
      (if (and (is-some vehicle-data) (is-some driver-data))
        (let ((vehicle (unwrap-panic vehicle-data))
              (driver (unwrap-panic driver-data)))
          (if (and (is-eq (get status vehicle) "available")
                   (is-eq (get status driver) "active")
                   (is-none (get current-vehicle driver)))
            (begin
              (map-set vehicles
                { vehicle-id: vehicle-id }
                (merge vehicle { 
                  status: "assigned",
                  current-driver: (some driver-id)
                })
              )
              (map-set drivers
                { driver-id: driver-id }
                (merge driver { 
                  current-vehicle: (some vehicle-id)
                })
              )
              (ok true)
            )
            ERR-VEHICLE-IN-USE
          )
        )
        (if (is-none vehicle-data) ERR-VEHICLE-NOT-FOUND ERR-DRIVER-NOT-FOUND)
      )
    )
    (if (not (is-authorized)) ERR-NOT-AUTHORIZED ERR-INVALID-INPUT)
  )
)

;; Maintenance management
(define-public (add-maintenance-record (vehicle-id uint) (maintenance-type (string-ascii 50))
                                      (description (string-ascii 200)) (cost uint)
                                      (next-due uint) (mechanic (string-ascii 100)))
  (let ((record-id (var-get next-record-id)))
    (if (and (is-authorized)
             (> vehicle-id u0)
             (is-valid-string maintenance-type)
             (is-valid-string description)
             (is-valid-string mechanic)
             (> next-due block-height))
      (if (is-some (map-get? vehicles { vehicle-id: vehicle-id }))
        (begin
          (map-set maintenance-records
            { record-id: record-id }
            {
              vehicle-id: vehicle-id,
              maintenance-type: maintenance-type,
              description: description,
              cost: cost,
              performed-at: block-height,
              next-due: next-due,
              mechanic: mechanic
            }
          )
          (var-set next-record-id (+ record-id u1))
          (ok record-id)
        )
        ERR-VEHICLE-NOT-FOUND
      )
      (if (not (is-authorized)) ERR-NOT-AUTHORIZED ERR-INVALID-INPUT)
    )
  )
)

;; Trip management
(define-public (start-trip (vehicle-id uint) (driver-id principal) 
                          (start-location (string-ascii 100)) (end-location (string-ascii 100)))
  (let ((trip-id (var-get next-trip-id)))
    (if (and (or (is-authorized) (is-eq tx-sender driver-id))
             (> vehicle-id u0)
             (is-valid-string start-location)
             (is-valid-string end-location))
      (let ((vehicle-data (map-get? vehicles { vehicle-id: vehicle-id }))
            (driver-data (map-get? drivers { driver-id: driver-id })))
        (if (and (is-some vehicle-data) (is-some driver-data))
          (let ((vehicle (unwrap-panic vehicle-data))
                (driver (unwrap-panic driver-data)))
            (if (and (is-eq (get status vehicle) "assigned")
                     (is-eq (some driver-id) (get current-driver vehicle)))
              (begin
                (map-set trips
                  { trip-id: trip-id }
                  {
                    vehicle-id: vehicle-id,
                    driver-id: driver-id,
                    start-location: start-location,
                    end-location: end-location,
                    start-time: block-height,
                    end-time: none,
                    distance: u0,
                    fuel-consumed: u0,
                    status: "in-progress"
                  }
                )
                (map-set vehicles
                  { vehicle-id: vehicle-id }
                  (merge vehicle { status: "in-trip" })
                )
                (var-set next-trip-id (+ trip-id u1))
                (ok trip-id)
              )
              ERR-VEHICLE-IN-USE
            )
          )
          (if (is-none vehicle-data) ERR-VEHICLE-NOT-FOUND ERR-DRIVER-NOT-FOUND)
        )
      )
      ERR-INVALID-INPUT
    )
  )
)

(define-public (end-trip (trip-id uint) (distance uint) (fuel-consumed uint))
  (if (and (> trip-id u0) (is-valid-fuel fuel-consumed))
    (match (map-get? trips { trip-id: trip-id })
      trip-data
      (let ((driver-id (get driver-id trip-data))
            (vehicle-id (get vehicle-id trip-data)))
        (if (or (is-authorized) (is-eq tx-sender driver-id))
          (if (is-eq (get status trip-data) "in-progress")
            (begin
              (map-set trips
                { trip-id: trip-id }
                (merge trip-data {
                  end-time: (some block-height),
                  distance: distance,
                  fuel-consumed: fuel-consumed,
                  status: "completed"
                })
              )
              (match (map-get? vehicles { vehicle-id: vehicle-id })
                vehicle-data
                (map-set vehicles
                  { vehicle-id: vehicle-id }
                  (merge vehicle-data { 
                    status: "assigned",
                    mileage: (+ (get mileage vehicle-data) distance),
                    fuel-level: (if (>= (get fuel-level vehicle-data) fuel-consumed)
                                 (- (get fuel-level vehicle-data) fuel-consumed)
                                 u0)
                  })
                )
                false
              )
              (match (map-get? drivers { driver-id: driver-id })
                driver-data
                (map-set drivers
                  { driver-id: driver-id }
                  (merge driver-data { 
                    total-trips: (+ (get total-trips driver-data) u1)
                  })
                )
                false
              )
              (ok true)
            )
            ERR-INVALID-STATUS
          )
          ERR-NOT-AUTHORIZED
        )
      )
      ERR-VEHICLE-NOT-FOUND
    )
    ERR-INVALID-INPUT
  )
)

;; Read-only functions
(define-read-only (get-vehicle-info (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

(define-read-only (get-driver-info (driver-id principal))
  (map-get? drivers { driver-id: driver-id })
)

(define-read-only (get-maintenance-record (record-id uint))
  (map-get? maintenance-records { record-id: record-id })
)

(define-read-only (get-trip-info (trip-id uint))
  (map-get? trips { trip-id: trip-id })
)

(define-read-only (get-fleet-stats)
  (ok {
    total-vehicles: (- (var-get next-vehicle-id) u1),
    total-trips: (- (var-get next-trip-id) u1),
    total-maintenance-records: (- (var-get next-record-id) u1)
  })
)