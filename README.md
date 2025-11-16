
## Overview

ReelVault is a blockchain-based digital preservation system for classic cinema ownership. This smart contract enables filmmakers, distributors, and collectors to mint, trade, and preserve film metadata as non-fungible tokens on the Stacks blockchain.

## Core Features

- **Film NFT Minting**: Register classic films with comprehensive metadata including title, director, release year, genre, and runtime
- **Ownership Management**: Track and transfer ownership of digital film rights
- **Collection Building**: Users can build curated film collections through purchasing and trading
- **Pricing & Sales**: List films for sale with customizable pricing
- **Royalty System**: Built-in royalty mechanism for original minters on secondary sales
- **Rarity Tiers**: Categorize films by rarity (Common, Rare, Epic, Legendary)
- **Edition Tracking**: Support for limited edition releases with edition numbering
- **Film Cataloging**: Comprehensive on-chain film database with search capabilities
- **Verification System**: Ensure authenticity of film entries with curator verification

## Smart Contract Features

- Non-fungible token implementation for unique film ownership
- Metadata storage for film information
- Secondary market with automatic royalty distribution
- Transfer and sale mechanisms
- Owner privileges and administrative functions
- Film collection statistics and analytics

## Use Cases

- **Film Preservationists**: Archive and protect classic cinema heritage
- **Collectors**: Build valuable collections of rare and classic films
- **Distributors**: Tokenize film rights for digital distribution
- **Film Historians**: Create verified databases of cinematic works
- **Investors**: Trade valuable film NFTs in a transparent marketplace

## Technical Specifications

- Built with Clarity smart contract language
- Deployed on Stacks blockchain
- Standards-compliant NFT implementation
- Gas-optimized operations
- Secure ownership transfers

## Getting Started

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

## Contract Architecture

The ReelVault contract manages:
- Film token minting and burning
- Metadata storage and retrieval
- Ownership tracking and transfers
- Marketplace listings and sales
- Royalty calculations and distributions
- Administrative controls

## Security

- Ownership verification on all sensitive operations
- Protection against unauthorized transfers
- Secure payment handling
- Input validation for all public functions

## License

MIT License - See LICENSE file for details
