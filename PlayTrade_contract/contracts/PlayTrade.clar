;; title: PlayTrade
;; version: 1.0.0
;; summary: Gaming economy protocol for play-to-earn mechanics and GameFi derivatives
;; description: Tokenizes play-to-earn mechanics, metaverse adoption, and gamefi revenue
;;              generation through on-chain derivatives

;; traits
;; (none for this implementation)

;; token definitions
(define-fungible-token playtrade-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-player-not-found (err u104))
(define-constant err-game-not-found (err u105))
(define-constant err-already-registered (err u106))
(define-constant err-invalid-reward-rate (err u107))
(define-constant err-derivative-expired (err u108))

;; Token decimals (6 decimals)
(define-constant token-decimals u1000000)

;; Initial supply: 1 billion tokens
(define-constant initial-supply u1000000000000000)

;; data vars
(define-data-var total-games-registered uint u0)
(define-data-var total-players-registered uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var protocol-fee-percentage uint u250) ;; 2.5% (basis points)
(define-data-var treasury-balance uint u0)

;; data maps

;; Player registry and stats
(define-map players
    principal
    {
        registered-at: uint,
        total-earned: uint,
        games-played: uint,
        reputation-score: uint
    }
)

;; Game registry
(define-map games
    uint ;; game-id
    {
        name: (string-ascii 50),
        developer: principal,
        reward-pool: uint,
        reward-rate: uint, ;; tokens per achievement point
        total-players: uint,
        active: bool,
        created-at: uint
    }
)

;; Player progress in games
(define-map player-game-stats
    {player: principal, game-id: uint}
    {
        achievement-points: uint,
        rewards-claimed: uint,
        last-claim-height: uint
    }
)

;; GameFi derivatives - revenue prediction contracts
(define-map revenue-derivatives
    uint ;; derivative-id
    {
        game-id: uint,
        creator: principal,
        predicted-revenue: uint,
        stake-amount: uint,
        expiry-height: uint,
        settled: bool,
        payout: uint
    }
)

(define-data-var next-derivative-id uint u0)

;; Metaverse assets
(define-map metaverse-assets
    {owner: principal, asset-id: uint}
    {
        asset-type: (string-ascii 30),
        value: uint,
        transferable: bool,
        game-id: uint
    }
)

(define-data-var next-asset-id uint u0)

;; Game developer authorizations
(define-map authorized-developers principal bool)

;; public functions

;; Initialize the contract and mint initial supply to contract owner
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (try! (ft-mint? playtrade-token initial-supply contract-owner))
        (ok true)
    )
)

;; Player registration
(define-public (register-player)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? players caller)) err-already-registered)
        (map-set players caller {
            registered-at: stacks-block-height,
            total-earned: u0,
            games-played: u0,
            reputation-score: u100 ;; Starting reputation
        })
        (var-set total-players-registered (+ (var-get total-players-registered) u1))
        (ok true)
    )
)

;; Register a new game (developer function)
(define-public (register-game (name (string-ascii 50)) (reward-pool uint) (reward-rate uint))
    (let
        (
            (game-id (+ (var-get total-games-registered) u1))
        )
        (asserts! (or (is-eq tx-sender contract-owner)
                     (default-to false (map-get? authorized-developers tx-sender)))
                  err-not-authorized)
        (asserts! (> reward-rate u0) err-invalid-reward-rate)
        (asserts! (> reward-pool u0) err-invalid-amount)

        ;; Transfer reward pool tokens from developer to contract
        (try! (ft-transfer? playtrade-token reward-pool tx-sender (as-contract tx-sender)))

        (map-set games game-id {
            name: name,
            developer: tx-sender,
            reward-pool: reward-pool,
            reward-rate: reward-rate,
            total-players: u0,
            active: true,
            created-at: stacks-block-height
        })
        (var-set total-games-registered game-id)
        (ok game-id)
    )
)

