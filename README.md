# PlayTrade

A comprehensive gaming economy protocol built on Stacks blockchain that tokenizes play-to-earn mechanics, metaverse adoption, and GameFi revenue generation through on-chain derivatives.

## Overview

PlayTrade is a decentralized gaming economy platform that bridges traditional gaming with blockchain technology. It provides infrastructure for game developers to implement play-to-earn mechanics, enables players to earn rewards for achievements, and creates a marketplace for GameFi derivatives and metaverse assets.

## Features

### Play-to-Earn Economics
- Native fungible token (PlayTrade Token) with 1 billion initial supply
- Achievement-based reward system with configurable rates per game
- Automated reward distribution with transparent protocol fees (2.5%)
- Player reputation system that tracks earnings and participation

### Game Developer Integration
- Simple game registration with customizable reward pools
- Developer authorization system for quality control
- Achievement recording API for seamless integration
- Reward pool management with transparent accounting

### GameFi Derivatives
- On-chain revenue prediction contracts
- Stake tokens on predicted game performance
- Automated settlement based on prediction accuracy
- Risk management for GameFi investments

### Metaverse Asset Management
- Mint in-game assets as blockchain-based tokens
- Configurable asset transferability
- Cross-game asset compatibility
- Verifiable asset ownership and provenance

### Protocol Governance
- Fee collection treasury for protocol sustainability
- Developer authorization controls
- Configurable protocol parameters
- Comprehensive statistics and analytics

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token
- **Token Decimals**: 6 (1 token = 1,000,000 base units)
- **Initial Supply**: 1,000,000,000 tokens
- **Default Protocol Fee**: 2.5% (250 basis points)
- **Maximum Protocol Fee**: 10% (1000 basis points)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PlayTrade
```

2. Navigate to the contract directory:
```bash
cd PlayTrade_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

5. Run tests (when available):
```bash
npm test
```

## Usage Examples

### For Players

#### 1. Register as a Player
```clarity
(contract-call? .PlayTrade register-player)
```

#### 2. Check Your Player Stats
```clarity
(contract-call? .PlayTrade get-player-info tx-sender)
```

#### 3. View Pending Rewards
```clarity
(contract-call? .PlayTrade get-pending-rewards tx-sender u1)
```

#### 4. Claim Rewards from a Game
```clarity
(contract-call? .PlayTrade claim-rewards u1)
```

### For Game Developers

#### 1. Get Developer Authorization
```clarity
;; Contract owner must authorize your principal
(contract-call? .PlayTrade authorize-developer 'ST1DEVELOPER...)
```

#### 2. Register a New Game
```clarity
(contract-call? .PlayTrade register-game
  "My Awesome Game"
  u1000000000 ;; 1000 tokens reward pool (with 6 decimals)
  u1000)      ;; 0.001 tokens per achievement point
```

#### 3. Record Player Achievement
```clarity
(contract-call? .PlayTrade record-achievement
  'ST1PLAYER...
  u1          ;; game-id
  u100)       ;; achievement points earned
```

#### 4. Mint Metaverse Asset
```clarity
(contract-call? .PlayTrade mint-metaverse-asset
  "legendary-sword"
  u5000000    ;; asset value (5 tokens)
  true        ;; transferable
  u1)         ;; game-id
```

### For Traders

#### 1. Create Revenue Derivative
```clarity
(contract-call? .PlayTrade create-revenue-derivative
  u1                ;; game-id
  u10000000000      ;; predicted revenue (10,000 tokens)
  u1000000          ;; stake amount (1 token)
  u1440)            ;; duration in blocks (~10 days)
```

#### 2. Check Derivative Status
```clarity
(contract-call? .PlayTrade get-derivative-info u1)
```

### For Protocol Administrators

#### 1. Initialize Contract
```clarity
(contract-call? .PlayTrade initialize)
```

#### 2. Update Protocol Fee
```clarity
(contract-call? .PlayTrade set-protocol-fee u300) ;; 3%
```

#### 3. View Protocol Statistics
```clarity
(contract-call? .PlayTrade get-protocol-stats)
```

## Contract Functions Documentation

### Public Functions

#### Player Management

**register-player()**
- Registers the caller as a new player in the protocol
- Sets initial reputation score to 100
- Returns: `(ok true)` on success
- Error: `err-already-registered` if player exists

**claim-rewards(game-id: uint)**
- Claims all pending rewards for a player in a specific game
- Deducts protocol fee and sends net rewards to player
- Updates player statistics and reputation
- Returns: `(ok net-reward)` with amount claimed
- Errors: `err-game-not-found`, `err-player-not-found`, `err-invalid-amount`, `err-insufficient-balance`

**transfer-metaverse-asset(asset-id: uint, recipient: principal)**
- Transfers a metaverse asset to another player
- Only works for transferable assets owned by caller
- Returns: `(ok true)` on success
- Error: `err-not-authorized` if not owner or non-transferable

#### Game Developer Functions

