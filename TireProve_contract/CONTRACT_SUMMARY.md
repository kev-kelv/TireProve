# TireProve Smart Contract

## Overview
TireProve is a Clarity smart contract that implements a supply chain protocol for tokenizing natural rubber batches with on-chain fair trade and ethical origin verification.

## Key Features

### 1. **NFT-Based Batch Tokenization**
- Each rubber batch is represented as a unique NFT (Non-Fungible Token)
- Batches contain detailed metadata including origin, harvest date, weight, and quality grade

### 2. **Certification System**
- Authorized certifiers can verify batches with multiple certification types:
  - Fair Trade (cert-fair-trade)
  - Organic (cert-organic)
  - Rainforest Alliance (cert-rainforest-alliance)
  - Ethical Origin (cert-ethical-origin)
- Certifications use bitmap encoding for efficient storage

### 3. **Supply Chain Tracking**
- Complete ownership history for each batch
- Status tracking: Harvested → Processed → In Transit → Delivered
- Transparent transfer records with timestamps

### 4. **Fair Trade Premium Payments**
- Buyers can pay fair trade premiums directly to producers
- Payments are recorded on-chain for transparency
- Only available for batches with fair trade certification

## Main Functions

### Public Functions

1. **initialize()** - Initialize contract (owner only)
2. **add-certifier(certifier)** - Add authorized certifier (owner only)
3. **remove-certifier(certifier)** - Remove certifier (owner only)
4. **register-batch(...)** - Register new rubber batch (producers)
5. **certify-batch(batch-id, certification-types)** - Certify a batch (certifiers)
6. **transfer-batch(batch-id, recipient)** - Transfer batch ownership
7. **update-status(batch-id, new-status)** - Update batch status
8. **pay-fair-trade-premium(batch-id, amount)** - Pay premium to producer

### Read-Only Functions

1. **get-batch(batch-id)** - Get batch information
2. **get-batch-owner(batch-id)** - Get batch owner
3. **get-batch-history(batch-id, sequence)** - Get specific history entry
4. **get-batch-history-count(batch-id)** - Get total history entries
5. **is-certifier(principal)** - Check if principal is authorized certifier
6. **has-certification(batch-id, cert-type)** - Check for specific certification
7. **get-fair-trade-premium(batch-id)** - Get premium payment info
8. **get-total-batches()** - Get total batches registered
9. **verify-supply-chain(batch-id)** - Verify complete supply chain

## Compilation Status
✅ Contract compiles successfully with Clarinet
- Clarity version: 3
- Network: Stacks blockchain

## Next Steps
1. Run `npm install` to install dependencies
2. Write unit tests in the ./tests folder
3. Run `npm test` to execute tests
4. Deploy to testnet for integration testing

## Security Features
- Owner-only administrative functions
- Authorization checks on transfers and certifications
- Prevents double certification
- Validates batch existence before operations
- Tracks complete audit trail
