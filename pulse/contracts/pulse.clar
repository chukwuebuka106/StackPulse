;; StackPulse - Real-time dApp Analytics Platform
;; This contract tracks and stores analytics data for dApps on Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-data (err u103))

;; Data Variables
(define-data-var platform-fee uint u100) ;; 1% fee in basis points

;; Data Maps
;; Store registered dApps
(define-map dapps 
    principal 
    {
        name: (string-ascii 50),
        description: (string-ascii 200),
        owner: principal,
        registered-at: uint,
        active: bool
    }
)

;; Store analytics events
(define-map analytics-events
    {dapp: principal, event-id: uint}
    {
        event-type: (string-ascii 50),
        user: principal,
        timestamp: uint,
        metadata: (string-ascii 500)
    }
)

;; Store aggregated metrics per dApp
(define-map dapp-metrics
    principal
    {
        total-users: uint,
        total-transactions: uint,
        total-volume: uint,
        last-updated: uint
    }
)

;; Track event counters per dApp
(define-map event-counters principal uint)

;; Read-only functions
(define-read-only (get-dapp (dapp-address principal))
    (map-get? dapps dapp-address)
)

(define-read-only (get-dapp-metrics (dapp-address principal))
    (map-get? dapp-metrics dapp-address)
)

(define-read-only (get-analytics-event (dapp-address principal) (event-id uint))
    (map-get? analytics-events {dapp: dapp-address, event-id: event-id})
)

(define-read-only (get-event-count (dapp-address principal))
    (default-to u0 (map-get? event-counters dapp-address))
)

(define-read-only (get-platform-fee)
    (var-get platform-fee)
)

;; Public functions
;; Register a new dApp for analytics tracking
(define-public (register-dapp (name (string-ascii 50)) (description (string-ascii 200)))
    (let
        (
            (dapp-address tx-sender)
        )
        (asserts! (is-none (map-get? dapps dapp-address)) err-already-exists)
        (asserts! (> (len name) u0) err-invalid-data)
        
        (map-set dapps
            dapp-address
            {
                name: name,
                description: description,
                owner: tx-sender,
                registered-at: block-height,
                active: true
            }
        )
        
        (map-set dapp-metrics
            dapp-address
            {
                total-users: u0,
                total-transactions: u0,
                total-volume: u0,
                last-updated: block-height
            }
        )
        
        (map-set event-counters dapp-address u0)
        
        (ok true)
    )
)

;; Track an analytics event
(define-public (track-event 
    (dapp-address principal) 
    (event-type (string-ascii 50)) 
    (metadata (string-ascii 500)))
    (let
        (
            (dapp-info (unwrap! (map-get? dapps dapp-address) err-not-found))
            (current-count (default-to u0 (map-get? event-counters dapp-address)))
            (new-count (+ current-count u1))
        )
        (asserts! (get active dapp-info) err-invalid-data)
        
        (map-set analytics-events
            {dapp: dapp-address, event-id: new-count}
            {
                event-type: event-type,
                user: tx-sender,
                timestamp: block-height,
                metadata: metadata
            }
        )
        
        (map-set event-counters dapp-address new-count)
        
        (ok new-count)
    )
)

;; Update dApp metrics (called by dApp owners or authorized analytics processors)
(define-public (update-metrics 
    (dapp-address principal)
    (users uint)
    (transactions uint)
    (volume uint))
    (let
        (
            (dapp-info (unwrap! (map-get? dapps dapp-address) err-not-found))
            (current-metrics (unwrap! (map-get? dapp-metrics dapp-address) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner dapp-info)) err-owner-only)
        
        (map-set dapp-metrics
            dapp-address
            {
                total-users: (+ (get total-users current-metrics) users),
                total-transactions: (+ (get total-transactions current-metrics) transactions),
                total-volume: (+ (get total-volume current-metrics) volume),
                last-updated: block-height
            }
        )
        
        (ok true)
    )
)

;; Toggle dApp active status
(define-public (toggle-dapp-status (dapp-address principal))
    (let
        (
            (dapp-info (unwrap! (map-get? dapps dapp-address) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner dapp-info)) err-owner-only)
        
        (map-set dapps
            dapp-address
            (merge dapp-info {active: (not (get active dapp-info))})
        )
        
        (ok true)
    )
)

;; Admin function to set platform fee
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-data) ;; Max 10%
        (var-set platform-fee new-fee)
        (ok true)
    )
)