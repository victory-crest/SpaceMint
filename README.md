# SpaceMint

Space economy protocol tokenizing asteroid mining potential, orbital resource extraction, and commercial space development through synthetic instruments.

## Overview

SpaceMint is a decentralized protocol built on the Stacks blockchain that enables the tokenization of space economy assets including asteroid mining rights, orbital resource extraction zones, and commercial space development sites. The protocol utilizes synthetic instruments to represent ownership and extraction rights, allowing participants to invest in and profit from the future space economy.

## Features

- **Space Asset Tokenization**: Create and manage digital representations of asteroids, orbital zones, and space development sites with 3D coordinate tracking
- **Synthetic Position Management**: Acquire fractional ownership through synthetic instruments representing mining and extraction rights
- **Resource Extraction System**: Extract resources from owned positions and receive protocol tokens as rewards
- **Multi-Resource Support**: Support for various resource types including Platinum, Water, Rare Earth elements, and Helium-3
- **Operator Authorization**: Delegate extraction rights to authorized operators for commercial operations
- **Reputation System**: Track user participation and value generation through an on-chain reputation scoring mechanism
- **Protocol Governance Token**: Native fungible token (space-token) for governance and yield rewards
- **Fee-Based Economics**: Sustainable protocol economics with configurable extraction fees (default 2.5%)

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: SIP-010 (Fungible Token)

### Asset Types
- `ASTEROID-MINING` (Type 1): Asteroid mining operations
- `ORBITAL-EXTRACTION` (Type 2): Orbital resource extraction zones
- `SPACE-DEVELOPMENT` (Type 3): Commercial space development sites

### Resource Types
- `RESOURCE-PLATINUM` (Type 1): Platinum group metals
- `RESOURCE-WATER` (Type 2): Water/ice deposits
- `RESOURCE-RARE-EARTH` (Type 3): Rare earth elements
- `RESOURCE-HELIUM3` (Type 4): Helium-3 isotope

### Error Codes
- `u100`: Owner-only operation
- `u101`: Asset or position not found
- `u102`: Asset already exists
- `u103`: Insufficient balance
- `u104`: Unauthorized access
- `u105`: Invalid amount
- `u106`: Resource depleted
- `u107`: Extraction locked
- `u108`: Invalid coordinates

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js and npm (for testing)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd SpaceMint
```

2. Navigate to the contract directory:
```bash
cd SpaceMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Space Asset

Create a new asteroid mining site with resource capacity:

```clarity
(contract-call? .SpaceMint create-space-asset
    u1              ;; asset-type: ASTEROID-MINING
    1000            ;; location-x coordinate
    2000            ;; location-y coordinate
    3000            ;; location-z coordinate
    u1              ;; resource-type: RESOURCE-PLATINUM
    u1000000        ;; total-capacity: 1,000,000 units
    u100            ;; value-per-unit: 100 tokens
)
```

### Acquiring Synthetic Position

Purchase shares in an existing space asset:

```clarity
(contract-call? .SpaceMint acquire-synthetic-position
    u1              ;; asset-id
    u10000          ;; shares to acquire
)
```

### Extracting Resources

Extract resources from your synthetic position:

```clarity
(contract-call? .SpaceMint extract-resources
    u1              ;; asset-id
    u1000           ;; amount to extract
)
```

### Transferring Synthetic Shares

Transfer your position shares to another address:

```clarity
(contract-call? .SpaceMint transfer-synthetic-shares
    u1                          ;; asset-id
    u5000                       ;; amount of shares
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
)
```

### Authorizing Operators

Authorize a commercial operator to extract resources:

```clarity
(contract-call? .SpaceMint authorize-operator
    u1                          ;; asset-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; operator principal
)
```

### Querying Asset Information

Get details about a space asset:

```clarity
(contract-call? .SpaceMint get-space-asset u1)
```

Get your synthetic position:

```clarity
(contract-call? .SpaceMint get-synthetic-position u1 tx-sender)
```

Get protocol statistics:

```clarity
(contract-call? .SpaceMint get-protocol-stats)
```

Calculate potential yield:

```clarity
(contract-call? .SpaceMint calculate-yield u1 u1000)
```

## Contract Functions Documentation

### Public Functions

#### create-space-asset
Creates a new space asset (asteroid, orbital zone, or development site).

**Parameters:**
- `asset-type` (uint): Type of asset (1=Asteroid, 2=Orbital, 3=Development)
- `location-x` (int): X coordinate in space
- `location-y` (int): Y coordinate in space
- `location-z` (int): Z coordinate in space
- `resource-type` (uint): Type of resource available
- `total-capacity` (uint): Total resource capacity
- `value-per-unit` (uint): Value per resource unit

