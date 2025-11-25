;; StackSaver - Bitcoin Wealth Building Platform
;; A smart contract for systematic Bitcoin savings with stacking rewards integration

;; Constants
(define-constant contract-administrator tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-goal-not-found (err u101))
(define-constant err-goal-exists (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-goal-paused (err u105))
(define-constant err-not-authorized (err u106))

;; Data Variables
(define-data-var total-active-goals uint u0)
(define-data-var withdrawal-fee-basis-points uint u100) ;; 1% = 100 basis points

;; Data Maps
(define-map wealth-goals
  { account: principal }
  {
    goal-title: (string-ascii 50),
    goal-target: uint,
    accumulated-balance: uint,
    periodic-contribution: uint,
    contribution-interval: uint, ;; blocks between contributions
    last-contribution-height: uint,
    goal-initialized-at: uint,
    goal-active: bool,
    enable-auto-stacking: bool
  }
)

(define-map account-balances
  { account: principal }
  { 
    lifetime-deposits: uint,
    lifetime-withdrawals: uint,
    accumulated-rewards: uint
  }
)

(define-map contribution-ledger
  { account: principal, transaction-id: uint }
  {
    contribution-amount: uint,
    block-recorded: uint,
    transaction-category: (string-ascii 20) ;; "manual", "recurring", "reward"
  }
)

(define-map account-transaction-counter
  { account: principal }
  { transaction-count: uint }
)

;; Read-only functions
(define-read-only (get-wealth-goal (account principal))
  (map-get? wealth-goals { account: account })
)

(define-read-only (get-account-balance (account principal))
  (default-to 
    { lifetime-deposits: u0, lifetime-withdrawals: u0, accumulated-rewards: u0 }
    (map-get? account-balances { account: account })
  )
)

(define-read-only (get-contribution-record (account principal) (transaction-id uint))
  (map-get? contribution-ledger { account: account, transaction-id: transaction-id })
)

(define-read-only (get-withdrawal-fee)
  (var-get withdrawal-fee-basis-points)
)

(define-read-only (compute-goal-progress (account principal))
  (let (
    (wealth-goal (unwrap! (get-wealth-goal account) (err err-goal-not-found)))
  )
    (ok {
      completion-percentage: (/ (* (get accumulated-balance wealth-goal) u10000) (get goal-target wealth-goal)),
      amount-remaining: (- (get goal-target wealth-goal) (get accumulated-balance wealth-goal))
    })
  )
)

(define-read-only (get-account-transaction-count (account principal))
  (default-to 
    { transaction-count: u0 }
    (map-get? account-transaction-counter { account: account })
  )
)

(define-read-only (get-current-chain-height)
  stacks-block-height
)

;; Public functions
(define-public (initialize-wealth-goal 
  (goal-title (string-ascii 50))
  (goal-target uint)
  (periodic-contribution uint)
  (contribution-interval uint)
  (enable-auto-stacking bool)
)
  (let (
    (existing-wealth-goal (get-wealth-goal tx-sender))
    (current-height stacks-block-height)
  )
    (asserts! (is-none existing-wealth-goal) err-goal-exists)
    (asserts! (> goal-target u0) err-invalid-input)
    
    (map-set wealth-goals
      { account: tx-sender }
      {
        goal-title: goal-title,
        goal-target: goal-target,
        accumulated-balance: u0,
        periodic-contribution: periodic-contribution,
        contribution-interval: contribution-interval,
        last-contribution-height: current-height,
        goal-initialized-at: current-height,
        goal-active: true,
        enable-auto-stacking: enable-auto-stacking
      }
    )
    
    (var-set total-active-goals (+ (var-get total-active-goals) u1))
    (ok true)
  )
)

(define-public (make-contribution (contribution-amount uint))
  (let (
    (wealth-goal (unwrap! (get-wealth-goal tx-sender) err-goal-not-found))
    (account-bal (get-account-balance tx-sender))
    (transaction-num (get transaction-count (get-account-transaction-count tx-sender)))
    (current-height stacks-block-height)
  )
    (asserts! (> contribution-amount u0) err-invalid-input)
    (asserts! (get goal-active wealth-goal) err-goal-paused)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? contribution-amount tx-sender (as-contract tx-sender)))
    
    ;; Update wealth goal
    (map-set wealth-goals
      { account: tx-sender }
      (merge wealth-goal {
        accumulated-balance: (+ (get accumulated-balance wealth-goal) contribution-amount),
        last-contribution-height: current-height
      })
    )
    
    ;; Update account balance
    (map-set account-balances
      { account: tx-sender }
      (merge account-bal {
        lifetime-deposits: (+ (get lifetime-deposits account-bal) contribution-amount)
      })
    )
    
    ;; Record contribution in ledger
    (map-set contribution-ledger
      { account: tx-sender, transaction-id: transaction-num }
      {
        contribution-amount: contribution-amount,
        block-recorded: current-height,
        transaction-category: "manual"
      }
    )
    
    ;; Increment transaction counter
    (map-set account-transaction-counter
      { account: tx-sender }
      { transaction-count: (+ transaction-num u1) }
    )
    
    (ok true)
  )
)