**register-game(name: string-ascii 50, reward-pool: uint, reward-rate: uint)**
- Registers a new game on the platform
- Transfers reward pool tokens from developer to contract
- Only authorized developers or contract owner can call
- Returns: `(ok game-id)` with new game identifier
- Errors: `err-not-authorized`, `err-invalid-reward-rate`, `err-invalid-amount`

**record-achievement(player: principal, game-id: uint, achievement-points: uint)**
- Records achievement points for a player in a game
- Only game developer or contract owner can call
- Updates player's cumulative achievement points
- Returns: `(ok true)` on success
- Errors: `err-not-authorized`, `err-game-not-found`, `err-player-not-found`

**mint-metaverse-asset(asset-type: string-ascii 30, value: uint, transferable: bool, game-id: uint)**
- Creates a new metaverse asset for the caller
- Only game developer or contract owner can call
- Returns: `(ok asset-id)` with new asset identifier
- Errors: `err-not-authorized`, `err-game-not-found`

**settle-derivative(derivative-id: uint, actual-revenue: uint)**
- Settles a revenue derivative contract after expiry
- Calculates payout based on prediction accuracy
- Only game developer or contract owner can call
- Returns: `(ok payout)` with settlement amount
- Errors: `err-not-authorized`, `err-game-not-found`, `err-derivative-expired`

#### Derivative Functions

**create-revenue-derivative(game-id: uint, predicted-revenue: uint, stake-amount: uint, duration-blocks: uint)**
- Creates a new revenue prediction contract
- Stakes tokens that can be recovered based on accuracy
- Returns: `(ok derivative-id)` with new derivative identifier
- Errors: `err-game-not-found`, `err-invalid-amount`

#### Administrative Functions

**initialize()**
- Initializes contract and mints initial token supply
- Only contract owner can call
- Should be called once after deployment
- Returns: `(ok true)` on success
- Error: `err-owner-only`

**authorize-developer(developer: principal)**
- Grants developer privileges to a principal
- Only contract owner can call
- Returns: `(ok true)` on success
- Error: `err-owner-only`

**revoke-developer(developer: principal)**
- Removes developer privileges from a principal
- Only contract owner can call
- Returns: `(ok true)` on success
- Error: `err-owner-only`

**set-protocol-fee(new-fee: uint)**
- Updates the protocol fee percentage (in basis points)
- Maximum allowed fee is 1000 (10%)
- Only contract owner can call
- Returns: `(ok true)` on success
- Errors: `err-owner-only`, `err-invalid-amount`

### Read-Only Functions

**get-player-info(player: principal)**
- Returns player statistics including registration time, earnings, games played, and reputation
- Returns: `(optional {registered-at: uint, total-earned: uint, games-played: uint, reputation-score: uint})`

**get-game-info(game-id: uint)**
- Returns game details including name, developer, reward pool, and status
- Returns: `(optional {name: string-ascii 50, developer: principal, reward-pool: uint, reward-rate: uint, total-players: uint, active: bool, created-at: uint})`

**get-player-game-stats(player: principal, game-id: uint)**
- Returns player's progress in a specific game
- Returns: `(optional {achievement-points: uint, rewards-claimed: uint, last-claim-height: uint})`

**get-derivative-info(derivative-id: uint)**
- Returns derivative contract details
- Returns: `(optional {game-id: uint, creator: principal, predicted-revenue: uint, stake-amount: uint, expiry-height: uint, settled: bool, payout: uint})`

**get-metaverse-asset(owner: principal, asset-id: uint)**
- Returns metaverse asset information
- Returns: `(optional {asset-type: string-ascii 30, value: uint, transferable: bool, game-id: uint})`

**get-balance(account: principal)**
- Returns token balance for an account
- Returns: `(ok uint)` with balance amount

**get-total-supply()**
- Returns total token supply in circulation
- Returns: `(ok uint)` with supply amount

**get-protocol-stats()**
- Returns overall protocol statistics
- Returns: `(ok {total-games: uint, total-players: uint, total-rewards-distributed: uint, protocol-fee: uint, treasury-balance: uint})`

**is-authorized-developer(developer: principal)**
- Checks if a principal has developer authorization
- Returns: `bool` (true if authorized)

**get-pending-rewards(player: principal, game-id: uint)**
- Calculates unclaimed rewards for a player in a game
- Returns net reward amount after protocol fees
- Returns: `(ok uint)` with pending reward amount

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Initialize the contract:
```clarity
(contract-call? .PlayTrade initialize)
```

3. Test basic functionality:
```clarity
(contract-call? .PlayTrade register-player)
(contract-call? .PlayTrade get-player-info tx-sender)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
node_rpc_address = "https://api.testnet.hiro.so"
```

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

4. Initialize the contract using Stacks Explorer or CLI:
```bash
stx call_contract_func <contract-address> PlayTrade initialize
```

### Mainnet Deployment

1. Audit the contract thoroughly before mainnet deployment
2. Configure mainnet settings in `settings/Mainnet.toml`
3. Deploy using:
```bash
clarinet deployments apply --mainnet
```

