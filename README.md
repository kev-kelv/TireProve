# TireProve

A blockchain-based supply chain protocol for tokenizing natural rubber batches with on-chain fair trade and ethical origin verification. TireProve ensures transparency and traceability throughout the entire rubber supply chain, from harvest to delivery.

## Overview

TireProve leverages the Stacks blockchain to create a transparent, immutable record of natural rubber batches as they move through the supply chain. Each batch is represented as a unique non-fungible token (NFT) that carries comprehensive metadata including origin, certifications, and complete ownership history.

## Features

- **Batch Tokenization**: Each natural rubber batch is minted as a unique NFT with comprehensive metadata
- **Multi-Certification Support**: Support for Fair Trade, Organic, Rainforest Alliance, and Ethical Origin certifications
- **Supply Chain Tracking**: Complete ownership history and status tracking from harvest to delivery
- **Authorized Certifiers**: Role-based access control for trusted certification authorities
- **Fair Trade Premium Payments**: On-chain payment mechanism for fair trade premiums directly to producers
- **Status Management**: Track batch status through harvested, processed, in-transit, and delivered stages
- **Immutable Audit Trail**: Full transparency with blockchain-recorded history of all transfers and status changes

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v3
- **Contract Type**: Non-fungible token (NFT) with extended metadata
- **Token Standard**: Custom NFT implementation for rubber batches
- **Version**: 1.0.0

### Certification Types

The contract supports four certification types using bitmap flags:

- `cert-fair-trade` (u1): Fair Trade certification
- `cert-organic` (u2): Organic certification
- `cert-rainforest-alliance` (u3): Rainforest Alliance certification
- `cert-ethical-origin` (u4): Ethical origin verification

### Batch Status Codes

- `status-harvested` (u1): Batch has been harvested
- `status-processed` (u2): Batch has been processed
- `status-in-transit` (u3): Batch is in transit
- `status-delivered` (u4): Batch has been delivered

### Error Codes

- `u100`: Owner-only operation
- `u101`: Not authorized
- `u102`: Batch not found
- `u103`: Batch already exists
- `u104`: Invalid certifier
- `u105`: Already certified
- `u106`: Invalid transfer
- `u107`: Batch not certified
- `u108`: Invalid status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface) - For deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TireProve
```

2. Install dependencies:
```bash
cd TireProve_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

## Usage Examples

### Registering a New Rubber Batch

Producers can register new rubber batches with detailed metadata:

```clarity
(contract-call? .TireProve register-batch
    "Sumatra, Indonesia"  ;; origin-location
    u1700000000           ;; harvest-date (block height or timestamp)
    u1000                 ;; weight-kg
    "Grade A"             ;; quality-grade
    (some "ipfs://Qm...") ;; metadata-uri (optional)
)
```

### Adding an Authorized Certifier

Contract owner can authorize certification bodies:

```clarity
(contract-call? .TireProve add-certifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Certifying a Batch

Authorized certifiers can add certifications to batches:

```clarity
;; Add Fair Trade and Ethical Origin certifications
(contract-call? .TireProve certify-batch
    u1    ;; batch-id
    u5    ;; certification-types (u1 + u4 = u5 for fair-trade + ethical-origin)
)
```

### Transferring a Batch

Current holders can transfer batches to the next party in the supply chain:

```clarity
(contract-call? .TireProve transfer-batch
    u1                                        ;; batch-id
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG ;; recipient
)
```

### Updating Batch Status

Current holders can update the status of their batches:

```clarity
(contract-call? .TireProve update-status
    u1  ;; batch-id
    u2  ;; new-status (status-processed)
)
```

### Paying Fair Trade Premium

Buyers can pay fair trade premiums directly to producers:

```clarity
(contract-call? .TireProve pay-fair-trade-premium
    u1        ;; batch-id
    u1000000  ;; amount in micro-STX
)
```

### Querying Batch Information

Read-only functions for retrieving batch data:

```clarity
;; Get complete batch information
(contract-call? .TireProve get-batch u1)

;; Get batch owner
(contract-call? .TireProve get-batch-owner u1)

;; Get batch history entry
(contract-call? .TireProve get-batch-history u1 u0)

;; Verify supply chain completeness
(contract-call? .TireProve verify-supply-chain u1)

;; Check if batch has specific certification
(contract-call? .TireProve has-certification u1 u1)

