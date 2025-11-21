;; title: SpaceMint
;; version: 1.0.0
;; summary: Space economy protocol for tokenizing asteroid mining and orbital resources
;; description: Protocol for creating synthetic instruments representing asteroid mining potential,
;;              orbital resource extraction rights, and commercial space development opportunities

;; traits
;;

;; token definitions
;; SIP-010 fungible token for SpaceMint governance and rewards
(define-fungible-token space-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-resource-depleted (err u106))
(define-constant err-extraction-locked (err u107))
(define-constant err-invalid-coordinates (err u108))

;; Asset types
(define-constant ASTEROID-MINING u1)
(define-constant ORBITAL-EXTRACTION u2)
(define-constant SPACE-DEVELOPMENT u3)

;; Resource types
(define-constant RESOURCE-PLATINUM u1)
(define-constant RESOURCE-WATER u2)
(define-constant RESOURCE-RARE-EARTH u3)
(define-constant RESOURCE-HELIUM3 u4)

;; data vars
;;
(define-data-var next-asset-id uint u1)
(define-data-var next-extraction-id uint u1)
(define-data-var total-resources-extracted uint u0)
(define-data-var protocol-fee-percentage uint u250) ;; 2.5% in basis points

;; data maps
;;

;; Space assets (asteroids, orbital zones, development sites)
(define-map space-assets
    uint
    {
        asset-type: uint,
        owner: principal,
        location-x: int,
        location-y: int,
        location-z: int,
        resource-type: uint,
        total-capacity: uint,
        remaining-capacity: uint,
        value-per-unit: uint,
        active: bool,
        created-at: uint
    }
)

;; Synthetic instruments representing ownership/rights
(define-map synthetic-positions
    { asset-id: uint, holder: principal }
    {
        shares: uint,
        entry-value: uint,
        last-extraction: uint,
        accumulated-yield: uint
    }
)

;; Resource extraction records
(define-map extraction-records
    uint
    {
        asset-id: uint,
        extractor: principal,
        resource-amount: uint,
        timestamp: uint,
        value-generated: uint
    }
)

;; Operator permissions for commercial operations
(define-map authorized-operators
    { asset-id: uint, operator: principal }
    bool
)

;; User balances and statistics
(define-map user-stats
    principal
    {
        total-assets-owned: uint,
        total-extractions: uint,
        total-value-generated: uint,
        reputation-score: uint
    }
)

;; public functions
;;

;; Initialize a new space asset (asteroid, orbital zone, or development site)
(define-public (create-space-asset
    (asset-type uint)
    (location-x int)
    (location-y int)
    (location-z int)
    (resource-type uint)
    (total-capacity uint)
    (value-per-unit uint))
    (let
        (
            (asset-id (var-get next-asset-id))
        )
        (asserts! (or (is-eq asset-type ASTEROID-MINING)
                     (is-eq asset-type ORBITAL-EXTRACTION)
                     (is-eq asset-type SPACE-DEVELOPMENT)) err-invalid-amount)
        (asserts! (> total-capacity u0) err-invalid-amount)
        (asserts! (> value-per-unit u0) err-invalid-amount)

        (map-set space-assets asset-id
            {
                asset-type: asset-type,
                owner: tx-sender,
                location-x: location-x,
                location-y: location-y,
                location-z: location-z,
                resource-type: resource-type,
                total-capacity: total-capacity,
                remaining-capacity: total-capacity,
                value-per-unit: value-per-unit,
                active: true,
                created-at: stacks-block-height
            }
        )

        ;; Initialize synthetic position for creator
        (map-set synthetic-positions
            { asset-id: asset-id, holder: tx-sender }
            {
                shares: total-capacity,
                entry-value: value-per-unit,
                last-extraction: stacks-block-height,
                accumulated-yield: u0
            }
        )

        ;; Update user stats
        (update-user-asset-count tx-sender u1)

        (var-set next-asset-id (+ asset-id u1))
        (ok asset-id)
    )
)

