;; CompostX - Community Compost Token Smart Contract
;; Incentivizes waste composting through blockchain rewards
;; Author: CompostX Team
;; Version: 1.0.0

;; Token definitions
(define-fungible-token compost-token)

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-already-validated (err u106))
(define-constant err-invalid-compost-type (err u107))

;; Compost type constants
(define-constant compost-organic u1)
(define-constant compost-yard u2)
(define-constant compost-paper u3)
(define-constant compost-other u4)

;; Reward rates per kg (in micro-tokens)
(define-constant reward-organic u100000000) ;; 100 CMPX per kg
(define-constant reward-yard u80000000)    ;; 80 CMPX per kg
(define-constant reward-paper u60000000)   ;; 60 CMPX per kg
(define-constant reward-other u40000000)   ;; 40 CMPX per kg

;; Validation reward percentage
(define-constant validation-reward-percent u5)

;; Maximum token supply (1 billion tokens)
(define-constant max-supply u1000000000000000)

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var activity-counter uint u0)
(define-data-var total-compost-weight uint u0)
(define-data-var validator-reward-pool uint u0)

;; Data maps
(define-map token-balances principal uint)
(define-map user-total-compost principal uint)
(define-map user-activity-count principal uint)
(define-map validators principal bool)

;; Compost activity structure
(define-map compost-activities
    uint ;; activity-id
    {
        user: principal,
        compost-type: uint,
        weight-kg: uint,
        timestamp: uint,
        validated: bool,
        validator: (optional principal),
        reward-amount: uint
    }
)

;; User statistics
(define-map user-stats
    principal
    {
        total-weight: uint,
        total-activities: uint,
        total-rewards: uint,
        last-activity: uint
    }
)

;; Leaderboard entries (top 10)
(define-map leaderboard
    uint ;; rank (1-10)
    {
        user: principal,
        total-weight: uint,
        total-rewards: uint
    }
)

;; Public functions

;; Initialize contract
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set validators contract-owner true)
        (ok true)
    )
)

;; Register a new compost activity
(define-public (register-compost-activity (compost-type uint) (weight-kg uint))
    (let
        (
            (activity-id (+ (var-get activity-counter) u1))
            (current-time stacks-block-height)
        )
        (asserts! (and (>= compost-type u1) (<= compost-type u4)) err-invalid-compost-type)
        (asserts! (> weight-kg u0) err-invalid-amount)
        
        (map-set compost-activities activity-id
            {
                user: tx-sender,
                compost-type: compost-type,
                weight-kg: weight-kg,
                timestamp: current-time,
                validated: false,
                validator: none,
                reward-amount: u0
            }
        )
        
        (var-set activity-counter activity-id)
        (var-set total-compost-weight (+ (var-get total-compost-weight) weight-kg))
        
        ;; Update user activity count
        (map-set user-activity-count tx-sender
            (+ (default-to u0 (map-get? user-activity-count tx-sender)) u1)
        )
        
        (ok activity-id)
    )
)

;; Validate a compost activity (only validators)
(define-public (validate-activity (activity-id uint))
    (let
        (
            (activity (unwrap! (map-get? compost-activities activity-id) err-not-found))
            (reward-amount (calculate-reward (get compost-type activity) (get weight-kg activity)))
            (validation-reward (/ (* reward-amount validation-reward-percent) u100))
        )
        (asserts! (default-to false (map-get? validators tx-sender)) err-unauthorized)
        (asserts! (not (get validated activity)) err-already-validated)
        
        ;; Update activity as validated
        (map-set compost-activities activity-id
            (merge activity
                {
                    validated: true,
                    validator: (some tx-sender),
                    reward-amount: reward-amount
                }
            )
        )
        
        ;; Mint rewards to user
        (try! (mint-tokens (get user activity) reward-amount))
        
        ;; Mint validation reward to validator
        (try! (mint-tokens tx-sender validation-reward))
        
        ;; Update user statistics
        (update-user-stats (get user activity) (get weight-kg activity) reward-amount)
        
        ;; Update leaderboard
        (update-leaderboard (get user activity))
        
        (ok true)
    )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (<= amount (get-balance sender)) err-insufficient-balance)
        
        (try! (ft-transfer? compost-token amount sender recipient))
        
        ;; Update balance maps
        (map-set token-balances sender (- (get-balance sender) amount))
        (map-set token-balances recipient (+ (get-balance recipient) amount))
        
        (print { action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo })
        (ok true)
    )
)

