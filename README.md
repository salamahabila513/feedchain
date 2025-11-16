
## Overview

FeedChain is a blockchain-based food supply chain tracking system designed to ensure the authenticity and transparency of aid food distribution. By leveraging the immutability and transparency of blockchain technology, FeedChain creates an unalterable record of food items as they move through the supply chain, from origin to final distribution.

## Problem Statement

In humanitarian aid scenarios, tracking food authenticity and preventing fraud is critical. Traditional supply chain systems lack transparency and are vulnerable to manipulation, leading to:

- Counterfeit or expired food entering the supply chain
- Lack of visibility into food origin and handling
- Difficulty verifying proper storage conditions
- Challenges in accountability across multiple stakeholders
- Inefficient recall processes when issues arise

## Solution

FeedChain provides a decentralized, transparent system where:

- **Suppliers** register and add food batches with detailed metadata
- **Handlers** update status as items move through checkpoints
- **Distributors** verify authenticity before final delivery
- **Administrators** oversee and manage the system
- **Anyone** can verify the complete history of any food item

## Core Features

### 1. Batch Registration
Suppliers can register new food batches with comprehensive details including origin, production date, expiry date, quantity, and product type.

### 2. Status Tracking
Track food batches through multiple stages:
- Registered
- In Transit
- Quality Checked
- Stored
- Distributed
- Expired
- Flagged

### 3. Checkpoint System
Record each checkpoint as batches move through the supply chain, maintaining a complete audit trail with timestamps and handler information.

### 4. Quality Verification
Designated quality inspectors can verify and certify batches, ensuring food safety standards are met at each stage.

### 5. Access Control
Role-based permissions ensure only authorized parties can perform specific actions:
- Admin: System oversight and management
- Supplier: Batch registration
- Handler: Status updates
- Quality Inspector: Verification and certification

### 6. Transparency
Complete batch history is publicly queryable, providing transparency while maintaining data integrity through blockchain immutability.

## Technical Implementation

Built with Clarity smart contracts on the Stacks blockchain, FeedChain uses:
- Maps for efficient data storage and retrieval
- Role-based authorization
- Event logging for off-chain monitoring
- Comprehensive error handling
- Atomic operations for data consistency

## Use Cases

### Humanitarian Aid Distribution
Track food aid from international suppliers through local warehouses to distribution centers, ensuring recipients receive genuine, safe food products.

### Emergency Response
During disasters, quickly verify food supplies and track distribution to affected areas, preventing fraud and ensuring efficient resource allocation.

### Government Food Programs
Monitor government-subsidized food programs, ensuring accountability and preventing diversion of resources.

### International Food Trade
Verify authenticity of imported food products, ensuring compliance with safety standards and origin claims.

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd feedchain

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Check contracts
clarinet check

# Launch console for interactive testing
clarinet console

# Deploy locally
clarinet integrate
```

## Contract Functions

### Administrative Functions
- `add-admin`: Grant administrative privileges
- `add-supplier`: Register new suppliers
- `add-handler`: Register supply chain handlers
- `add-quality-inspector`: Register quality inspectors

### Supplier Functions
- `register-batch`: Create new food batch records

### Handler Functions
- `update-batch-status`: Update batch status at checkpoints
- `add-checkpoint`: Record movement through supply chain

### Inspector Functions
- `quality-check`: Verify and certify batch quality

### Public Read-Only Functions
- `get-batch-info`: Retrieve complete batch information
- `get-checkpoint`: View specific checkpoint details
- `get-batch-status`: Check current batch status
- `is-admin`: Verify administrative status
- `is-supplier`: Verify supplier status
- `is-handler`: Verify handler status
- `is-quality-inspector`: Verify inspector status

## Data Structure

### Batch Information
- Batch ID (unique identifier)
- Supplier address
- Origin location
- Product type
- Quantity
- Production date
- Expiry date
- Current status
- Quality certified flag
- Registration timestamp

### Checkpoint Information
- Batch ID
- Checkpoint sequence number
- Handler address
- Location
- Timestamp
- Status at checkpoint
- Notes

## Security Considerations

- Only authorized roles can perform specific actions
- Batch data is immutable once created (status updates allowed)
- All operations are logged on-chain
- Role assignments require admin approval
- Quality certification requires designated inspector

## Future Enhancements

- Integration with IoT sensors for temperature monitoring
- Multi-signature approval for critical operations
- Batch splitting and merging capabilities
- Advanced analytics and reporting
- Mobile application for field workers
- Integration with existing ERP systems

## License

MIT License

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions or support, please open an issue in the repository.
