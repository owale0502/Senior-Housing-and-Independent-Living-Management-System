# Senior Housing and Independent Living Management System

A comprehensive Clarity smart contract system for managing senior housing facilities, including waitlist coordination, apartment allocation, service level agreements, and community management.

## System Overview

This system consists of five interconnected smart contracts that handle different aspects of senior housing management:

1. **Waitlist Management** (`waitlist-management.clar`) - Handles resident applications and waitlist coordination
2. **Apartment Allocation** (`apartment-allocation.clar`) - Manages apartment assignments and availability
3. **Service Agreements** (`service-agreements.clar`) - Tracks care coordination and service level agreements
4. **Pricing Structure** (`pricing-structure.clar`) - Manages transparent pricing and fee documentation
5. **Community Activities** (`community-activities.clar`) - Coordinates wellness programs and family involvement

## Key Features

### Waitlist Coordination
- Resident application submission and tracking
- Priority-based waitlist management
- Application status updates and notifications
- Waitlist position tracking

### Apartment Allocation
- Real-time apartment availability tracking
- Automated assignment based on preferences and availability
- Move-in/move-out coordination
- Apartment maintenance status tracking

### Service Level Agreements
- Care plan documentation and tracking
- Service provider coordination
- Emergency contact management
- Health and wellness monitoring

### Transparent Pricing
- Fee structure documentation
- Monthly billing coordination
- Payment tracking and history
- Financial transparency for families

### Community Management
- Activity scheduling and coordination
- Family involvement tracking
- Emergency contact systems
- Wellness program management

## Contract Architecture

Each contract is designed to be independent with no cross-contract calls, ensuring modularity and security. The contracts use native Clarity data types and functions throughout.

## Getting Started

1. Install dependencies: `npm install`
2. Run tests: `npm test`
3. Deploy contracts using Clarinet: `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest to ensure all functionality works correctly across different scenarios.
