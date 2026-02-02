;; ArtFix - Digital Art Restoration Ledger
;; A comprehensive system for tracking artwork restoration and conservation processes

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-registered (err u105))
(define-constant err-already-completed (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-artwork-not-found (err u108))
(define-constant err-restoration-not-found (err u109))
(define-constant err-invalid-dimensions (err u110))
(define-constant err-invalid-year (err u111))
(define-constant err-conservator-inactive (err u112))
(define-constant err-report-exists (err u113))

;; Data Variables
(define-data-var artwork-id-nonce uint u0)
(define-data-var restoration-id-nonce uint u0)
(define-data-var report-id-nonce uint u0)
(define-data-var total-artworks uint u0)
(define-data-var total-restorations uint u0)
(define-data-var total-conservators uint u0)

;; Data Maps

;; Artwork Registry
(define-map artworks
  { artwork-id: uint }
  {
    title: (string-ascii 100),
    artist: (string-ascii 100),
    medium: (string-ascii 50),
    creation-year: uint,
    height-cm: uint,
    width-cm: uint,
    current-condition: (string-ascii 50),
    owner: principal,
    registration-date: uint,
    last-restoration-date: uint,
    restoration-count: uint,
    is-under-restoration: bool,
    current-location: (string-ascii 100),
    estimated-value: uint
  }
)

;; Conservator Registry
(define-map conservators
  { conservator: principal }
  {
    name: (string-ascii 100),
    specialization: (string-ascii 100),
    certification: (string-ascii 150),
    registration-date: uint,
    active-projects: uint,
    completed-restorations: uint,
    is-active: bool,
    reputation-score: uint
  }
)

;; Restoration Records
(define-map restoration-records
  { restoration-id: uint }
  {
    artwork-id: uint,
    conservator: principal,
    restoration-type: (string-ascii 50),
    start-date: uint,
    end-date: uint,
    technique-used: (string-ascii 200),
    materials-used: (string-ascii 200),
    environmental-temp: uint,
    environmental-humidity: uint,
    estimated-hours: uint,
    actual-hours: uint,
    is-completed: bool,
    completion-status: (string-ascii 50),
    notes: (string-ascii 300)
  }
)

;; Condition Reports
(define-map condition-reports
  { report-id: uint }
  {
    artwork-id: uint,
    restoration-id: uint,
    report-type: (string-ascii 20),
    inspector: principal,
    inspection-date: uint,
    structural-integrity: (string-ascii 50),
    surface-condition: (string-ascii 50),
    color-stability: (string-ascii 50),
    damage-description: (string-ascii 300),
    recommendations: (string-ascii 300)
  }
)

;; Artwork to Restoration Mapping
(define-map artwork-restorations
  { artwork-id: uint, restoration-index: uint }
  { restoration-id: uint }
)

;; Authorization Management
(define-map authorized-conservators
  { conservator: principal, artwork-id: uint }
  { authorized: bool, authorization-date: uint }
)

;; Material Usage Tracking
(define-map material-inventory
  { material-name: (string-ascii 100) }
  {
    quantity-used: uint,
    unit-measure: (string-ascii 20),
    cost-per-unit: uint,
    supplier: (string-ascii 100),
    last-used-date: uint
  }
)

;; Private Functions

(define-private (is-valid-condition (condition (string-ascii 50)))
  (or
    (is-eq condition "excellent")
    (is-eq condition "good")
    (is-eq condition "fair")
    (is-eq condition "moderate-damage")
    (is-eq condition "severe-damage")
    (is-eq condition "critical")
  )
)

(define-private (is-valid-restoration-type (rest-type (string-ascii 50)))
  (or
    (is-eq rest-type "cleaning")
    (is-eq rest-type "structural-repair")
    (is-eq rest-type "color-restoration")
    (is-eq rest-type "conservation")
    (is-eq rest-type "preservation")
    (is-eq rest-type "documentation")
  )
)

(define-private (increment-artwork-nonce)
  (let ((current-id (var-get artwork-id-nonce)))
    (var-set artwork-id-nonce (+ current-id u1))
    current-id
  )
)

(define-private (increment-restoration-nonce)
  (let ((current-id (var-get restoration-id-nonce)))
    (var-set restoration-id-nonce (+ current-id u1))
    current-id
  )
)

(define-private (increment-report-nonce)
  (let ((current-id (var-get report-id-nonce)))
    (var-set report-id-nonce (+ current-id u1))
    current-id
  )
)

;; Read-Only Functions

(define-read-only (get-artwork (artwork-id uint))
  (ok (map-get? artworks { artwork-id: artwork-id }))
)

(define-read-only (get-conservator (conservator principal))
  (ok (map-get? conservators { conservator: conservator }))
)

(define-read-only (get-restoration-record (restoration-id uint))
  (ok (map-get? restoration-records { restoration-id: restoration-id }))
)

(define-read-only (get-condition-report (report-id uint))
  (ok (map-get? condition-reports { report-id: report-id }))
)

(define-read-only (get-artwork-restoration-count (artwork-id uint))
  (match (map-get? artworks { artwork-id: artwork-id })
    artwork (ok (get restoration-count artwork))
    err-not-found
  )
)

(define-read-only (is-authorized-conservator (conservator principal) (artwork-id uint))
  (match (map-get? authorized-conservators { conservator: conservator, artwork-id: artwork-id })
    auth (ok (get authorized auth))
    (ok false)
  )
)

(define-read-only (is-conservator-registered (conservator principal))
  (match (map-get? conservators { conservator: conservator })
    conservator-data (ok (get is-active conservator-data))
    (ok false)
  )
)

(define-read-only (get-total-artworks)
  (ok (var-get total-artworks))
)

(define-read-only (get-total-restorations)
  (ok (var-get total-restorations))
)

(define-read-only (get-total-conservators)
  (ok (var-get total-conservators))
)

(define-read-only (get-material-info (material-name (string-ascii 100)))
  (ok (map-get? material-inventory { material-name: material-name }))
)

(define-read-only (get-artwork-restoration (artwork-id uint) (restoration-index uint))
  (ok (map-get? artwork-restorations { artwork-id: artwork-id, restoration-index: restoration-index }))
)

;; Public Functions

;; Register a new artwork in the system
(define-public (register-artwork
    (artwork-id uint)
    (title (string-ascii 100))
    (artist (string-ascii 100))
    (medium (string-ascii 50))
    (creation-year uint)
    (height-cm uint)
    (width-cm uint)
    (current-condition (string-ascii 50))
  )
  (let
    (
      (new-id (increment-artwork-nonce))
    )
    (asserts! (is-none (map-get? artworks { artwork-id: artwork-id })) err-already-exists)
    (asserts! (> height-cm u0) err-invalid-dimensions)
    (asserts! (> width-cm u0) err-invalid-dimensions)
    (asserts! (>= creation-year u1000) err-invalid-year)
    (asserts! (is-valid-condition current-condition) err-invalid-status)
    
    (map-set artworks
      { artwork-id: artwork-id }
      {
        title: title,
        artist: artist,
        medium: medium,
        creation-year: creation-year,
        height-cm: height-cm,
        width-cm: width-cm,
        current-condition: current-condition,
        owner: tx-sender,
        registration-date: u0,
        last-restoration-date: u0,
        restoration-count: u0,
        is-under-restoration: false,
        current-location: "conservation-lab",
        estimated-value: u0
      }
    )
    
    (var-set total-artworks (+ (var-get total-artworks) u1))
    (ok artwork-id)
  )
)

;; Register a new conservator
(define-public (register-conservator
    (name (string-ascii 100))
    (specialization (string-ascii 100))
    (certification (string-ascii 150))
  )
  (begin
    (asserts! (is-none (map-get? conservators { conservator: tx-sender })) err-already-exists)
    
    (map-set conservators
      { conservator: tx-sender }
      {
        name: name,
        specialization: specialization,
        certification: certification,
        registration-date: u0,
        active-projects: u0,
        completed-restorations: u0,
        is-active: true,
        reputation-score: u100
      }
    )
    
    (var-set total-conservators (+ (var-get total-conservators) u1))
    (ok true)
  )
)

;; Authorize a conservator for specific artwork
(define-public (authorize-conservator-for-artwork (conservator principal) (artwork-id uint))
  (let
    (
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
    )
    (asserts! (is-eq tx-sender (get owner artwork)) err-unauthorized)
    (asserts! (is-some (map-get? conservators { conservator: conservator })) err-not-registered)
    
    (map-set authorized-conservators
      { conservator: conservator, artwork-id: artwork-id }
      { authorized: true, authorization-date: u0 }
    )
    (ok true)
  )
)

;; Create a restoration entry
(define-public (create-restoration-entry
    (artwork-id uint)
    (restoration-type (string-ascii 50))
    (technique-used (string-ascii 200))
    (materials-used (string-ascii 200))
    (environmental-temp uint)
    (environmental-humidity uint)
    (estimated-hours uint)
  )
  (let
    (
      (restoration-id (increment-restoration-nonce))
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
      (conservator-data (unwrap! (map-get? conservators { conservator: tx-sender }) err-not-registered))
      (auth-record (map-get? authorized-conservators { conservator: tx-sender, artwork-id: artwork-id }))
      (is-authorized (match auth-record
        record (get authorized record)
        false
      ))
    )
    (asserts! (get is-active conservator-data) err-conservator-inactive)
    (asserts! is-authorized err-unauthorized)
    (asserts! (is-valid-restoration-type restoration-type) err-invalid-input)
    (asserts! (> estimated-hours u0) err-invalid-input)
    
    (map-set restoration-records
      { restoration-id: restoration-id }
      {
        artwork-id: artwork-id,
        conservator: tx-sender,
        restoration-type: restoration-type,
        start-date: u0,
        end-date: u0,
        technique-used: technique-used,
        materials-used: materials-used,
        environmental-temp: environmental-temp,
        environmental-humidity: environmental-humidity,
        estimated-hours: estimated-hours,
        actual-hours: u0,
        is-completed: false,
        completion-status: "in-progress",
        notes: ""
      }
    )
    
    ;; Update artwork restoration tracking
    (map-set artwork-restorations
      { artwork-id: artwork-id, restoration-index: (get restoration-count artwork) }
      { restoration-id: restoration-id }
    )
    
    ;; Update artwork status
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork { 
        is-under-restoration: true,
        restoration-count: (+ (get restoration-count artwork) u1)
      })
    )
    
    ;; Update conservator active projects
    (map-set conservators
      { conservator: tx-sender }
      (merge conservator-data { active-projects: (+ (get active-projects conservator-data) u1) })
    )
    
    (var-set total-restorations (+ (var-get total-restorations) u1))
    (ok restoration-id)
  )
)

