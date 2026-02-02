A blockchain-based system for tracking and documenting art conservation processes on the Stacks blockchain using Clarity smart contracts.

## Overview

ArtFix provides a transparent, immutable ledger for recording every step of digital and physical artwork restoration. Conservation professionals can document their work, track materials used, record environmental conditions, and maintain a complete provenance chain for restored artworks.

## Features

- **Artwork Registration**: Register artworks with detailed metadata including artist, medium, dimensions, and condition
- **Restoration Process Tracking**: Document each restoration phase with timestamps, conservator details, and techniques used
- **Material Documentation**: Record all conservation materials and chemicals used in the restoration process
- **Condition Reports**: Create before/after condition assessments with detailed observations
- **Conservator Management**: Register and verify conservation professionals
- **Authorization Control**: Secure permissions ensuring only authorized conservators can update records
- **Complete Audit Trail**: Immutable history of all restoration activities

## Smart Contract Architecture

The project consists of a single comprehensive contract:

- `art-restoration-ledger.clar` - Main contract handling artwork registration, restoration tracking, and conservator management

## Data Structures

### Artwork Records
- Unique artwork identifier
- Artist information
- Creation date and medium
- Physical dimensions
- Current condition status
- Restoration history

### Restoration Entries
- Restoration session details
- Conservator credentials
- Techniques and procedures applied
- Materials and tools used
- Environmental conditions
- Duration and completion status

### Conservator Profiles
- Professional credentials
- Specialization areas
- Certification status
- Active restoration projects

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment

### Installation

```bash
clarinet check
clarinet test
```

### Deployment

Deploy to devnet for testing:
```bash
clarinet integrate
```

## Usage Examples

### Register an Artwork
```clarity
(contract-call? .art-restoration-ledger register-artwork 
  u1 
  "Starry Night" 
  "Vincent van Gogh" 
  "Oil on Canvas" 
  u1889
  u73
  u92
  "moderate-damage")
```

### Document a Restoration
```clarity
(contract-call? .art-restoration-ledger create-restoration-entry
  u1
  "cleaning"
  "Surface cleaning with pH-neutral solution"
  "Conservation-grade solvent"
  u45
  u20)
```

### Register a Conservator
```clarity
(contract-call? .art-restoration-ledger register-conservator
  "paintings"
  "Art Conservation Certified Professional")
```

## Contract Functions

### Public Functions
- `register-artwork` - Add new artwork to the ledger
- `register-conservator` - Register conservation professional
- `create-restoration-entry` - Document restoration work
- `update-artwork-condition` - Update condition status
- `complete-restoration` - Mark restoration as finished
- `add-condition-report` - Add detailed condition assessment

### Read-Only Functions
- `get-artwork` - Retrieve artwork details
- `get-conservator` - Get conservator information
- `get-restoration-entry` - View restoration record
- `get-artwork-restoration-count` - Count restoration sessions
- `is-authorized-conservator` - Check authorization status

## Security

- Only registered conservators can create restoration entries
- Artwork ownership verification for sensitive operations
- Immutable restoration records once created
- Role-based access control

## Testing

Run the test suite:
```bash
clarinet test
```

## License

MIT License

## Contributing

Contributions welcome. Please ensure all tests pass and follow Clarity best practices.

## Support

For issues and questions, please open a GitHub issue.

---

Built with Clarinet and Clarity for the Stacks blockchain.
