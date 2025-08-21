;; Crop Management Contract
;; Tracks crop lifecycle, yields, and quality metrics

;; Constants
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-CROP-NOT-FOUND (err u301))
(define-constant ERR-INVALID-INPUT (err u302))
(define-constant ERR-INVALID-STAGE (err u303))

;; Data Variables
(define-data-var next-crop-id uint u1)

;; Data Maps
(define-map crops
  { crop-id: uint }
  {
    system-id: uint,
    variety: (string-ascii 100),
    planting-date: uint,
    expected-harvest: uint,
    current-stage: (string-ascii 20),
    planted-quantity: uint,
    status: (string-ascii 20)
  }
)

(define-map growth-stages
  { crop-id: uint, stage: (string-ascii 20) }
  {
    start-date: uint,
    duration-days: uint,
    health-score: uint,
    notes: (string-ascii 200)
  }
)

(define-map harvest-records
  { crop-id: uint, harvest-date: uint }
  {
    quantity-harvested: uint,
    quality-grade: (string-ascii 10),
    weight-grams: uint,
    market-value: uint,
    destination: (string-ascii 100)
  }
)

(define-map quality-metrics
  { crop-id: uint, test-date: uint }
  {
    nutrient-density: uint,
    pesticide-residue: uint,
    freshness-score: uint,
    appearance-score: uint,
    taste-score: uint
  }
)

;; Public Functions

;; Plant new crop
(define-public (plant-crop (system-id uint) (variety (string-ascii 100)) (expected-harvest uint) (planted-quantity uint))
  (let ((crop-id (var-get next-crop-id)))
    (asserts! (> planted-quantity u0) ERR-INVALID-INPUT)
    (asserts! (> (len variety) u0) ERR-INVALID-INPUT)
    (asserts! (> expected-harvest block-height) ERR-INVALID-INPUT)

    (map-set crops
      { crop-id: crop-id }
      {
        system-id: system-id,
        variety: variety,
        planting-date: block-height,
        expected-harvest: expected-harvest,
        current-stage: "germination",
        planted-quantity: planted-quantity,
        status: "growing"
      }
    )

    ;; Record initial growth stage
    (map-set growth-stages
      { crop-id: crop-id, stage: "germination" }
      {
        start-date: block-height,
        duration-days: u7,
        health-score: u100,
        notes: "Initial planting"
      }
    )

    (var-set next-crop-id (+ crop-id u1))
    (ok crop-id)
  )
)

;; Update growth stage
(define-public (update-growth-stage (crop-id uint) (new-stage (string-ascii 20)) (health-score uint) (notes (string-ascii 200)))
  (let ((crop (unwrap! (map-get? crops { crop-id: crop-id }) ERR-CROP-NOT-FOUND)))
    (asserts! (<= health-score u100) ERR-INVALID-INPUT)

    ;; Update crop's current stage
    (map-set crops
      { crop-id: crop-id }
      (merge crop { current-stage: new-stage })
    )

    ;; Record new growth stage
    (map-set growth-stages
      { crop-id: crop-id, stage: new-stage }
      {
        start-date: block-height,
        duration-days: u14, ;; Default 2 weeks
        health-score: health-score,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Record harvest
(define-public (record-harvest (crop-id uint) (quantity-harvested uint) (quality-grade (string-ascii 10)) (weight-grams uint) (market-value uint) (destination (string-ascii 100)))
  (let ((crop (unwrap! (map-get? crops { crop-id: crop-id }) ERR-CROP-NOT-FOUND)))
    (asserts! (> quantity-harvested u0) ERR-INVALID-INPUT)
    (asserts! (> weight-grams u0) ERR-INVALID-INPUT)

    ;; Update crop status to harvested
    (map-set crops
      { crop-id: crop-id }
      (merge crop { status: "harvested", current-stage: "harvested" })
    )

    ;; Record harvest details
    (map-set harvest-records
      { crop-id: crop-id, harvest-date: block-height }
      {
        quantity-harvested: quantity-harvested,
        quality-grade: quality-grade,
        weight-grams: weight-grams,
        market-value: market-value,
        destination: destination
      }
    )
    (ok true)
  )
)

;; Record quality test results
(define-public (record-quality-test (crop-id uint) (nutrient-density uint) (pesticide-residue uint) (freshness-score uint) (appearance-score uint) (taste-score uint))
  (begin
    (asserts! (is-some (map-get? crops { crop-id: crop-id })) ERR-CROP-NOT-FOUND)
    (asserts! (<= freshness-score u100) ERR-INVALID-INPUT)
    (asserts! (<= appearance-score u100) ERR-INVALID-INPUT)
    (asserts! (<= taste-score u100) ERR-INVALID-INPUT)

    (map-set quality-metrics
      { crop-id: crop-id, test-date: block-height }
      {
        nutrient-density: nutrient-density,
        pesticide-residue: pesticide-residue,
        freshness-score: freshness-score,
        appearance-score: appearance-score,
        taste-score: taste-score
      }
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get crop details
(define-read-only (get-crop (crop-id uint))
  (map-get? crops { crop-id: crop-id })
)

;; Get growth stage info
(define-read-only (get-growth-stage (crop-id uint) (stage (string-ascii 20)))
  (map-get? growth-stages { crop-id: crop-id, stage: stage })
)

;; Get harvest record
(define-read-only (get-harvest (crop-id uint) (harvest-date uint))
  (map-get? harvest-records { crop-id: crop-id, harvest-date: harvest-date })
)

;; Get quality metrics
(define-read-only (get-quality-metrics (crop-id uint) (test-date uint))
  (map-get? quality-metrics { crop-id: crop-id, test-date: test-date })
)

;; Calculate yield efficiency
(define-read-only (calculate-yield-efficiency (crop-id uint))
  (match (map-get? crops { crop-id: crop-id })
    crop
    (let ((planted (get planted-quantity crop)))
      (match (map-get? harvest-records { crop-id: crop-id, harvest-date: (get expected-harvest crop) })
        harvest
        (let ((harvested (get quantity-harvested harvest)))
          (if (> planted u0)
            (some (/ (* harvested u100) planted)) ;; Percentage yield
            none
          )
        )
        none
      )
    )
    none
  )
)
