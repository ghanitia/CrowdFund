;; CrowdFund - Quadratic Funding Smart Contract
;; A funding platform where contribution costs increase quadratically

;; Constants
(define-constant platform-treasury tx-sender)
(define-constant err-treasury-only (err u200))
(define-constant err-project-not-found (err u201))
(define-constant err-project-exists (err u202))
(define-constant err-insufficient-balance (err u203))
(define-constant err-funding-ended (err u204))
(define-constant err-invalid-amount (err u205))
(define-constant err-already-contributed (err u206))

;; Data Variables
(define-data-var project-counter uint u0)

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 128),
    details: (string-ascii 512),
    founder: principal,
    deadline-block: uint,
    total-contributions: uint,
    is-live: bool
  }
)

(define-map contributions
  { project-id: uint, contributor: principal }
  {
    contribution-amount: uint,
    fee-paid: uint
  }
)

(define-map project-funding
  { project-id: uint }
  { funding-total: uint }
)

;; Private Functions
(define-private (calculate-contribution-fee (amount uint))
  (* amount amount)
)

(define-private (is-project-live (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project-data
    (and 
      (get is-live project-data)
      (< burn-block-height (get deadline-block project-data))
    )
    false
  )
)

;; Public Functions

;; Launch a new project
(define-public (launch-project (name (string-ascii 128)) (details (string-ascii 512)) (duration-blocks uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (deadline-block (+ burn-block-height duration-blocks))
    )
    (asserts! (> (len name) u0) err-invalid-amount)
    (asserts! (> duration-blocks u0) err-invalid-amount)
    
    (map-set projects
      { project-id: project-id }
      {
        name: name,
        details: details,
        founder: tx-sender,
        deadline-block: deadline-block,
        total-contributions: u0,
        is-live: true
      }
    )
    
    (map-set project-funding
      { project-id: project-id }
      { funding-total: u0 }
    )
    
    (var-set project-counter project-id)
    (ok project-id)
  )
)

;; Make a contribution to a project
(define-public (contribute (project-id uint) (amount uint))
  (let
    (
      (fee (calculate-contribution-fee amount))
      (existing-contribution (map-get? contributions { project-id: project-id, contributor: tx-sender }))
      (project-data (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-project-live project-id) err-funding-ended)
    (asserts! (is-none existing-contribution) err-already-contributed)
    (asserts! (>= (stx-get-balance tx-sender) fee) err-insufficient-balance)
    
    ;; Transfer STX as contribution fee
    (try! (stx-transfer? fee tx-sender platform-treasury))
    
    ;; Record the contribution
    (map-set contributions
      { project-id: project-id, contributor: tx-sender }
      {
        contribution-amount: amount,
        fee-paid: fee
      }
    )
    
    ;; Update project funding total
    (match (map-get? project-funding { project-id: project-id })
      current-funding
      (map-set project-funding
        { project-id: project-id }
        { funding-total: (+ (get funding-total current-funding) amount) }
      )
      (map-set project-funding
        { project-id: project-id }
        { funding-total: amount }
      )
    )
    
    ;; Update total contributions count in project
    (map-set projects
      { project-id: project-id }
      (merge project-data { total-contributions: (+ (get total-contributions project-data) amount) })
    )
    
    (ok fee)
  )
)

;; End a project (only founder can end)
(define-public (end-project (project-id uint))
  (let
    (
      (project-data (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get founder project-data)) err-treasury-only)
    (asserts! (get is-live project-data) err-project-not-found)
    
    (map-set projects
      { project-id: project-id }
      (merge project-data { is-live: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get contribution details for a contributor on a project
(define-read-only (get-contribution (project-id uint) (contributor principal))
  (map-get? contributions { project-id: project-id, contributor: contributor })
)

;; Get total funding for a project
(define-read-only (get-project-funding (project-id uint))
  (map-get? project-funding { project-id: project-id })
)

;; Get current project counter
(define-read-only (get-project-counter)
  (var-get project-counter)
)

;; Calculate fee for a given contribution amount
(define-read-only (get-contribution-fee (amount uint))
  (calculate-contribution-fee amount)
)

;; Check if project is accepting contributions
(define-read-only (is-project-funding-active (project-id uint))
  (is-project-live project-id)
)

;; Get platform treasury
(define-read-only (get-platform-treasury)
  platform-treasury
)