;; Complete a restoration entry
(define-public (complete-restoration
    (restoration-id uint)
    (actual-hours uint)
    (completion-notes (string-ascii 300))
  )
  (let
    (
      (restoration (unwrap! (map-get? restoration-records { restoration-id: restoration-id }) err-restoration-not-found))
      (artwork-id (get artwork-id restoration))
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
      (conservator-data (unwrap! (map-get? conservators { conservator: tx-sender }) err-not-registered))
    )
    (asserts! (is-eq tx-sender (get conservator restoration)) err-unauthorized)
    (asserts! (not (get is-completed restoration)) err-already-completed)
    (asserts! (> actual-hours u0) err-invalid-input)
    
    ;; Update restoration record
    (map-set restoration-records
      { restoration-id: restoration-id }
      (merge restoration {
        end-date: u0,
        actual-hours: actual-hours,
        is-completed: true,
        completion-status: "completed",
        notes: completion-notes
      })
    )
    
    ;; Update artwork
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork {
        is-under-restoration: false,
        last-restoration-date: u0
      })
    )
    
    ;; Update conservator stats
    (map-set conservators
      { conservator: tx-sender }
      (merge conservator-data {
        active-projects: (- (get active-projects conservator-data) u1),
        completed-restorations: (+ (get completed-restorations conservator-data) u1),
        reputation-score: (+ (get reputation-score conservator-data) u10)
      })
    )
    
    (ok true)
  )
)

