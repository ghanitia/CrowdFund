# CrowdFund - Quadratic Funding Platform

A decentralized crowdfunding platform built on Stacks blockchain that implements quadratic funding mechanisms to promote fair and democratic project funding.

## 🌟 Features

- **Quadratic Funding Model**: Contribution costs increase quadratically (amount²) to prevent whale dominance
- **Democratic Funding**: Small contributors have proportionally more influence than large ones
- **Project Management**: Easy project creation and management system
- **Transparent Operations**: All contributions and funding are publicly verifiable on-chain
- **Time-bounded Campaigns**: Projects have configurable funding deadlines
- **One Contribution Per User**: Ensures fair participation and prevents gaming

## 🔧 How Quadratic Funding Works

In traditional crowdfunding, a $1000 contribution has 1000x more influence than a $1 contribution. Quadratic funding changes this dynamic:

- **Contribution Fee**: `fee = contribution_amount²`
- **Impact**: Your actual influence on funding is proportional to your contribution amount (not fee)
- **Result**: Many small contributors can collectively outweigh single large contributors

### Example
- Alice contributes 10 STX → Pays 100 STX fee → Project gets 10 STX funding
- Bob contributes 100 STX → Pays 10,000 STX fee → Project gets 100 STX funding
- Ten people contributing 10 STX each = 100 STX total funding for 1,000 STX total fees
- One person contributing 100 STX = 100 STX funding for 10,000 STX fees

## 📋 Contract Overview

### Constants
- `platform-treasury`: The deployer's address that receives all contribution fees
- Error codes for various failure scenarios (200-206)

### Data Structures

#### Projects Map
```clarity
projects: {
  project-id: uint,
  name: string-ascii 128,
  details: string-ascii 512,
  founder: principal,
  deadline-block: uint,
  total-contributions: uint,
  is-live: bool
}
```

#### Contributions Map
```clarity
contributions: {
  project-id: uint,
  contributor: principal,
  contribution-amount: uint,
  fee-paid: uint
}
```

#### Project Funding Map
```clarity
project-funding: {
  project-id: uint,
  funding-total: uint
}
```

## 🚀 Getting Started

### Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer becomes the platform treasury (receives all fees)
3. Contract is ready for project creation

### Creating a Project

```clarity
(contract-call? .crowdfund launch-project 
  "My Amazing Project" 
  "This project will revolutionize crowdfunding by implementing quadratic funding mechanisms" 
  u1000) ;; Duration in blocks (~1 week)
```

**Parameters:**
- `name`: Project name (max 128 characters)
- `details`: Project description (max 512 characters)  
- `duration-blocks`: How long funding stays open

### Contributing to a Project

```clarity
(contract-call? .crowdfund contribute u1 u50) ;; Contribute 50 to project #1
```

**Parameters:**
- `project-id`: The project you want to support
- `amount`: Your contribution amount (fee will be amount²)

**Requirements:**
- Project must be live and within deadline
- You haven't contributed to this project before
- You have sufficient STX balance for the quadratic fee

### Ending a Project

```clarity
(contract-call? .crowdfund end-project u1) ;; End project #1
```

**Requirements:**
- Only the project founder can end their project
- Project must currently be live

## 📖 Read-Only Functions

### Get Project Information
```clarity
(contract-call? .crowdfund get-project u1)
```

### Check Contribution Details
```clarity
(contract-call? .crowdfund get-contribution u1 'SP1234...') ;; project-id, contributor
```

### View Project Funding Total
```clarity
(contract-call? .crowdfund get-project-funding u1)
```

### Calculate Contribution Fee
```clarity
(contract-call? .crowdfund get-contribution-fee u50) ;; Returns 2500
```

### Check if Project is Active
```clarity
(contract-call? .crowdfund is-project-funding-active u1)
```

### Get Current Project Count
```clarity
(contract-call? .crowdfund get-project-counter)
```

### Get Platform Treasury Address
```clarity
(contract-call? .crowdfund get-platform-treasury)
```

## ⚠️ Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 200 | `err-treasury-only` | Action restricted to treasury/founder |
| 201 | `err-project-not-found` | Project ID doesn't exist |
| 202 | `err-project-exists` | Project already exists (unused) |
| 203 | `err-insufficient-balance` | Not enough STX for contribution fee |
| 204 | `err-funding-ended` | Project deadline passed or inactive |
| 205 | `err-invalid-amount` | Amount must be greater than 0 |
| 206 | `err-already-contributed` | User already contributed to this project |

## 💡 Use Cases

### Democratic Open Source Funding
- Communities can fund open source projects
- Prevents single entities from controlling funding decisions
- Rewards projects with broad community support

### Public Goods Funding
- Infrastructure projects benefit from community-wide support
- Educational initiatives get funded based on community need
- Environmental projects receive proportional backing

### Fair Startup Funding
- Early-stage projects get evaluated by community participation
- Prevents venture capital dominance in project selection
- Encourages projects that serve many rather than few

## 🔒 Security Considerations

### Sybil Resistance
- One contribution per address per project
- Quadratic cost makes multiple accounts expensive
- Consider additional identity verification for higher stakes

### Economic Attack Vectors
- Large holders can still influence through multiple projects
- Fee model should be calibrated for your specific use case
- Monitor for coordinated funding attacks

### Smart Contract Risks
- Funds are held in contributor wallets until project completion
- No fund recovery mechanism for ended projects
- Ensure proper testing before mainnet deployment

## 🛠 Development

### Testing
1. Deploy to testnet environment
2. Create test projects with various parameters
3. Test contribution flows with different amounts
4. Verify quadratic fee calculations
5. Test edge cases (deadline expiry, duplicate contributions)

### Integration
```javascript
// Example JavaScript integration
const contractAddress = 'SP1234...crowdfund';
const projectId = 1;
const contributionAmount = 25;

const result = await callContract({
  contractAddress,
  contractName: 'crowdfund',
  functionName: 'contribute',
  functionArgs: [uintCV(projectId), uintCV(contributionAmount)]
});
```

## 📈 Future Enhancements

- **Matching Funds**: Implement external matching fund pools
- **Milestone-based Funding**: Release funds based on project milestones
- **Reputation System**: Track founder and contributor reputation
- **Multi-token Support**: Accept different token types
- **Governance Integration**: Community voting on platform parameters
- **Refund Mechanisms**: Allow refunds for failed projects