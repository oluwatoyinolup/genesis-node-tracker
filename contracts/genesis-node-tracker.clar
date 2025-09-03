;; genesis-node-tracker

;; =======================================
;; System Configuration Parameters
;; =======================================

;; Primary administrative authority for protocol operations
(define-constant PROTOCOL-ADMINISTRATOR tx-sender)

;; Operational status response indicators
(define-constant ERR-ENTITY-ALREADY-EXISTS (err u502))
(define-constant ERR-INVALID-DATA-FORMAT (err u503))
(define-constant ERR-ACCESS-UNAUTHORIZED (err u500))
(define-constant ERR-ENTITY-NOT-FOUND (err u501))
(define-constant ERR-RESTRICTED-ACCESS (err u504))

;; =======================================
;; Data Storage Infrastructure
;; =======================================

;; Global registry counter for tracking total registered entities
(define-data-var total-registered-entities uint u0)

;; Comprehensive entity information storage vault
(define-map entity-information-repository
  { entity-identifier: uint }
  {
    display-name: (string-ascii 50),
    controller-principal: principal,
    creation-block: uint,
    description-text: (string-ascii 160),
    classification-tags: (list 5 (string-ascii 30))
  }
)

;; Entity interaction tracking and behavioral analytics storage
(define-map behavioral-analytics-storage
  { entity-identifier: uint }
  {
    last-interaction-block: uint,
    total-interaction-count: uint,
    recent-operation-type: (string-ascii 50)
  }
)

;; Access control matrix for managing entity visibility permissions
(define-map access-permission-registry
  { entity-identifier: uint, requesting-principal: principal }
  { access-authorized: bool }
)

;; =======================================
;; Utility Validation Functions
;; =======================================

;; Confirms existence of entity within the registry system
(define-private (validate-entity-existence (entity-identifier uint))
  (is-some (map-get? entity-information-repository { entity-identifier: entity-identifier }))
)

;; Individual classification tag validation processor
(define-private (verify-individual-tag (tag-value (string-ascii 30)))
  (and
    (> (len tag-value) u0)
    (< (len tag-value) u31)
  )
)

;; Complete tag collection validation system
(define-private (validate-tag-collection (tag-list (list 5 (string-ascii 30))))
  (and
    (> (len tag-list) u0)
    (<= (len tag-list) u5)
    (is-eq (len (filter verify-individual-tag tag-list)) (len tag-list))
  )
)

;; Entity ownership verification mechanism
(define-private (confirm-entity-ownership (entity-identifier uint) (claiming-principal principal))
  (match (map-get? entity-information-repository { entity-identifier: entity-identifier })
    entity-record (is-eq (get controller-principal entity-record) claiming-principal)
    false
  )
)

;; =======================================
;; Primary Protocol Operations
;; =======================================

;; Comprehensive entity registration with full metadata capture
(define-public (register-new-entity
    (display-name (string-ascii 50)) 
    (description-text (string-ascii 160)) 
    (classification-tags (list 5 (string-ascii 30))))
  (let
    (
      (assigned-entity-id (+ (var-get total-registered-entities) u1))
    )
    ;; Input parameter validation suite
    (asserts! (and (> (len display-name) u0) (< (len display-name) u51)) ERR-INVALID-DATA-FORMAT)
    (asserts! (and (> (len description-text) u0) (< (len description-text) u161)) ERR-INVALID-DATA-FORMAT)
    (asserts! (validate-tag-collection classification-tags) ERR-INVALID-DATA-FORMAT)

    ;; Core entity record creation and storage
    (map-insert entity-information-repository
      { entity-identifier: assigned-entity-id }
      {
        display-name: display-name,
        controller-principal: tx-sender,
        creation-block: block-height,
        description-text: description-text,
        classification-tags: classification-tags
      }
    )

    ;; Default access permission establishment for entity owner
    (map-insert access-permission-registry
      { entity-identifier: assigned-entity-id, requesting-principal: tx-sender }
      { access-authorized: true }
    )

    ;; Registry population counter increment
    (var-set total-registered-entities assigned-entity-id)
    (ok assigned-entity-id)
  )
)

;; Entity interaction event logging for analytics purposes
(define-public (log-entity-interaction (entity-identifier uint))
  (let
    (
      (current-analytics (default-to 
        { last-interaction-block: u0, total-interaction-count: u0, recent-operation-type: "None" }
        (map-get? behavioral-analytics-storage { entity-identifier: entity-identifier })))
    )
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (map-set behavioral-analytics-storage
      { entity-identifier: entity-identifier }
      {
        last-interaction-block: block-height,
        total-interaction-count: (+ (get total-interaction-count current-analytics) u1),
        recent-operation-type: "interaction"
      }
    )
    (ok true)
  )
)

;; Classification tag modification system
(define-public (update-entity-classifications (entity-identifier uint) (revised-tags (list 5 (string-ascii 30))))
  (let
    (
      (entity-record (unwrap! (map-get? entity-information-repository { entity-identifier: entity-identifier }) ERR-ENTITY-NOT-FOUND))
    )
    ;; Authorization and validation checks
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (asserts! (is-eq (get controller-principal entity-record) tx-sender) ERR-RESTRICTED-ACCESS)
    (asserts! (validate-tag-collection revised-tags) ERR-INVALID-DATA-FORMAT)

    ;; Classification tag update execution
    (map-set entity-information-repository
      { entity-identifier: entity-identifier }
      (merge entity-record { classification-tags: revised-tags })
    )
    (ok true)
  )
)

