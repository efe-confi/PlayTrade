# PlayTrade Smart Contract

## Overview
PlayTrade is a comprehensive gaming economy protocol built on the Stacks blockchain using Clarity. It tokenizes play-to-earn mechanics, metaverse adoption, and GameFi revenue generation through on-chain derivatives.

## Contract Details
- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract File**: `contracts/PlayTrade.clar`

## Key Features

### 1. Fungible Token (PlayTrade Token)
- Native token for the gaming economy
- 1 billion initial supply
- 6 decimal places (1,000,000 base units)

### 2. Player Management
- Player registration system
- Track player stats: earnings, games played, reputation score
- Achievement points system
- Reward claiming mechanism

### 3. Game Registration
- Developers can register games on the platform
- Each game has a reward pool funded by the developer
- Configurable reward rates per achievement point
- Authorization system for developers

### 4. Play-to-Earn Mechanics
- Record player achievements in games
- Calculate rewards based on achievement points
- Automated reward distribution with protocol fees (2.5%)
- Treasury management for collected fees

### 5. GameFi Derivatives
- Revenue prediction contracts
- Stake tokens on predicted game revenues
- Automated settlement based on actual vs predicted revenue
- Payout calculated by prediction accuracy

### 6. Metaverse Asset Management
- Mint in-game assets as NFTs
- Transfer assets between players
- Configurable transferability
- Link assets to specific games

## Public Functions

### Player Functions
- `register-player()` - Register as a new player
- `claim-rewards(game-id)` - Claim earned rewards from a game
- `transfer-metaverse-asset(asset-id, recipient)` - Transfer owned assets

### Developer Functions
- `register-game(name, reward-pool, reward-rate)` - Register a new game
- `record-achievement(player, game-id, achievement-points)` - Record player achievements
- `mint-metaverse-asset(asset-type, value, transferable, game-id)` - Create new assets
- `settle-derivative(derivative-id, actual-revenue)` - Settle revenue predictions

### Derivative Functions
- `create-revenue-derivative(game-id, predicted-revenue, stake-amount, duration-blocks)` - Create prediction contract

### Admin Functions
- `initialize()` - Initialize contract and mint initial supply
- `authorize-developer(developer)` - Authorize a game developer
- `revoke-developer(developer)` - Remove developer authorization
- `set-protocol-fee(new-fee)` - Update protocol fee (max 10%)

## Read-Only Functions
- `get-player-info(player)` - Retrieve player statistics
- `get-game-info(game-id)` - Get game details
- `get-player-game-stats(player, game-id)` - Get player progress in a game
- `get-derivative-info(derivative-id)` - Get derivative contract details
- `get-metaverse-asset(owner, asset-id)` - Get asset information
- `get-balance(account)` - Check token balance
- `get-total-supply()` - Get total token supply
- `get-protocol-stats()` - Get overall protocol statistics
- `is-authorized-developer(developer)` - Check developer authorization
- `get-pending-rewards(player, game-id)` - Calculate unclaimed rewards

## Error Codes
- `u100` - Owner only operation
- `u101` - Not authorized
- `u102` - Invalid amount
- `u103` - Insufficient balance
- `u104` - Player not found
- `u105` - Game not found
- `u106` - Already registered
- `u107` - Invalid reward rate
- `u108` - Derivative expired

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ 10 informational warnings (standard Clarity static analysis - non-blocking)

## Next Steps
1. Write comprehensive unit tests using Clarinet JS SDK
2. Deploy to testnet for integration testing
3. Conduct security audit
4. Deploy to mainnet

## Usage Example

### For Players:
1. Call `register-player()` to join the platform
2. Play games and earn achievement points
3. Call `claim-rewards(game-id)` to claim earnings

### For Developers:
1. Get authorized via `authorize-developer()` by contract owner
2. Call `register-game()` with name, reward pool, and reward rate
3. Call `record-achievement()` when players complete achievements
4. Create and manage in-game assets with `mint-metaverse-asset()`

### For Traders:
1. Call `create-revenue-derivative()` to bet on game revenues
2. Wait for derivative expiry
3. Developer settles with `settle-derivative()` to calculate payouts