;; Update artwork condition
(define-public (update-artwork-condition (artwork-id uint) (new-condition (string-ascii 50)))
  (let
    (
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
    )
    (asserts! (is-eq tx-sender (get owner artwork)) err-unauthorized)
    (asserts! (is-valid-condition new-condition) err-invalid-status)
    
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork { current-condition: new-condition })
    )
    (ok true)
  )
)

;; Add a condition report
(define-public (add-condition-report
    (artwork-id uint)
    (restoration-id uint)
    (report-type (string-ascii 20))
    (structural-integrity (string-ascii 50))
    (surface-condition (string-ascii 50))
    (color-stability (string-ascii 50))
    (damage-description (string-ascii 300))
    (recommendations (string-ascii 300))
  )
  (let
    (
      (report-id (increment-report-nonce))
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
      (conservator-data (unwrap! (map-get? conservators { conservator: tx-sender }) err-not-registered))
    )
    (asserts! (get is-active conservator-data) err-conservator-inactive)
    (asserts! (or (is-eq report-type "pre-restoration") (is-eq report-type "post-restoration")) err-invalid-input)
    
    (map-set condition-reports
      { report-id: report-id }
      {
        artwork-id: artwork-id,
        restoration-id: restoration-id,
        report-type: report-type,
        inspector: tx-sender,
        inspection-date: u0,
        structural-integrity: structural-integrity,
        surface-condition: surface-condition,
        color-stability: color-stability,
        damage-description: damage-description,
        recommendations: recommendations
      }
    )
    
    (ok report-id)
  )
)

