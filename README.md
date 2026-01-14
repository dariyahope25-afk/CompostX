## Overview

CompostX is a blockchain-based incentive system that encourages community members to participate in waste composting activities. The platform rewards users with CompostX tokens (CMPX) for their composting contributions, creating a sustainable and gamified approach to waste management and environmental responsibility.

## Features

### Token System
- **Compost Token (CMPX)**: ERC-20-like token rewarded for composting activities
- **Flexible Reward Structure**: Different rewards based on compost type and quantity
- **Community-Driven**: Validators can verify composting activities

### Core Functionality
- **Compost Registration**: Users can register their composting activities
- **Reward Distribution**: Automatic token rewards based on verified composting
- **Activity Tracking**: Complete history of user composting contributions
- **Validator System**: Community members can validate composting claims
- **Leaderboard**: Track top composters in the community

### Compost Types Supported
- Organic Food Waste
- Yard Trimmings
- Paper Products
- Other Biodegradable Materials

## Smart Contract Architecture

The CompostX system consists of a single comprehensive smart contract that handles:

1. **Token Management**: Minting, transferring, and tracking CMPX tokens
2. **Compost Activity Registration**: Recording user composting activities
3. **Validation System**: Community-driven verification of compost claims
4. **Reward Calculation**: Automated reward distribution based on activity type
5. **Statistics Tracking**: User and global composting statistics

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd CompostX
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Check contract syntax:
   ```bash
   clarinet check
   ```

4. Run tests:
   ```bash
   clarinet test
   ```

## Usage

### For Composters
1. Register your composting activity with weight and type
2. Wait for community validation
3. Receive CMPX tokens as rewards
4. Track your progress and compete on the leaderboard

### For Validators
1. Review pending compost claims
2. Validate legitimate composting activities
3. Earn validation rewards for participation
4. Help maintain system integrity

## Token Economics

- **Base Reward**: 100 CMPX per kg of verified organic waste
- **Bonus Multipliers**: Based on compost type and consistency
- **Validation Rewards**: Validators earn 5% of distributed rewards
- **Maximum Supply**: 1,000,000,000 CMPX tokens

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Token Standard**: SIP-010 compatible
- **Contract Size**: 200+ lines of optimized Clarity code

## Contributing

We welcome contributions from the community! Please read our contribution guidelines and submit pull requests for improvements.

## Environmental Impact

CompostX aims to:
- Reduce landfill waste through increased composting
- Create economic incentives for sustainable practices
- Build stronger community connections around environmental stewardship
- Track and measure collective environmental impact

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or suggestions, please create an issue in our GitHub repository or contact our community support team.

---

**Together, we can build a more sustainable future through blockchain-incentivized composting! 🌱**