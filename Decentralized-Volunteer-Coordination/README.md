# Decentralized Volunteer Coordination Smart Contract

A comprehensive smart contract built on the Stacks blockchain using Clarity language for coordinating volunteer activities in a decentralized manner.

## Overview

This smart contract enables organizations and individuals to create volunteer events, manage sign-ups, and track volunteer contributions through a reputation-based system. It provides a trustless way to coordinate volunteer work without relying on centralized platforms.

## Features

### Core Functionality
- **Volunteer Registration**: Users can register as volunteers with their skills and information
- **Event Creation**: Organizers can create volunteer events with specific requirements
- **Event Sign-ups**: Volunteers can sign up for events they're interested in
- **Completion Confirmation**: Organizers can confirm volunteer participation
- **Reputation System**: Volunteers earn reputation points for completed work
- **Profile Management**: Volunteers can update their profiles and skills

### Key Benefits
- **Decentralized**: No central authority controls the platform
- **Transparent**: All volunteer activities are recorded on-chain
- **Reputation-based**: Merit system rewards consistent volunteers
- **Flexible**: Supports various types of volunteer activities
- **Secure**: Built-in authorization and validation checks

## Contract Structure

### Data Maps
- `volunteers`: Stores volunteer profiles and reputation data
- `events`: Contains event details and requirements
- `event-signups`: Tracks volunteer sign-ups for events
- `volunteer-by-address`: Maps addresses to volunteer IDs

### Key Functions

#### Public Functions
- `register-volunteer(name, skills)`: Register as a new volunteer
- `update-volunteer-profile(name, skills)`: Update volunteer information
- `create-event(...)`: Create a new volunteer event
- `sign-up-for-event(event-id)`: Sign up for an event
- `confirm-volunteer-completion(event-id, volunteer-id)`: Confirm volunteer work

#### Read-only Functions
- `get-volunteer(volunteer-id)`: Get volunteer details
- `get-event(event-id)`: Get event information
- `get-signup(event-id, volunteer-id)`: Get sign-up status
- `get-volunteer-reputation(volunteer-id)`: Get volunteer reputation score

## Usage Example

### 1. Register as a Volunteer
```clarity
(contract-call? .volunteer-coordination register-volunteer 
  "John Doe" 
  "Environmental cleanup, Community outreach, Event planning")
```

### 2. Create an Event
```clarity
(contract-call? .volunteer-coordination create-event
  "Beach Cleanup Event"
  "Join us for a community beach cleanup to protect marine life"
  "Environmental cleanup, Physical work"
  u20  ;; max 20 volunteers
  u1000  ;; event duration in blocks
  u10)   ;; reputation reward
```

### 3. Sign Up for an Event
```clarity
(contract-call? .volunteer-coordination sign-up-for-event u1)
```

### 4. Confirm Volunteer Completion
```clarity
(contract-call? .volunteer-coordination confirm-volunteer-completion u1 u1)
```

## Error Codes

- `ERR-NOT-AUTHORIZED` (u100): User not authorized for this action
- `ERR-VOLUNTEER-NOT-FOUND` (u101): Volunteer doesn't exist
- `ERR-EVENT-NOT-FOUND` (u102): Event doesn't exist
- `ERR-ALREADY-REGISTERED` (u103): Already registered/signed up
- `ERR-EVENT-FULL` (u104): Event has reached maximum volunteers
- `ERR-INVALID-PARAMETERS` (u105): Invalid input parameters
- `ERR-EVENT-ENDED` (u106): Event has ended or is inactive
- `ERR-NOT-SIGNED-UP` (u107): Volunteer not signed up for event
- `ERR-ALREADY-COMPLETED` (u108): Action already completed

## Development

### Prerequisites
- Clarinet CLI for testing and deployment
- Stacks blockchain testnet/mainnet access

### Testing
Run the test suite using Clarinet:
```bash
clarinet test
```

### Deployment
Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Considerations

- All functions include proper authorization checks
- Input validation prevents invalid data entry
- State consistency is maintained across all operations
- Reputation system prevents gaming through multiple confirmations
- Event capacity limits prevent overflow issues

## Future Enhancements

- **Multi-signature Event Confirmation**: Require multiple organizers to confirm completion
- **Token Rewards**: Integrate with fungible tokens for volunteer incentives
- **Skill Verification**: Community-based skill verification system
- **Event Categories**: Categorization system for different types of volunteer work
- **Geographic Filtering**: Location-based event filtering
- **Review System**: Peer review system for volunteers and organizers

## License

This project is open source and available under the MIT License.

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## Contact

For questions or support, please open an issue on the project repository.