**Returns:** Asset ID (uint)

#### acquire-synthetic-position
Acquire shares in a space asset through synthetic instruments.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `shares` (uint): Number of shares to acquire

**Returns:** Success boolean

#### extract-resources
Extract resources from owned synthetic positions and receive rewards.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `amount` (uint): Amount of resources to extract

**Returns:** Extraction details (id, value, fee)

#### transfer-synthetic-shares
Transfer synthetic position shares to another principal.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `amount` (uint): Amount of shares to transfer
- `recipient` (principal): Recipient address

**Returns:** Success boolean

#### authorize-operator
Grant extraction authorization to a commercial operator.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `operator` (principal): Operator to authorize

**Returns:** Success boolean

#### revoke-operator
Revoke operator authorization.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `operator` (principal): Operator to revoke

**Returns:** Success boolean

#### toggle-asset-status
Enable or disable extraction for an asset (emergency pause).

**Parameters:**
- `asset-id` (uint): ID of the space asset

**Returns:** Success boolean

#### set-protocol-fee
Update the protocol fee percentage (owner only, max 10%).

**Parameters:**
- `new-fee` (uint): New fee in basis points (250 = 2.5%)

**Returns:** Success boolean

### Read-Only Functions

#### get-space-asset
Retrieve complete details of a space asset.

**Parameters:**
- `asset-id` (uint): ID of the space asset

**Returns:** Asset data map or none

#### get-synthetic-position
Get synthetic position details for a holder.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `holder` (principal): Position holder address

**Returns:** Position data map or none

#### get-extraction-record
Retrieve extraction record by ID.

**Parameters:**
- `extraction-id` (uint): ID of the extraction

**Returns:** Extraction record or none

#### is-authorized-operator
Check if an operator is authorized for an asset.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `operator` (principal): Operator address

**Returns:** Boolean

#### get-user-stats
Get user statistics including assets owned and extractions.

**Parameters:**
- `user` (principal): User address

**Returns:** User statistics map or none

#### get-protocol-stats
Get global protocol statistics.

**Returns:** Protocol statistics (total assets, extractions, resources)

#### get-balance
Get space token balance for an account.

**Parameters:**
- `account` (principal): Account address

**Returns:** Token balance (uint)

#### get-total-supply
Get total supply of space tokens.

**Returns:** Total supply (uint)

#### calculate-yield
Calculate potential yield for extracting a given amount.

**Parameters:**
- `asset-id` (uint): ID of the space asset
- `shares` (uint): Number of shares to extract

**Returns:** Yield breakdown (gross, fee, net)

## Deployment Guide

### Local Development (Devnet)

1. Start the local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .SpaceMint create-space-asset u1 1000 2000 3000 u1 u1000000 u100)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Ensure thorough testing and audit completion

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract on Stacks Explorer

## Security Notes

### Key Security Considerations

1. **Access Control**:
   - Asset owners have exclusive rights to authorize operators and toggle asset status
   - Only the contract deployer can modify protocol fees
   - Operators must be explicitly authorized before performing extractions

2. **Resource Management**:
   - Assets cannot be over-extracted beyond their capacity
   - Remaining capacity is tracked and enforced on-chain
   - Synthetic positions are validated before extraction

3. **Fee Limitations**:
   - Protocol fees are capped at 10% (1000 basis points)
   - Fee changes can only be made by the contract owner
   - Fees are automatically calculated and deducted from extraction value

4. **Emergency Controls**:
   - Asset owners can pause/unpause extraction operations
   - Paused assets reject all extraction attempts
   - Transfer functionality remains available during pause

5. **Position Validation**:
   - All position transfers are validated for sufficient balance
   - Self-transfers are prohibited
   - Positions are tracked per asset and holder combination

### Best Practices

- **Asset Creation**: Validate coordinates and capacity values before creating assets
- **Position Management**: Monitor remaining capacity before acquiring large positions
- **Extraction Planning**: Use `calculate-yield` to preview extraction outcomes
- **Operator Authorization**: Only authorize trusted operators for commercial operations
- **Regular Monitoring**: Check asset status and position details regularly

### Known Limitations

- No built-in price oracle; value-per-unit is set at asset creation
- Resource depletion is permanent; assets cannot be replenished
- No slashing mechanism for malicious operators
- Coordinate validation is minimal; relies on honest input

### Audit Status

This contract has not been formally audited. Users should exercise caution and conduct their own security review before deploying to production or handling significant value.

## License

This project is provided as-is for educational and development purposes.

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

Built with Clarity on Stacks - Enabling the decentralized space economy