;; Record player achievement and calculate rewards
(define-public (record-achievement (player principal) (game-id uint) (achievement-points uint))
    (let
        (
            (game (unwrap! (map-get? games game-id) err-game-not-found))
            (current-stats (default-to
                {achievement-points: u0, rewards-claimed: u0, last-claim-height: u0}
                (map-get? player-game-stats {player: player, game-id: game-id})))
        )
        ;; Only game developer or contract owner can record achievements
        (asserts! (or (is-eq tx-sender (get developer game))
                     (is-eq tx-sender contract-owner))
                  err-not-authorized)
        (asserts! (get active game) err-game-not-found)
        (asserts! (is-some (map-get? players player)) err-player-not-found)

        ;; Update player stats for this game
        (map-set player-game-stats {player: player, game-id: game-id}
            (merge current-stats {
                achievement-points: (+ (get achievement-points current-stats) achievement-points)
            })
        )

        (ok true)
    )
)

;; Claim play-to-earn rewards
(define-public (claim-rewards (game-id uint))
    (let
        (
            (player tx-sender)
            (game (unwrap! (map-get? games game-id) err-game-not-found))
            (player-stats (unwrap! (map-get? player-game-stats {player: player, game-id: game-id})
                                   err-player-not-found))
            (player-data (unwrap! (map-get? players player) err-player-not-found))
            (unclaimed-points (- (get achievement-points player-stats)
                                (get rewards-claimed player-stats)))
            (reward-amount (* unclaimed-points (get reward-rate game)))
            (fee-amount (/ (* reward-amount (var-get protocol-fee-percentage)) u10000))
            (net-reward (- reward-amount fee-amount))
        )
        (asserts! (> unclaimed-points u0) err-invalid-amount)
        (asserts! (<= reward-amount (get reward-pool game)) err-insufficient-balance)

        ;; Transfer rewards from contract to player
        (try! (as-contract (ft-transfer? playtrade-token net-reward tx-sender player)))

        ;; Transfer fee to treasury
        (try! (as-contract (ft-transfer? playtrade-token fee-amount tx-sender contract-owner)))
        (var-set treasury-balance (+ (var-get treasury-balance) fee-amount))

        ;; Update game reward pool
        (map-set games game-id (merge game {
            reward-pool: (- (get reward-pool game) reward-amount)
        }))

        ;; Update player stats
        (map-set player-game-stats {player: player, game-id: game-id}
            (merge player-stats {
                rewards-claimed: (get achievement-points player-stats),
                last-claim-height: stacks-block-height
            })
        )

        ;; Update player totals
        (map-set players player (merge player-data {
            total-earned: (+ (get total-earned player-data) net-reward),
            reputation-score: (+ (get reputation-score player-data) u1)
        }))

        (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) net-reward))
        (ok net-reward)
    )
)

;; Create a revenue derivative contract
(define-public (create-revenue-derivative (game-id uint) (predicted-revenue uint)
                                          (stake-amount uint) (duration-blocks uint))
    (let
        (
            (derivative-id (var-get next-derivative-id))
            (game (unwrap! (map-get? games game-id) err-game-not-found))
        )
        (asserts! (> stake-amount u0) err-invalid-amount)
        (asserts! (> duration-blocks u0) err-invalid-amount)

        ;; Transfer stake to contract
        (try! (ft-transfer? playtrade-token stake-amount tx-sender (as-contract tx-sender)))

        (map-set revenue-derivatives derivative-id {
            game-id: game-id,
            creator: tx-sender,
            predicted-revenue: predicted-revenue,
            stake-amount: stake-amount,
            expiry-height: (+ stacks-block-height duration-blocks),
            settled: false,
            payout: u0
        })

        (var-set next-derivative-id (+ derivative-id u1))
        (ok derivative-id)
    )
)

;; Settle a revenue derivative
(define-public (settle-derivative (derivative-id uint) (actual-revenue uint))
    (let
        (
            (derivative (unwrap! (map-get? revenue-derivatives derivative-id) err-game-not-found))
            (game (unwrap! (map-get? games (get game-id derivative)) err-game-not-found))
        )
        (asserts! (or (is-eq tx-sender (get developer game))
                     (is-eq tx-sender contract-owner))
                  err-not-authorized)
        (asserts! (>= stacks-block-height (get expiry-height derivative)) err-derivative-expired)
        (asserts! (not (get settled derivative)) err-not-authorized)

        ;; Calculate payout based on prediction accuracy
        (let
            (
                (prediction-diff (if (> actual-revenue (get predicted-revenue derivative))
                                    (- actual-revenue (get predicted-revenue derivative))
                                    (- (get predicted-revenue derivative) actual-revenue)))
                (accuracy-percentage (if (is-eq actual-revenue u0)
                                        u0
                                        (/ (* (- actual-revenue prediction-diff) u10000) actual-revenue)))
                (payout (/ (* (get stake-amount derivative) accuracy-percentage) u10000))
            )

            ;; Transfer payout to creator
            (if (> payout u0)
                (try! (as-contract (ft-transfer? playtrade-token payout tx-sender (get creator derivative))))
                true
            )

            ;; Update derivative as settled
            (map-set revenue-derivatives derivative-id (merge derivative {
                settled: true,
                payout: payout
            }))

            (ok payout)
        )
    )
)