;; Check if address is authorized certifier
(contract-call? .TireProve is-certifier 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get total number of registered batches
(contract-call? .TireProve get-total-batches)
```

## Contract Functions Documentation

### Public Functions

#### initialize
Initializes the contract and adds the contract owner as the first authorized certifier.

**Access**: Contract owner only
**Returns**: `(response bool uint)`

#### add-certifier
Adds a new authorized certifier who can verify batches.

**Parameters**:
- `certifier` (principal): The principal address to authorize

**Access**: Contract owner only
**Returns**: `(response bool uint)`

#### remove-certifier
Removes an authorized certifier.

**Parameters**:
- `certifier` (principal): The principal address to deauthorize

**Access**: Contract owner only
**Returns**: `(response bool uint)`

#### register-batch
Registers a new rubber batch and mints an NFT for it.

**Parameters**:
- `origin-location` (string-ascii 100): Geographic origin of the batch
- `harvest-date` (uint): Harvest date/timestamp
- `weight-kg` (uint): Weight of the batch in kilograms
- `quality-grade` (string-ascii 20): Quality grade (e.g., "Grade A")
- `metadata-uri` (optional string-ascii 256): URI to additional metadata (e.g., IPFS)

**Access**: Any principal (becomes the producer)
**Returns**: `(response uint uint)` - Returns the new batch ID

#### certify-batch
Adds certifications to a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch to certify
- `certification-types` (uint): Bitmap of certification types

**Access**: Authorized certifiers only
**Returns**: `(response bool uint)`

#### transfer-batch
Transfers batch ownership to another party in the supply chain.

**Parameters**:
- `batch-id` (uint): The ID of the batch to transfer
- `recipient` (principal): The recipient's principal address

**Access**: Current batch holder only
**Returns**: `(response bool uint)`

#### update-status
Updates the status of a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch
- `new-status` (uint): The new status code (1-4)

**Access**: Current batch holder only
**Returns**: `(response bool uint)`

#### pay-fair-trade-premium
Pays a fair trade premium to the batch producer.

**Parameters**:
- `batch-id` (uint): The ID of the batch
- `amount` (uint): The amount to pay in micro-STX

**Access**: Any principal (typically buyer)
**Returns**: `(response bool uint)`

### Read-Only Functions

#### get-batch
Retrieves complete information about a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch

**Returns**: `(response (optional batch-data) uint)`

#### get-batch-owner
Gets the current owner of a batch NFT.

**Parameters**:
- `batch-id` (uint): The ID of the batch

**Returns**: `(response (optional principal) uint)`

#### get-batch-history
Retrieves a specific history entry for a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch
- `sequence` (uint): The sequence number of the history entry

**Returns**: `(response (optional history-data) uint)`

#### get-batch-history-count
Gets the total number of history entries for a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch

**Returns**: `(response uint uint)`

#### is-certifier
Checks if a principal is an authorized certifier.

**Parameters**:
- `principal-address` (principal): The address to check

**Returns**: `(response bool uint)`

#### has-certification
Checks if a batch has a specific certification.

**Parameters**:
- `batch-id` (uint): The ID of the batch
- `cert-type` (uint): The certification type to check

**Returns**: `(response bool uint)`

#### get-fair-trade-premium
Retrieves fair trade premium payment information for a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch

**Returns**: `(response (optional premium-data) uint)`

#### get-total-batches
Gets the total number of batches registered.

**Returns**: `(response uint uint)`

#### verify-supply-chain
Verifies the complete supply chain status of a batch.

**Parameters**:
- `batch-id` (uint): The ID of the batch

**Returns**: `(response verification-data uint)` - Returns certification status, delivery status, and key principals

## Development

### Running Tests

```bash
cd TireProve_contract
npm test
```

### Running Tests with Coverage

```bash
npm run test:report
```

### Watch Mode for Development

```bash
npm run test:watch
```

### Clarinet Console

For interactive testing:

```bash
cd TireProve_contract
clarinet console
```

### Contract Analysis

Check contract for potential issues:

```bash
clarinet check
```

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `TireProve_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Initialize the contract:
```bash
stacks contract-call <contract-address> TireProve initialize
```

### Mainnet Deployment

1. Review and configure mainnet settings in `TireProve_contract/settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Initialize the contract:
```bash
stacks contract-call <contract-address> TireProve initialize
```

5. Add authorized certifiers:
```bash
stacks contract-call <contract-address> TireProve add-certifier <certifier-address>
```

### Post-Deployment Checklist

- [ ] Verify contract is properly initialized
- [ ] Add all authorized certifiers
- [ ] Test batch registration with a sample batch
- [ ] Verify certification workflow
- [ ] Test transfer functionality
- [ ] Document contract address for frontend integration
- [ ] Set up event monitoring for supply chain tracking

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove certifiers and initialize the contract
- **Authorized Certifiers**: Can certify batches but cannot modify other batch data
- **Batch Holders**: Can only transfer batches they currently hold and update their status
- **Producers**: Permanently recorded and cannot be changed after batch registration

### Best Practices

1. **Certifier Management**: Only authorize trusted, verified certification organizations
2. **Batch Registration**: Ensure accurate data entry as most batch data is immutable
3. **Metadata Storage**: Use decentralized storage (IPFS) for detailed batch documentation
4. **Status Updates**: Update batch status at each supply chain milestone for complete traceability
5. **Fair Trade Premiums**: Verify batch has fair trade certification before attempting payment

### Known Limitations

- Batches can only be certified once to prevent certification conflicts
- Producer address is permanent and cannot be changed
- Certification bitmap allows up to 128 unique certification types
- Status must progress logically through the supply chain

### Audit Status

This contract has not been formally audited. Users should conduct their own security review before deploying to mainnet with real value.

### Recommended Security Practices

- Conduct thorough testing on testnet with realistic scenarios
- Implement monitoring for all contract events and state changes
- Maintain off-chain backup records of critical batch data
- Establish governance processes for certifier authorization
- Regular review of authorized certifiers list
- Consider implementing time-locks for critical operations

## Contributing

Contributions are welcome! Please ensure:

- All tests pass before submitting pull requests
- New features include appropriate test coverage
- Code follows Clarity best practices
- Documentation is updated to reflect changes

## License

ISC

## Support

For questions, issues, or contributions, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain to bring transparency and fairness to the natural rubber supply chain.