;; Acquire shares in a space asset (synthetic instrument)
(define-public (acquire-synthetic-position (asset-id uint) (shares uint))
    (let
        (
            (asset (unwrap! (map-get? space-assets asset-id) err-not-found))
            (current-position (default-to
                {
                    shares: u0,
                    entry-value: u0,
                    last-extraction: stacks-block-height,
                    accumulated-yield: u0
                }
                (map-get? synthetic-positions { asset-id: asset-id, holder: tx-sender })
            ))
            (cost (* shares (get value-per-unit asset)))
        )
        (asserts! (get active asset) err-extraction-locked)
        (asserts! (>= (get remaining-capacity asset) shares) err-insufficient-balance)
        (asserts! (> shares u0) err-invalid-amount)

        ;; Update synthetic position
        (map-set synthetic-positions
            { asset-id: asset-id, holder: tx-sender }
            {
                shares: (+ (get shares current-position) shares),
                entry-value: (get value-per-unit asset),
                last-extraction: stacks-block-height,
                accumulated-yield: (get accumulated-yield current-position)
            }
        )

        ;; Update asset remaining capacity
        (map-set space-assets asset-id
            (merge asset { remaining-capacity: (- (get remaining-capacity asset) shares) })
        )

        (ok true)
    )
)

;; Extract resources from owned synthetic positions
(define-public (extract-resources (asset-id uint) (amount uint))
    (let
        (
            (asset (unwrap! (map-get? space-assets asset-id) err-not-found))
            (position (unwrap! (map-get? synthetic-positions { asset-id: asset-id, holder: tx-sender }) err-unauthorized))
            (extraction-id (var-get next-extraction-id))
            (value-generated (* amount (get value-per-unit asset)))
            (fee (/ (* value-generated (var-get protocol-fee-percentage)) u10000))
            (net-value (- value-generated fee))
        )
        (asserts! (get active asset) err-extraction-locked)
        (asserts! (>= (get shares position) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Record extraction
        (map-set extraction-records extraction-id
            {
                asset-id: asset-id,
                extractor: tx-sender,
                resource-amount: amount,
                timestamp: stacks-block-height,
                value-generated: value-generated
            }
        )

        ;; Update position
        (map-set synthetic-positions
            { asset-id: asset-id, holder: tx-sender }
            (merge position
                {
                    last-extraction: stacks-block-height,
                    accumulated-yield: (+ (get accumulated-yield position) net-value)
                }
            )
        )

        ;; Mint space tokens as rewards (1:1 with net value)
        (try! (ft-mint? space-token net-value tx-sender))

        ;; Update global stats
        (var-set total-resources-extracted (+ (var-get total-resources-extracted) amount))
        (var-set next-extraction-id (+ extraction-id u1))

        ;; Update user stats
        (update-user-extraction-stats tx-sender amount value-generated)

        (ok { extraction-id: extraction-id, value: net-value, fee: fee })
    )
)

;; Transfer synthetic position shares
(define-public (transfer-synthetic-shares
    (asset-id uint)
    (amount uint)
    (recipient principal))
    (let
        (
            (sender-position (unwrap! (map-get? synthetic-positions { asset-id: asset-id, holder: tx-sender }) err-not-found))
            (recipient-position (default-to
                {
                    shares: u0,
                    entry-value: u0,
                    last-extraction: stacks-block-height,
                    accumulated-yield: u0
                }
                (map-get? synthetic-positions { asset-id: asset-id, holder: recipient })
            ))
        )
        (asserts! (>= (get shares sender-position) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (not (is-eq tx-sender recipient)) err-invalid-amount)

        ;; Update sender position
        (map-set synthetic-positions
            { asset-id: asset-id, holder: tx-sender }
            (merge sender-position { shares: (- (get shares sender-position) amount) })
        )

        ;; Update recipient position
        (map-set synthetic-positions
            { asset-id: asset-id, holder: recipient }
            (merge recipient-position { shares: (+ (get shares recipient-position) amount) })
        )

        (ok true)
    )
)

;; Authorize operator for commercial operations
(define-public (authorize-operator (asset-id uint) (operator principal))
    (let
        (
            (asset (unwrap! (map-get? space-assets asset-id) err-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-owner-only)

        (map-set authorized-operators
            { asset-id: asset-id, operator: operator }
            true
        )
        (ok true)
    )
)

;; Revoke operator authorization
(define-public (revoke-operator (asset-id uint) (operator principal))
    (let
        (
            (asset (unwrap! (map-get? space-assets asset-id) err-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-owner-only)

        (map-delete authorized-operators { asset-id: asset-id, operator: operator })
        (ok true)
    )
)

;; Toggle asset active status (emergency pause)
(define-public (toggle-asset-status (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? space-assets asset-id) err-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-owner-only)

        (map-set space-assets asset-id
            (merge asset { active: (not (get active asset)) })
        )
        (ok true)
    )
)

;; Update protocol fee (owner only)
(define-public (set-protocol-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
        (var-set protocol-fee-percentage new-fee)
        (ok true)
    )
)

;; read-only functions
;;

;; Get space asset details
(define-read-only (get-space-asset (asset-id uint))
    (map-get? space-assets asset-id)
)

;; Get synthetic position
(define-read-only (get-synthetic-position (asset-id uint) (holder principal))
    (map-get? synthetic-positions { asset-id: asset-id, holder: holder })
)

;; Get extraction record
(define-read-only (get-extraction-record (extraction-id uint))
    (map-get? extraction-records extraction-id)
)

;; Check if operator is authorized
(define-read-only (is-authorized-operator (asset-id uint) (operator principal))
    (default-to false (map-get? authorized-operators { asset-id: asset-id, operator: operator }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (map-get? user-stats user)
)

;; Get protocol statistics
(define-read-only (get-protocol-stats)
    (ok {
        total-assets: (- (var-get next-asset-id) u1),
        total-extractions: (- (var-get next-extraction-id) u1),
        total-resources-extracted: (var-get total-resources-extracted),
        protocol-fee: (var-get protocol-fee-percentage)
    })
)

;; Get space token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance space-token account))
)

;; Get total space token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply space-token))
)

;; Calculate potential yield for a position
(define-read-only (calculate-yield (asset-id uint) (shares uint))
    (let
        (
            (asset (unwrap! (map-get? space-assets asset-id) err-not-found))
            (gross-value (* shares (get value-per-unit asset)))
            (fee (/ (* gross-value (var-get protocol-fee-percentage)) u10000))
        )
        (ok {
            gross-value: gross-value,
            fee: fee,
            net-value: (- gross-value fee)
        })
    )
)

;; private functions
;;

;; Update user asset count
(define-private (update-user-asset-count (user principal) (increment uint))
    (let
        (
            (current-stats (default-to
                {
                    total-assets-owned: u0,
                    total-extractions: u0,
                    total-value-generated: u0,
                    reputation-score: u0
                }
                (map-get? user-stats user)
            ))
        )
        (map-set user-stats user
            (merge current-stats
                {
                    total-assets-owned: (+ (get total-assets-owned current-stats) increment),
                    reputation-score: (+ (get reputation-score current-stats) u10)
                }
            )
        )
    )
)

;; Update user extraction statistics
(define-private (update-user-extraction-stats (user principal) (amount uint) (value uint))
    (let
        (
            (current-stats (default-to
                {
                    total-assets-owned: u0,
                    total-extractions: u0,
                    total-value-generated: u0,
                    reputation-score: u0
                }
                (map-get? user-stats user)
            ))
        )
        (map-set user-stats user
            (merge current-stats
                {
                    total-extractions: (+ (get total-extractions current-stats) u1),
                    total-value-generated: (+ (get total-value-generated current-stats) value),
                    reputation-score: (+ (get reputation-score current-stats) (/ amount u100))
                }
            )
        )
    )
)