;; Add a new validator (only owner)
(define-public (add-validator (validator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set validators validator true)
        (ok true)
    )
)

;; Remove a validator (only owner)
(define-public (remove-validator (validator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (is-eq validator contract-owner)) err-unauthorized)
        (map-delete validators validator)
        (ok true)
    )
)

;; Read-only functions

;; Get token balance
(define-read-only (get-balance (account principal))
    (default-to u0 (map-get? token-balances account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (var-get total-supply)
)

;; Get activity details
(define-read-only (get-activity (activity-id uint))
    (map-get? compost-activities activity-id)
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
    (map-get? user-stats user)
)

;; Get total compost weight processed
(define-read-only (get-total-compost-weight)
    (var-get total-compost-weight)
)

;; Get activity counter
(define-read-only (get-activity-counter)
    (var-get activity-counter)
)

;; Check if address is validator
(define-read-only (is-validator (address principal))
    (default-to false (map-get? validators address))
)

;; Get leaderboard entry
(define-read-only (get-leaderboard-entry (rank uint))
    (map-get? leaderboard rank)
)

;; Get user's total compost weight
(define-read-only (get-user-total-weight (user principal))
    (default-to u0 (map-get? user-total-compost user))
)

;; Get user's activity count
(define-read-only (get-user-activity-count (user principal))
    (default-to u0 (map-get? user-activity-count user))
)

;; Private functions

;; Calculate reward based on compost type and weight
(define-private (calculate-reward (compost-type uint) (weight-kg uint))
    (let
        (
            (base-rate
                (if (is-eq compost-type compost-organic) reward-organic
                (if (is-eq compost-type compost-yard) reward-yard
                (if (is-eq compost-type compost-paper) reward-paper
                    reward-other
                )))
            )
        )
        (* base-rate weight-kg)
    )
)

;; Mint new tokens
(define-private (mint-tokens (recipient principal) (amount uint))
    (let
        (
            (new-supply (+ (var-get total-supply) amount))
        )
        (asserts! (<= new-supply max-supply) err-invalid-amount)
        
        (try! (ft-mint? compost-token amount recipient))
        (var-set total-supply new-supply)
        
        ;; Update balance map
        (map-set token-balances recipient (+ (get-balance recipient) amount))
        
        (ok true)
    )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (weight uint) (reward uint))
    (let
        (
            (current-stats (default-to 
                { total-weight: u0, total-activities: u0, total-rewards: u0, last-activity: u0 }
                (map-get? user-stats user)
            ))
            (new-stats
                {
                    total-weight: (+ (get total-weight current-stats) weight),
                    total-activities: (+ (get total-activities current-stats) u1),
                    total-rewards: (+ (get total-rewards current-stats) reward),
                    last-activity: stacks-block-height
                }
            )
        )
        (map-set user-stats user new-stats)
        (map-set user-total-compost user (get total-weight new-stats))
    )
)

;; Update leaderboard (simplified - updates if user is in top ranks)
(define-private (update-leaderboard (user principal))
    (let
        (
            (user-weight (get-user-total-weight user))
            (user-stats-data (default-to 
                { total-weight: u0, total-activities: u0, total-rewards: u0, last-activity: u0 }
                (map-get? user-stats user)
            ))
            (user-rewards (get total-rewards user-stats-data))
        )
        ;; Simple leaderboard update - in a full implementation, 
        ;; this would sort and maintain top 10
        (if (> user-weight u100) ;; Threshold for leaderboard entry
            (map-set leaderboard u1
                {
                    user: user,
                    total-weight: user-weight,
                    total-rewards: user-rewards
                }
            )
            false
        )
    )
)
