# StackPulse 

**Real-time dApp Analytics Platform for Stacks Ecosystem**

StackPulse is a comprehensive analytics solution that enables decentralized applications on Stacks to track user behavior, transactions, and key metrics in real-time. Built entirely on-chain, StackPulse provides trustless, transparent analytics without compromising user privacy or data sovereignty.

##  Features

- **On-chain Analytics**: All analytics data stored directly on the Stacks blockchain
- **dApp Registration**: Simple registration process for tracking your application
- **Event Tracking**: Flexible event system to track any user interaction
- **Aggregated Metrics**: Track total users, transactions, and volume
- **Owner Controls**: dApp owners maintain full control over their analytics
- **Transparent & Trustless**: No centralized servers, all data verifiable on-chain

##  Architecture

StackPulse consists of a Clarity smart contract that manages:

1. **dApp Registry**: Register and manage applications
2. **Event Tracking**: Log user interactions and events
3. **Metrics Aggregation**: Store and update key performance indicators
4. **Access Control**: Owner-based permissions for data management

##  Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing and deployment scripts)
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/chukwuebuka106/StackPulse.git
cd stackpulse

# Install dependencies
npm install

# Check Clarinet installation
clarinet --version
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

##  Usage

### Registering Your dApp

```clarity
;; Register your dApp with StackPulse
(contract-call? .stackpulse register-dapp 
    "My Awesome dApp" 
    "A revolutionary DeFi application on Stacks")
```

### Tracking Events

```clarity
;; Track a user interaction event
(contract-call? .stackpulse track-event
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; your dApp address
    "button_click"
    "{\"button\":\"swap\",\"amount\":\"100\"}")
```

### Updating Metrics

```clarity
;; Update aggregated metrics (owner only)
(contract-call? .stackpulse update-metrics
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; your dApp address
    u10   ;; new users
    u50   ;; new transactions
    u1000 ;; volume in microSTX
)
```

### Reading Analytics Data

```clarity
;; Get dApp information
(contract-call? .stackpulse get-dapp 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get dApp metrics
(contract-call? .stackpulse get-dapp-metrics 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get specific event
(contract-call? .stackpulse get-analytics-event 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1)
```

##  Contract Functions

### Public Functions

- `register-dapp`: Register a new dApp for analytics tracking
- `track-event`: Record an analytics event
- `update-metrics`: Update aggregated metrics (owner only)
- `toggle-dapp-status`: Enable/disable analytics tracking
- `set-platform-fee`: Admin function to adjust platform fees

### Read-Only Functions

- `get-dapp`: Retrieve dApp registration information
- `get-dapp-metrics`: Get aggregated metrics for a dApp
- `get-analytics-event`: Fetch a specific event by ID
- `get-event-count`: Get total number of events tracked
- `get-platform-fee`: Check current platform fee


##  Example Dashboard Integration

```javascript
// Example: Fetch analytics data for your dApp
const dappAddress = 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7';

// Get metrics
const metrics = await stacksClient.callReadOnly(
    'stackpulse',
    'get-dapp-metrics',
    [principalCV(dappAddress)]
);

console.log(`Total Users: ${metrics.total_users}`);
console.log(`Total Transactions: ${metrics.total_transactions}`);
console.log(`Total Volume: ${metrics.total_volume}`);
```

##  Roadmap

- [ ] Advanced querying and filtering capabilities
- [ ] Time-series data support
- [ ] Cross-dApp analytics comparisons
- [ ] Automated reporting and alerts
- [ ] Integration with popular Stacks dApp frameworks
- [ ] Privacy-preserving analytics features
- [ ] GraphQL API for easier data access