;; Update material inventory
(define-public (record-material-usage
    (material-name (string-ascii 100))
    (quantity-used uint)
    (unit-measure (string-ascii 20))
    (cost-per-unit uint)
    (supplier (string-ascii 100))
  )
  (let
    (
      (existing-material (map-get? material-inventory { material-name: material-name }))
      (conservator-data (unwrap! (map-get? conservators { conservator: tx-sender }) err-not-registered))
    )
    (asserts! (get is-active conservator-data) err-conservator-inactive)
    (asserts! (> quantity-used u0) err-invalid-input)
    
    (match existing-material
      material
        (map-set material-inventory
          { material-name: material-name }
          (merge material {
            quantity-used: (+ (get quantity-used material) quantity-used),
            cost-per-unit: cost-per-unit,
            last-used-date: u0
          })
        )
      (map-set material-inventory
        { material-name: material-name }
        {
          quantity-used: quantity-used,
          unit-measure: unit-measure,
          cost-per-unit: cost-per-unit,
          supplier: supplier,
          last-used-date: u0
        }
      )
    )
    (ok true)
  )
)

;; Update artwork location
(define-public (update-artwork-location (artwork-id uint) (new-location (string-ascii 100)))
  (let
    (
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
    )
    (asserts! (is-eq tx-sender (get owner artwork)) err-unauthorized)
    
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork { current-location: new-location })
    )
    (ok true)
  )
)

;; Update artwork estimated value
(define-public (update-artwork-value (artwork-id uint) (new-value uint))
  (let
    (
      (artwork (unwrap! (map-get? artworks { artwork-id: artwork-id }) err-artwork-not-found))
    )
    (asserts! (is-eq tx-sender (get owner artwork)) err-unauthorized)
    (asserts! (> new-value u0) err-invalid-input)
    
    (map-set artworks
      { artwork-id: artwork-id }
      (merge artwork { estimated-value: new-value })
    )
    (ok true)
  )
)

;; Deactivate conservator
(define-public (deactivate-conservator)
  (let
    (
      (conservator-data (unwrap! (map-get? conservators { conservator: tx-sender }) err-not-registered))
    )
    (asserts! (is-eq u0 (get active-projects conservator-data)) err-invalid-input)
    
    (map-set conservators
      { conservator: tx-sender }
      (merge conservator-data { is-active: false })
    )
    (ok true)
  )
)

;; Reactivate conservator
(define-public (reactivate-conservator)
  (let
    (
      (conservator-data (unwrap! (map-get? conservators { conservator: tx-sender }) err-not-registered))
    )
    (map-set conservators
      { conservator: tx-sender }
      (merge conservator-data { is-active: true })
    )
    (ok true)
  )
)

;; title: art-restoration-ledger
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