4. Initialize and configure:
```bash
# Initialize contract
stx call_contract_func <contract-address> PlayTrade initialize

# Authorize initial developers
stx call_contract_func <contract-address> PlayTrade authorize-developer <developer-address>
```

### Post-Deployment Checklist

- [ ] Verify contract is initialized
- [ ] Confirm initial token supply minted to owner
- [ ] Authorize trusted game developers
- [ ] Set appropriate protocol fee if different from default
- [ ] Document contract address and transaction IDs
- [ ] Update frontend/integration endpoints
- [ ] Monitor initial transactions for issues

## Security Notes

### Access Control
- **Contract Owner**: Has exclusive rights to initialize contract, authorize developers, and set protocol fees
- **Authorized Developers**: Can register games, record achievements, mint assets, and settle derivatives
- **Players**: Can register, claim rewards, and transfer owned assets
- **Anyone**: Can create revenue derivatives and view public data

### Key Security Features
- Principal-based authentication using `tx-sender`
- Separate authorization checks for developer functions
- Balance verification before token transfers
- Validation of amounts and parameters
- Protected admin functions
- Map-based ownership verification for assets

### Known Considerations

1. **Token Transfer Safety**: The contract uses `ft-transfer?` which will fail atomically if insufficient balance
2. **Reward Pool Management**: Game reward pools must be pre-funded; rewards will fail if pool is depleted
3. **Derivative Settlement**: Accuracy calculation requires honest reporting of actual revenue by game developers
4. **Asset Uniqueness**: Asset IDs are owner-scoped, meaning the same asset-id can exist for different owners
5. **No Emergency Stop**: Contract does not include pausability; ensure thorough testing before deployment
6. **Fee Limits**: Protocol fee is capped at 10% to prevent excessive fee setting

### Audit Recommendations

Before production deployment, consider:
- Third-party smart contract security audit
- Formal verification of critical functions
- Extensive integration testing with multiple games
- Stress testing of concurrent transactions
- Economic modeling of tokenomics and fee structure
- Governance mechanism for protocol upgrades

### Best Practices for Integration

1. **Game Developers**:
   - Maintain adequate reward pool balance
   - Validate achievement data before recording
   - Implement anti-cheat mechanisms in game layer
   - Monitor reward claim patterns for anomalies

2. **Players**:
   - Verify transaction details before signing
   - Regularly claim rewards to avoid pool depletion
   - Understand protocol fees before transactions
   - Keep private keys secure

3. **Derivative Traders**:
   - Research game performance before predictions
   - Understand settlement calculation mechanism
   - Start with small stakes to test system
   - Monitor expiry dates carefully

## Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-authorized | Caller not authorized for this action |
| u102 | err-invalid-amount | Invalid or zero amount provided |
| u103 | err-insufficient-balance | Insufficient token balance for operation |
| u104 | err-player-not-found | Player not registered in system |
| u105 | err-game-not-found | Game ID does not exist |
| u106 | err-already-registered | Player already registered |
| u107 | err-invalid-reward-rate | Reward rate must be greater than zero |
| u108 | err-derivative-expired | Operation on expired derivative (used in settlement check) |

## Testing

### Run Unit Tests
```bash
cd PlayTrade_contract
npm test
```

### Run Tests with Coverage
```bash
npm run test:report
```

### Watch Mode for Development
```bash
npm run test:watch
```

### Manual Testing Checklist

- [ ] Player registration and duplicate prevention
- [ ] Game registration with reward pool transfer
- [ ] Achievement recording and accumulation
- [ ] Reward claiming with fee calculation
- [ ] Developer authorization and revocation
- [ ] Derivative creation and settlement
- [ ] Metaverse asset minting and transfer
- [ ] Protocol fee updates within limits
- [ ] Balance queries and statistics
- [ ] Error handling for all failure cases

## Project Structure

```
PlayTrade/
├── PlayTrade_contract/
│   ├── contracts/
│   │   └── PlayTrade.clar         # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml            # Local development config
│   │   ├── Testnet.toml           # Testnet deployment config
│   │   └── Mainnet.toml           # Mainnet deployment config
│   ├── tests/                     # Unit tests (to be implemented)
│   ├── Clarinet.toml              # Clarinet project configuration
│   ├── CONTRACT_SUMMARY.md        # Contract documentation
│   ├── package.json               # Node.js dependencies
│   └── tsconfig.json              # TypeScript configuration
└── README.md                      # This file
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes with clear commit messages
4. Add or update tests as needed
5. Ensure all tests pass
6. Submit a pull request with detailed description

## License

This project's license should be specified by the project maintainers.

## Resources

### Stacks Blockchain
- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Stacks Explorer](https://explorer.stacks.co/)

### Development Tools
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Stacks.js Libraries](https://github.com/hirosystems/stacks.js)
- [Hiro Platform](https://www.hiro.so/)

### Community
- [Stacks Discord](https://discord.gg/stacks)
- [Stacks Forum](https://forum.stacks.org/)
- [Stacks GitHub](https://github.com/stacks-network)

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Join the community Discord
- Review existing documentation

---

Built with Clarity on Stacks blockchain