;; Mint metaverse asset
(define-public (mint-metaverse-asset (asset-type (string-ascii 30)) (value uint)
                                     (transferable bool) (game-id uint))
    (let
        (
            (asset-id (var-get next-asset-id))
            (game (unwrap! (map-get? games game-id) err-game-not-found))
        )
        (asserts! (or (is-eq tx-sender (get developer game))
                     (is-eq tx-sender contract-owner))
                  err-not-authorized)

        (map-set metaverse-assets {owner: tx-sender, asset-id: asset-id} {
            asset-type: asset-type,
            value: value,
            transferable: transferable,
            game-id: game-id
        })

        (var-set next-asset-id (+ asset-id u1))
        (ok asset-id)
    )
)

;; Transfer metaverse asset
(define-public (transfer-metaverse-asset (asset-id uint) (recipient principal))
    (let
        (
            (asset (unwrap! (map-get? metaverse-assets {owner: tx-sender, asset-id: asset-id})
                           err-not-authorized))
        )
        (asserts! (get transferable asset) err-not-authorized)

        ;; Remove from current owner
        (map-delete metaverse-assets {owner: tx-sender, asset-id: asset-id})

        ;; Add to new owner
        (map-set metaverse-assets {owner: recipient, asset-id: asset-id} asset)

        (ok true)
    )
)

;; Authorize game developer
(define-public (authorize-developer (developer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-developers developer true)
        (ok true)
    )
)

;; Revoke developer authorization
(define-public (revoke-developer (developer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-developers developer false)
        (ok true)
    )
)

;; Update protocol fee
(define-public (set-protocol-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
        (var-set protocol-fee-percentage new-fee)
        (ok true)
    )
)

;; read only functions

;; Get player info
(define-read-only (get-player-info (player principal))
    (map-get? players player)
)

;; Get game info
(define-read-only (get-game-info (game-id uint))
    (map-get? games game-id)
)

;; Get player game stats
(define-read-only (get-player-game-stats (player principal) (game-id uint))
    (map-get? player-game-stats {player: player, game-id: game-id})
)

;; Get derivative info
(define-read-only (get-derivative-info (derivative-id uint))
    (map-get? revenue-derivatives derivative-id)
)

;; Get metaverse asset
(define-read-only (get-metaverse-asset (owner principal) (asset-id uint))
    (map-get? metaverse-assets {owner: owner, asset-id: asset-id})
)

;; Get token balance
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance playtrade-token account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply playtrade-token))
)

;; Get protocol stats
(define-read-only (get-protocol-stats)
    (ok {
        total-games: (var-get total-games-registered),
        total-players: (var-get total-players-registered),
        total-rewards-distributed: (var-get total-rewards-distributed),
        protocol-fee: (var-get protocol-fee-percentage),
        treasury-balance: (var-get treasury-balance)
    })
)

;; Check if developer is authorized
(define-read-only (is-authorized-developer (developer principal))
    (default-to false (map-get? authorized-developers developer))
)

;; Calculate pending rewards
(define-read-only (get-pending-rewards (player principal) (game-id uint))
    (match (map-get? games game-id)
        game (match (map-get? player-game-stats {player: player, game-id: game-id})
            stats (let
                (
                    (unclaimed-points (- (get achievement-points stats)
                                        (get rewards-claimed stats)))
                    (reward-amount (* unclaimed-points (get reward-rate game)))
                    (fee-amount (/ (* reward-amount (var-get protocol-fee-percentage)) u10000))
                    (net-reward (- reward-amount fee-amount))
                )
                (ok net-reward)
            )
            (ok u0)
        )
        (ok u0)
    )
)

;; private functions
;; (none for this implementation)
