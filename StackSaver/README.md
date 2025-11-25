# StackSaver 💎

> Systematic Bitcoin Wealth Building on Stacks

StackSaver is a decentralized savings platform built on the Stacks blockchain that empowers users to build Bitcoin wealth through disciplined saving habits, automated contributions, and integrated stacking rewards.

## Features

- **🎯 Goal-Oriented Savings**: Create personalized wealth-building targets with custom parameters
- **⚡ Flexible Contributions**: Manual deposits or configurable recurring contribution schedules
- **📊 Real-Time Progress Tracking**: Monitor your wealth accumulation journey with precision
- **💰 Stacking Rewards Integration**: Automatically earn Bitcoin yields on your saved STX
- **🔐 Self-Custodial**: Non-custodial design with full control over your funds
- **📈 Complete Transparency**: On-chain verification of all contributions and withdrawals
- **🏦 Intelligent Fee Structure**: Minimal withdrawal fees to sustain platform development

## Why StackSaver?

Building wealth requires discipline, consistency, and the right tools. StackSaver removes the friction from systematic Bitcoin accumulation by providing:

- **Automated Discipline**: Set it and forget it - let the protocol handle your savings routine
- **Bitcoin-Native Rewards**: Leverage Stacks' unique stacking mechanism to earn BTC
- **Full Transparency**: Every transaction recorded immutably on the blockchain
- **Financial Sovereignty**: Your keys, your Bitcoin, your financial future

## How It Works

1. **Initialize Your Goal**: Define your wealth target, contribution schedule, and stacking preferences
2. **Start Contributing**: Make manual contributions or let the protocol track your recurring deposits
3. **Earn While You Save**: Opt into auto-stacking to generate passive Bitcoin income
4. **Track Your Progress**: Watch your wealth grow with detailed analytics and milestone tracking
5. **Withdraw Anytime**: Access your funds whenever needed with a transparent fee structure

## Smart Contract Architecture

### Core Functions

#### `initialize-wealth-goal`
Bootstrap your wealth-building journey with a customized savings goal.

```clarity
(initialize-wealth-goal 
  "Retirement Fund"     ;; goal-title
  u10000000000          ;; goal-target (microSTX)
  u100000000            ;; periodic-contribution
  u1008                 ;; contribution-interval (blocks)
  true                  ;; enable-auto-stacking
)
```

**Parameters:**
- `goal-title`: Descriptive name for your savings objective (max 50 characters)
- `goal-target`: Target amount in microSTX (1 STX = 1,000,000 microSTX)
- `periodic-contribution`: Planned contribution amount per interval
- `contribution-interval`: Blocks between recurring contributions
- `enable-auto-stacking`: Boolean flag for automatic stacking participation

**Returns:** `(ok true)` on success

#### `make-contribution`
Deposit STX into your wealth-building account.

```clarity
(make-contribution u500000000) ;; 500 STX
```

**Parameters:**
- `contribution-amount`: Amount to deposit in microSTX

**Returns:** `(ok true)` on successful contribution

#### `process-withdrawal`
Withdraw accumulated funds from your savings goal.

```clarity
(process-withdrawal u250000000) ;; 250 STX
```

**Parameters:**
- `withdrawal-amount`: Amount to withdraw in microSTX (before fees)

**Returns:** `(ok net-withdrawal)` - actual amount received after fees

#### `modify-goal-target`
Update your savings target as your financial situation evolves.

```clarity
(modify-goal-target u15000000000) ;; new target: 15,000 STX
```

#### `toggle-goal-active-status`
Pause or resume contributions to your wealth goal.

```clarity
(toggle-goal-active-status)
```

**Returns:** `(ok bool)` - new active status

### Read-Only Functions

#### `get-wealth-goal`
Retrieve comprehensive details about a user's savings goal.

```clarity
(get-wealth-goal 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:**
```clarity
{
  goal-title: "Retirement Fund",
  goal-target: u10000000000,
  accumulated-balance: u3500000000,
  periodic-contribution: u100000000,
  contribution-interval: u1008,
  last-contribution-height: u45123,
  goal-initialized-at: u40000,
  goal-active: true,
  enable-auto-stacking: true
}
```

#### `get-account-balance`
View lifetime statistics for an account.

```clarity
(get-account-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:**
```clarity
{
  lifetime-deposits: u5000000000,
  lifetime-withdrawals: u1500000000,
  accumulated-rewards: u250000000
}
```

#### `compute-goal-progress`
Calculate savings progress metrics.

```clarity
(compute-goal-progress 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Returns:**
```clarity
{
  completion-percentage: u3500,  ;; 35.00%
  amount-remaining: u6500000000
}
```

#### `get-contribution-record`
Access historical contribution data.

```clarity
(get-contribution-record 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u5)
```

### Administrative Functions

#### `credit-stacking-reward`
(Admin only) Distribute stacking rewards to user accounts.

```clarity
(credit-stacking-reward 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  u50000000  ;; 50 STX reward
)
```

#### `adjust-withdrawal-fee`
(Admin only) Modify the platform withdrawal fee (capped at 10%).

```clarity
(adjust-withdrawal-fee u150) ;; Set to 1.5%
```

## Data Structures

### wealth-goals
Stores individual user savings goal configurations and current state.

### account-balances
Tracks lifetime deposits, withdrawals, and stacking rewards per account.

### contribution-ledger
Maintains detailed history of all contributions with timestamps and categorization.

### account-transaction-counter
Indexes contribution records for efficient historical queries.

## Fee Structure

- **Withdrawal Fee**: 1% (100 basis points) by default
- **Maximum Fee**: Capped at 10% (1000 basis points)
- **Contribution Fee**: None
- **Stacking Reward Fee**: None

All fees are transparently calculated on-chain and go toward protocol sustainability.

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0+
- Basic understanding of Clarity and Stacks blockchain
- Stacks wallet (Hiro Wallet, Xverse, etc.)

### Installation

```bash
# Clone the repository
git clone https://github.com/LinusCHYI/stacksaver.git

# Navigate to project directory
cd stacksaver

# Verify contract integrity
clarinet check

# Run test suite
clarinet test
```

### Local Development

```bash
# Start Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate

# Test contract functions
clarinet run
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet (after audit)
clarinet deploy --mainnet
```

## Usage Example

```clarity
;; Step 1: Initialize your wealth goal
(contract-call? .stacksaver initialize-wealth-goal 
  "Bitcoin Freedom Fund"
  u20000000000      ;; Target: 20,000 STX
  u200000000        ;; Contribute 200 STX
  u1008             ;; Every ~1 week
  true              ;; Enable stacking
)

;; Step 2: Make your first contribution
(contract-call? .stacksaver make-contribution u1000000000) ;; 1000 STX

;; Step 3: Check your progress
(contract-call? .stacksaver compute-goal-progress tx-sender)
;; Returns: { completion-percentage: u500, amount-remaining: u19000000000 }

;; Step 4: View your account summary
(contract-call? .stacksaver get-account-balance tx-sender)
;; Returns: { lifetime-deposits: u1000000000, lifetime-withdrawals: u0, accumulated-rewards: u0 }

;; Step 5: Withdraw funds when needed
(contract-call? .stacksaver process-withdrawal u500000000) ;; Withdraw 500 STX
```

## Security Considerations

- ✅ Non-custodial architecture - users maintain full control
- ✅ Follows Clarity best practices and coding standards
- ✅ Immutable core logic with upgradeable parameters
- ✅ Rate-limited administrative functions