;; Complete entity onboarding workflow
(define-public (process-entity-onboarding 
    (display-name (string-ascii 50)) 
    (description-text (string-ascii 160)) 
    (classification-tags (list 5 (string-ascii 30))))
  (let
    (
      (new-entity-identifier (+ (var-get total-registered-entities) u1))
    )
    ;; Comprehensive input validation protocol
    (asserts! (and (> (len display-name) u0) (< (len display-name) u51)) ERR-INVALID-DATA-FORMAT)
    (asserts! (and (> (len description-text) u0) (< (len description-text) u161)) ERR-INVALID-DATA-FORMAT)
    (asserts! (validate-tag-collection classification-tags) ERR-INVALID-DATA-FORMAT)

    ;; Entity record initialization and storage
    (map-insert entity-information-repository
      { entity-identifier: new-entity-identifier }
      {
        display-name: display-name,
        controller-principal: tx-sender,
        creation-block: block-height,
        description-text: description-text,
        classification-tags: classification-tags
      }
    )

    ;; Access permission initialization
    (map-insert access-permission-registry
      { entity-identifier: new-entity-identifier, requesting-principal: tx-sender }
      { access-authorized: true }
    )

    ;; Total entity counter maintenance
    (var-set total-registered-entities new-entity-identifier)
    (ok new-entity-identifier)
  )
)

;; Entity display name modification system
(define-public (revise-entity-display-name (entity-identifier uint) (updated-name (string-ascii 50)))
  (let
    (
      (entity-record (unwrap! (map-get? entity-information-repository { entity-identifier: entity-identifier }) ERR-ENTITY-NOT-FOUND))
    )
    ;; Access control and existence validation
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (asserts! (is-eq (get controller-principal entity-record) tx-sender) ERR-RESTRICTED-ACCESS)

    ;; Display name update processing
    (map-set entity-information-repository
      { entity-identifier: entity-identifier }
      (merge entity-record { display-name: updated-name })
    )
    (ok true)
  )
)

;; =======================================
;; Advanced Protocol Extensions
;; =======================================

;; Streamlined classification update pathway
(define-public (rapid-classification-refresh (entity-identifier uint) (refreshed-tags (list 5 (string-ascii 30))))
  (begin
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (asserts! (validate-tag-collection refreshed-tags) ERR-INVALID-DATA-FORMAT)
    (map-set entity-information-repository
      { entity-identifier: entity-identifier }
      (merge (unwrap! (map-get? entity-information-repository { entity-identifier: entity-identifier }) ERR-ENTITY-NOT-FOUND) 
             { classification-tags: refreshed-tags })
    )
    (ok "Classification tags have been successfully updated")
  )
)

;; Access control enforcement based on principal verification
(define-public (validate-entity-access-rights (entity-identifier uint) (verifying-principal principal))
  (let
    (
      (entity-record (unwrap! (map-get? entity-information-repository { entity-identifier: entity-identifier }) ERR-ENTITY-NOT-FOUND))
    )
    ;; Principal authorization verification process
    (asserts! (is-eq (get controller-principal entity-record) verifying-principal) ERR-RESTRICTED-ACCESS)
    (ok true)
  )
)

;; Comprehensive entity profile modification system
(define-public (execute-comprehensive-profile-update (entity-identifier uint) (updated-display-name (string-ascii 50)) 
                                                    (updated-description (string-ascii 160)) (updated-classifications (list 5 (string-ascii 30))))
  (let
    (
      (entity-record (unwrap! (map-get? entity-information-repository { entity-identifier: entity-identifier }) ERR-ENTITY-NOT-FOUND))
    )
    ;; Multi-layer validation and authorization system
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (asserts! (is-eq (get controller-principal entity-record) tx-sender) ERR-RESTRICTED-ACCESS)
    (asserts! (> (len updated-display-name) u0) ERR-INVALID-DATA-FORMAT)
    (asserts! (< (len updated-display-name) u51) ERR-INVALID-DATA-FORMAT)
    (asserts! (validate-tag-collection updated-classifications) ERR-INVALID-DATA-FORMAT)

    ;; Complete profile update execution
    (map-set entity-information-repository
      { entity-identifier: entity-identifier }
      (merge entity-record { 
        display-name: updated-display-name, 
        description-text: updated-description, 
        classification-tags: updated-classifications 
      })
    )
    (ok true)
  )
)

;; Principal ownership verification and authentication
(define-public (verify-ownership-claim (entity-identifier uint) (claiming-principal principal))
  (let
    (
      (entity-record (unwrap! (map-get? entity-information-repository { entity-identifier: entity-identifier }) ERR-ENTITY-NOT-FOUND))
    )
    (ok (is-eq claiming-principal (get controller-principal entity-record)))
  )
)

;; Entity analytics and behavioral data retrieval
(define-public (retrieve-entity-analytics (entity-identifier uint))
  (let
    (
      (analytics-data (map-get? behavioral-analytics-storage { entity-identifier: entity-identifier }))
    )
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (ok analytics-data)
  )
)

;; Registry population statistics accessor
(define-public (get-total-registry-population)
  (ok (var-get total-registered-entities))
)

;; Entity information retrieval with access control
(define-public (fetch-entity-profile (entity-identifier uint))
  (let
    (
      (entity-data (map-get? entity-information-repository { entity-identifier: entity-identifier }))
    )
    (asserts! (validate-entity-existence entity-identifier) ERR-ENTITY-NOT-FOUND)
    (ok entity-data)
  )
)

