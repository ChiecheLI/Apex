# Apex - Stacks Community Governance & Participation Framework

Apex is a decentralized member participation framework built on Stacks that enables communities to initiate motions, engage in transparent voting, and execute collective decisions through immutable, Bitcoin-backed mechanisms.

## Overview

Apex leverages Stacks' Bitcoin-native architecture to create trustless participation infrastructure for community-driven organizations. Members stake STX tokens to gain voting influence, initiate motions for community deliberation, and collectively determine outcomes through transparent voting—all secured by Bitcoin finality.

## Features

**Stake-Based Voting Influence**: Members stake STX tokens to gain voting influence proportional to their stake. One token equals one vote on motions.

**Motion Initiation System**: Community members with sufficient stake (1M microSTX minimum) can initiate motions with comprehensive details and categorization for community engagement.

**Time-Bounded Voting Periods**: Each motion runs for approximately 7 days (~1008 blocks). Members vote "for" or "against" using their staked tokens. Results determined by majority consensus.

**Immutable Participation Records**: All motions, votes, and outcomes immutably recorded on the Stacks blockchain, ensuring transparency and preventing manipulation.

**Shared Resource Allocation**: Community resource pools distribute funds based on approved motions, with all transactions permanently recorded on-chain.

**Flexible Member Participation**: Members maintain full control over their stakes, able to increase and reduce amounts based on participation levels.

## Contract Functions

### Public Functions

`initiate-motion (headline details category)` - Initiate a new motion for community voting. Requires minimum stake threshold.

`record-member-stake (amount)` - Record STX tokens as stake to gain voting influence and participation rights.

`submit-member-vote (motion-id preference)` - Vote "for" or "against" on an active motion.

`conclude-motion-voting (motion-id)` - Tally votes and determine motion outcome after voting period expires.

`reduce-member-stake (amount)` - Reduce staked STX tokens and adjust participation level.

### Read-Only Functions

`get-motion-details (motion-id)` - Retrieve motion details and vote counts.

`get-member-vote-record (motion-id member)` - Check member's vote and stake used on a motion.

`get-member-stake-info (member)` - View member's staked tokens and participation history.

`get-total-member-stakes` - View total STX staked in community governance.

`get-motion-count` - View total number of motions initiated.

## Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/ChiecheLI/apex.git
cd apex
```

2. Install Stacks CLI:
```bash
brew install stacks-cli
```

3. Deploy the contract to Stacks testnet or mainnet.

### Basic Usage

**Step 1: Record Member Stake**
```
(contract-call? .apex record-member-stake u1000000)
```

**Step 2: Initiate a Motion**
```
(contract-call? .apex initiate-motion 
  "Community Fund Allocation" 
  "Allocate 500 STX to community development projects" 
  "budget-proposal")
```

**Step 3: Vote**
```
(contract-call? .apex submit-member-vote u0 "for")
```

**Step 4: Conclude**
```
(contract-call? .apex conclude-motion-voting u0)
```

## Architecture

**Smart Contract Foundation**: Participation logic implemented in Clarity, enabling trustless motion and voting mechanics.

**Bitcoin Settlement Layer**: All voting decisions finalized on Stacks with Bitcoin-backed cryptographic assurance.

**Transparent Ledger**: Motions, votes, and stakes permanently stored on-chain for complete auditability.

**Modular Components**: Clean separation of voting, resource allocation, and stake management.

## Security Considerations

**Economic Barriers to Frivolous Motions**: Minimum stake requirement prevents spam and frivolous motions.

**Immutable Voting Windows**: Fixed voting periods prevent manipulation or surprise voting attempts.

**Complete Audit Trail**: All decisions permanently recorded, enabling full transparency and accountability.

**Access Control**: Only staking members can vote or initiate motions.

**Duplicate Vote Prevention**: Vote tracking prevents members from voting multiple times on single motions.

## Motion Categories

**budget-proposal**: Community resource allocation and spending decisions

**governance-update**: Governance policy and rule modifications

**feature-addition**: New community features and capability enhancements

## Roadmap

- Vote delegation and community representative systems
- Multi-signature approval for high-value motions
- Automated budget management and resource scheduling
- Bitcoin DeFi ecosystem integrations
- Community governance dashboard and portal
- Advanced voting mechanisms (weighted voting, delegated voting)

## Contributing

Contributions welcome! Submit issues and pull requests to enhance Apex.
