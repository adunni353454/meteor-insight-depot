;; meteor-insight-depot
;; and theoretical breakthroughs within distributed knowledge networks

;; =========================================
;; Core System Configuration Parameters
;; =========================================
;; Primary system administrator designation
(define-constant MATRIX-ADMINISTRATOR contract-caller)

;; System Error Response Codes
(define-constant ERR-DISCOVERY-MAGNITUDE-OUT-OF-BOUNDS (err u501))
(define-constant ERR-RESEARCHER-ACCESS-DENIED (err u502))
(define-constant ERR-RECIPIENT-VALIDATION-FAILED (err u503))
(define-constant ERR-ADMIN-PRIVILEGE-REQUIRED (err u504))
(define-constant ERR-RESEARCH-PERMISSIONS-INSUFFICIENT (err u505))
(define-constant ERR-DISCOVERY-RECORD-MISSING (err u506))
(define-constant ERR-DUPLICATE-DISCOVERY-ENTRY (err u507))
(define-constant ERR-DISCOVERY-METADATA-INVALID (err u508))

;; =========================================
;; Data Storage Architecture
;; =========================================
;; Research access authorization matrix
(define-map researcher-access-registry
  { discovery-id: uint, researcher-principal: principal }
  { access-granted: bool }
)

;; Global discovery sequence tracking variable
(define-data-var total-discoveries-recorded uint u0)

;; Primary stellar discovery database
(define-map stellar-discoveries-database
  { discovery-id: uint }
  {
    discovery-name: (string-ascii 64),
    research-author: principal,
    significance-rating: uint,
    recorded-timestamp: uint,
    research-summary: (string-ascii 128),
    scientific-categories: (list 10 (string-ascii 32))
  }
)

;; =========================================
;; Internal Validation and Utility Functions
;; =========================================
;; Verifies discovery record presence in database
(define-private (discovery-record-exists? (discovery-id uint))
  (is-some (map-get? stellar-discoveries-database { discovery-id: discovery-id }))
)

;; Validates researcher authorship credentials
(define-private (confirm-researcher-authorship? (discovery-id uint) (researcher-principal principal))
  (match (map-get? stellar-discoveries-database { discovery-id: discovery-id })
    discovery-data (is-eq (get research-author discovery-data) researcher-principal)
    false
  )
)

;; Text content length boundary verification
(define-private (verify-text-boundaries (content (string-ascii 64)) (minimum-chars uint) (maximum-chars uint))
  (and 
    (>= (len content) minimum-chars)
    (<= (len content) maximum-chars)
  )
)

;; Discovery counter advancement and retrieval
(define-private (advance-discovery-counter)
  (let ((current-counter-value (var-get total-discoveries-recorded)))
    (var-set total-discoveries-recorded (+ current-counter-value u1))
    (ok current-counter-value)
  )
)

;; Discovery significance level extraction
(define-private (extract-significance-level (discovery-id uint))
  (default-to u0 
    (get significance-rating 
      (map-get? stellar-discoveries-database { discovery-id: discovery-id })
    )
  )
)

;; Scientific category validation protocol
(define-private (validate-scientific-category? (category (string-ascii 32)))
  (and 
    (> (len category) u0)
    (< (len category) u33)
  )
)

;; Complete scientific categories validation
(define-private (validate-complete-categories-list? (categories (list 10 (string-ascii 32))))
  (and
    (> (len categories) u0)
    (<= (len categories) u10)
    (is-eq (len (filter validate-scientific-category? categories)) (len categories))
  )
)

;; =========================================
;; Core Public Interface Functions
;; =========================================
;; Records comprehensive stellar discovery information
(define-public (register-stellar-discovery (discovery-name (string-ascii 64)) (significance-rating uint) (research-summary (string-ascii 128)) (scientific-categories (list 10 (string-ascii 32))))
  (let
    (
      (assigned-discovery-id (+ (var-get total-discoveries-recorded) u1))
    )
    ;; Execute thorough input parameter validation
    (asserts! (and (> (len discovery-name) u0) (< (len discovery-name) u65)) ERR-DISCOVERY-METADATA-INVALID)
    (asserts! (and (> significance-rating u0) (< significance-rating u1000000000)) ERR-DISCOVERY-MAGNITUDE-OUT-OF-BOUNDS)
    (asserts! (and (> (len research-summary) u0) (< (len research-summary) u129)) ERR-DISCOVERY-METADATA-INVALID)
    (asserts! (validate-complete-categories-list? scientific-categories) ERR-DISCOVERY-METADATA-INVALID)

    ;; Store discovery information in primary database
    (map-insert stellar-discoveries-database
      { discovery-id: assigned-discovery-id }
      {
        discovery-name: discovery-name,
        research-author: contract-caller,
        significance-rating: significance-rating,
        recorded-timestamp: block-height,
        research-summary: research-summary,
        scientific-categories: scientific-categories
      }
    )

    ;; Establish researcher access privileges automatically
    (map-insert researcher-access-registry
      { discovery-id: assigned-discovery-id, researcher-principal: contract-caller }
      { access-granted: true }
    )

    ;; Update global discovery tracking counter
    (var-set total-discoveries-recorded assigned-discovery-id)
    (ok assigned-discovery-id)
  )
)

