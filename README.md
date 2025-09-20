# EventChoice

EventChoice is a decentralized system for group activity planning and entertainment decisions built on the Stacks blockchain. This smart contract enables communities and groups to democratically decide on activities through a transparent voting mechanism.

## Features

- **Event Creation**: Create events with customizable voting durations
- **Choice Management**: Add multiple activity options to any event
- **Democratic Voting**: One vote per user per event with transparent results
- **Automatic Finalization**: Determine winners based on vote counts after voting periods end
- **Vote Tracking**: Track individual user votes and prevent double voting
- **Real-time Status**: Check voting status and results at any time

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Architecture

The EventChoice contract consists of several key data structures:

- **Events**: Store event metadata, voting periods, and results
- **Choices**: Individual activity options linked to events
- **User Votes**: Track voting history to prevent duplicate votes
- **Choice Lists**: Maintain ordered lists of choices per event

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development toolkit
- [Node.js](https://nodejs.org/) (version 16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd EventChoice
```

2. Navigate to the contract directory:
```bash
cd EventChoice_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Creating an Event

```clarity
;; Create a new event with a 1000 block voting duration
(contract-call? .EventChoice create-event
    "Weekend Activity Planning"
    "Let's decide what to do this weekend!"
    u1000)
;; Returns: (ok u1) - event ID
```

### Adding Choices to an Event

```clarity
;; Add activity choices to event ID 1
(contract-call? .EventChoice add-choice
    u1
    "Movie Night"
    "Watch the latest blockbuster at the cinema")

(contract-call? .EventChoice add-choice
    u1
    "Hiking Adventure"
    "Explore the nearby mountain trails")

(contract-call? .EventChoice add-choice
    u1
    "Gaming Tournament"
    "Compete in our favorite video games")
```

### Voting for a Choice

```clarity
;; Vote for choice ID 2 (Hiking Adventure) in event ID 1
(contract-call? .EventChoice vote u1 u2)
;; Returns: (ok true)
```

### Finalizing an Event

```clarity
;; Finalize event after voting period ends
(contract-call? .EventChoice finalize-event u1)
;; Returns: (ok (some u2)) - winning choice ID
```

### Reading Event Information

```clarity
;; Get event details
(contract-call? .EventChoice get-event u1)

;; Get all choices for an event
(contract-call? .EventChoice get-event-choices u1)

;; Check if user has voted
(contract-call? .EventChoice has-user-voted u1 'SP1ABC...)

;; Get user's vote
(contract-call? .EventChoice get-user-vote u1 'SP1ABC...)
```

## Contract Functions

### Public Functions

#### `create-event`
Creates a new event for group decision making.

**Parameters:**
- `title` (string-ascii 100): Event title
- `description` (string-ascii 500): Event description
- `voting-duration` (uint): Number of blocks for voting period

**Returns:** `(ok uint)` - Event ID

#### `add-choice`
Adds an activity choice to an existing event.

**Parameters:**
- `event-id` (uint): Target event ID
- `title` (string-ascii 100): Choice title
- `description` (string-ascii 300): Choice description

**Returns:** `(ok uint)` - Choice ID

#### `vote`
Vote for a specific choice in an event.

**Parameters:**
- `event-id` (uint): Target event ID
- `choice-id` (uint): Target choice ID

**Returns:** `(ok true)` on success

#### `finalize-event`
Finalizes an event and determines the winning choice.

**Parameters:**
- `event-id` (uint): Target event ID

**Returns:** `(ok (optional uint))` - Winning choice ID or none

### Read-Only Functions

#### `get-event`
Retrieves event details.

#### `get-choice`
Retrieves choice details.

#### `get-event-choices`
Gets all choice IDs for an event.

#### `get-user-vote`
Gets user's vote for a specific event.

#### `has-user-voted`
Checks if user has voted in an event.

#### `is-voting-active`
Checks if voting is currently active for an event.

### Error Codes

- `u100`: Not authorized
- `u101`: Event not found
- `u102`: Choice not found
- `u103`: Voting period has ended
- `u104`: Voting period has not ended
- `u105`: User has already voted
- `u106`: Invalid choice
- `u107`: Event has already ended

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy_contracts
```

3. Test contract functions in the REPL

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Controls
- Events can only be finalized after the voting period ends
- Users can only vote once per event
- Choices can only be added before voting ends
- Events cannot be modified after finalization

### Validation Checks
- All inputs are validated for proper types and lengths
- Event and choice existence is verified before operations
- Voting period boundaries are strictly enforced
- Choice-to-event relationships are validated

### Best Practices
- Set appropriate voting durations based on expected participation
- Clearly describe events and choices for better user understanding
- Monitor events and finalize them promptly after voting ends
- Consider gas costs when adding many choices to an event

## Development

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

### Project Structure

```
EventChoice/
├── EventChoice_contract/
│   ├── contracts/
│   │   └── EventChoice.clar      # Main contract
│   ├── tests/
│   │   └── EventChoice.test.ts   # Test suite
│   ├── settings/                 # Network configurations
│   ├── Clarinet.toml            # Project configuration
│   └── package.json             # Dependencies
└── README.md                    # This file
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.