(define-public (process-withdrawal (withdrawal-amount uint))
  (let (
    (wealth-goal (unwrap! (get-wealth-goal tx-sender) err-goal-not-found))
    (account-bal (get-account-balance tx-sender))
    (service-fee (/ (* withdrawal-amount (var-get withdrawal-fee-basis-points)) u10000))
    (net-withdrawal (- withdrawal-amount service-fee))
  )
    (asserts! (> withdrawal-amount u0) err-invalid-input)
    (asserts! (>= (get accumulated-balance wealth-goal) withdrawal-amount) err-insufficient-funds)
    
    ;; Transfer STX from contract to account (minus service fee)
    (try! (as-contract (stx-transfer? net-withdrawal tx-sender tx-sender)))
    
    ;; Update wealth goal
    (map-set wealth-goals
      { account: tx-sender }
      (merge wealth-goal {
        accumulated-balance: (- (get accumulated-balance wealth-goal) withdrawal-amount)
      })
    )
    
    ;; Update account balance
    (map-set account-balances
      { account: tx-sender }
      (merge account-bal {
        lifetime-withdrawals: (+ (get lifetime-withdrawals account-bal) withdrawal-amount)
      })
    )
    
    (ok net-withdrawal)
  )
)

(define-public (modify-goal-target (new-goal-target uint))
  (let (
    (wealth-goal (unwrap! (get-wealth-goal tx-sender) err-goal-not-found))
  )
    (asserts! (> new-goal-target u0) err-invalid-input)
    
    (map-set wealth-goals
      { account: tx-sender }
      (merge wealth-goal { goal-target: new-goal-target })
    )
    (ok true)
  )
)

(define-public (toggle-goal-active-status)
  (let (
    (wealth-goal (unwrap! (get-wealth-goal tx-sender) err-goal-not-found))
  )
    (map-set wealth-goals
      { account: tx-sender }
      (merge wealth-goal { goal-active: (not (get goal-active wealth-goal)) })
    )
    (ok (not (get goal-active wealth-goal)))
  )
)

(define-public (credit-stacking-reward (beneficiary principal) (reward-value uint))
  (let (
    (wealth-goal (unwrap! (get-wealth-goal beneficiary) err-goal-not-found))
    (account-bal (get-account-balance beneficiary))
    (transaction-num (get transaction-count (get-account-transaction-count beneficiary)))
    (current-height stacks-block-height)
  )
    (asserts! (is-eq tx-sender contract-administrator) err-admin-only)
    (asserts! (> reward-value u0) err-invalid-input)
    
    ;; Update wealth goal
    (map-set wealth-goals
      { account: beneficiary }
      (merge wealth-goal {
        accumulated-balance: (+ (get accumulated-balance wealth-goal) reward-value)
      })
    )
    
    ;; Update account balance with rewards
    (map-set account-balances
      { account: beneficiary }
      (merge account-bal {
        accumulated-rewards: (+ (get accumulated-rewards account-bal) reward-value)
      })
    )
    
    ;; Record as reward contribution
    (map-set contribution-ledger
      { account: beneficiary, transaction-id: transaction-num }
      {
        contribution-amount: reward-value,
        block-recorded: current-height,
        transaction-category: "reward"
      }
    )
    
    (map-set account-transaction-counter
      { account: beneficiary }
      { transaction-count: (+ transaction-num u1) }
    )
    
    (ok true)
  )
)

;; Admin functions
(define-public (adjust-withdrawal-fee (updated-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) err-admin-only)
    (asserts! (<= updated-fee u1000) err-invalid-input) ;; Max 10%
    (var-set withdrawal-fee-basis-points updated-fee)
    (ok true)
  )
)