;; Provides research summary data for authorized users
(define-public (retrieve-research-summary (discovery-id uint))
  (let
    (
      (discovery-data (unwrap! (map-get? stellar-discoveries-database { discovery-id: discovery-id }) ERR-DISCOVERY-RECORD-MISSING))
    )
    (ok (get research-summary discovery-data))
  )
)

;; Confirms researcher authorization status for specific discoveries
(define-public (check-researcher-authorization (discovery-id uint) (researcher-principal principal))
  (let
    (
      (access-record (map-get? researcher-access-registry { discovery-id: discovery-id, researcher-principal: researcher-principal }))
    )
    (ok (is-some access-record))
  )
)

;; Calculates total scientific categories for discovery
(define-public (calculate-category-count (discovery-id uint))
  (let
    (
      (discovery-data (unwrap! (map-get? stellar-discoveries-database { discovery-id: discovery-id }) ERR-DISCOVERY-RECORD-MISSING))
    )
    (ok (len (get scientific-categories discovery-data)))
  )
)

;; Validates discovery name formatting requirements
(define-public (validate-discovery-name-format (discovery-name (string-ascii 64)))
  (ok (and (> (len discovery-name) u0) (<= (len discovery-name) u64)))
)

;; Reassigns discovery authorship to different researcher
(define-public (reassign-discovery-ownership (discovery-id uint) (target-researcher principal))
  (let
    (
      (discovery-data (unwrap! (map-get? stellar-discoveries-database { discovery-id: discovery-id }) ERR-DISCOVERY-RECORD-MISSING))
    )
    (asserts! (discovery-record-exists? discovery-id) ERR-DISCOVERY-RECORD-MISSING)
    (asserts! (is-eq (get research-author discovery-data) contract-caller) ERR-RESEARCHER-ACCESS-DENIED)

    ;; Execute ownership transfer in database
    (map-set stellar-discoveries-database
      { discovery-id: discovery-id }
      (merge discovery-data { research-author: target-researcher })
    )
    (ok true)
  )
)

;; Comprehensive discovery record modification system
(define-public (modify-discovery-metadata (discovery-id uint) (updated-name (string-ascii 64)) (updated-significance uint) (updated-summary (string-ascii 128)) (updated-categories (list 10 (string-ascii 32))))
  (let
    (
      (discovery-data (unwrap! (map-get? stellar-discoveries-database { discovery-id: discovery-id }) ERR-DISCOVERY-RECORD-MISSING))
    )
    ;; Authorization and input validation checks
    (asserts! (discovery-record-exists? discovery-id) ERR-DISCOVERY-RECORD-MISSING)
    (asserts! (is-eq (get research-author discovery-data) contract-caller) ERR-RESEARCHER-ACCESS-DENIED)
    (asserts! (and (> (len updated-name) u0) (< (len updated-name) u65)) ERR-DISCOVERY-METADATA-INVALID)
    (asserts! (and (> updated-significance u0) (< updated-significance u1000000000)) ERR-DISCOVERY-MAGNITUDE-OUT-OF-BOUNDS)
    (asserts! (and (> (len updated-summary) u0) (< (len updated-summary) u129)) ERR-DISCOVERY-METADATA-INVALID)
    (asserts! (validate-complete-categories-list? updated-categories) ERR-DISCOVERY-METADATA-INVALID)

    ;; Execute comprehensive metadata updates
    (map-set stellar-discoveries-database
      { discovery-id: discovery-id }
      (merge discovery-data { 
        discovery-name: updated-name, 
        significance-rating: updated-significance, 
        research-summary: updated-summary, 
        scientific-categories: updated-categories 
      })
    )
    (ok true)
  )
)

;; Permanently removes discovery from stellar database
(define-public (remove-stellar-discovery (discovery-id uint))
  (let
    (
      (discovery-data (unwrap! (map-get? stellar-discoveries-database { discovery-id: discovery-id }) ERR-DISCOVERY-RECORD-MISSING))
    )
    (asserts! (discovery-record-exists? discovery-id) ERR-DISCOVERY-RECORD-MISSING)
    (asserts! (is-eq (get research-author discovery-data) contract-caller) ERR-RESEARCHER-ACCESS-DENIED)

    ;; Execute permanent discovery removal from database
    (map-delete stellar-discoveries-database { discovery-id: discovery-id })
    (ok true)
  )
)

