# Fleet Management Smart Contract

A comprehensive Clarity smart contract for managing vehicle fleets, drivers, maintenance records, and trip tracking on the Stacks blockchain.

## Overview

This smart contract provides a complete fleet management system with vehicle registration, driver management, maintenance tracking, and real-time trip monitoring. It's designed for logistics companies, delivery services, or any organization managing multiple vehicles.

## Features

### 🚗 Vehicle Management
- Register vehicles with detailed specifications (make, model, year, license plate)
- Track vehicle status (available, assigned, in-trip, maintenance)
- Monitor real-time mileage and fuel levels
- Update vehicle information and status

### 👨‍💼 Driver Management
- Register drivers with personal and license information
- Track driver status and vehicle assignments
- Monitor driver performance (total trips completed)
- Assign/unassign vehicles to drivers

### 🔧 Maintenance Tracking
- Record maintenance activities with costs and descriptions
- Schedule future maintenance with due dates
- Track maintenance history per vehicle
- Associate maintenance with specific mechanics

### 🛣️ Trip Management
- Start trips with location tracking
- Real-time trip status monitoring
- Automatic mileage and fuel consumption updates
- Complete trip logging with distance and fuel data

## Contract Architecture

### Data Structures
- **Vehicles Map**: Stores vehicle information and status
- **Drivers Map**: Manages driver profiles and assignments
- **Maintenance Records**: Tracks all maintenance activities
- **Trips Map**: Records trip details and history

### Security Features
- Owner-only administrative controls
- Driver self-service for trip operations
- Comprehensive input validation
- Protected against invalid data injection

## Function Reference

### Administrative Functions (Owner Only)
```clarity
(register-vehicle make model year license-plate)
(register-driver driver-id name license-number phone)
(assign-vehicle-to-driver vehicle-id driver-id)
(update-vehicle-status vehicle-id new-status)
(update-vehicle-mileage vehicle-id new-mileage)
(add-maintenance-record vehicle-id type description cost next-due mechanic)
```

### Driver Functions
```clarity
(start-trip vehicle-id driver-id start-location end-location)
(end-trip trip-id distance fuel-consumed)
```

### Read-Only Functions
```clarity
(get-vehicle-info vehicle-id)
(get-driver-info driver-id)
(get-maintenance-record record-id)
(get-trip-info trip-id)
(get-fleet-stats)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Unauthorized access attempt |
| u101 | ERR-VEHICLE-NOT-FOUND | Vehicle ID doesn't exist |
| u102 | ERR-DRIVER-NOT-FOUND | Driver ID doesn't exist |
| u103 | ERR-VEHICLE-ALREADY-EXISTS | Vehicle already registered |
| u104 | ERR-DRIVER-ALREADY-EXISTS | Driver already registered |
| u105 | ERR-VEHICLE-IN-USE | Vehicle currently in use |
| u106 | ERR-INVALID-STATUS | Invalid status transition |
| u107 | ERR-MAINTENANCE-NOT-FOUND | Maintenance record not found |
| u108 | ERR-INVALID-INPUT | Invalid input parameters |

## Usage Examples

### 1. Register a New Vehicle
```clarity
(contract-call? .fleet-management register-vehicle 
  "Toyota" "Camry" u2023 "ABC-123")
```

### 2. Register a Driver
```clarity
(contract-call? .fleet-management register-driver 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "John Doe" "DL123456789" "555-0123")
```

### 3. Start a Trip
```clarity
(contract-call? .fleet-management start-trip 
  u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  "123 Main St" "456 Oak Ave")
```

### 4. End a Trip
```clarity
(contract-call? .fleet-management end-trip u1 u50 u10)
```

## Deployment

1. Deploy the contract to Stacks blockchain
2. The deployer automatically becomes the contract owner
3. Register vehicles and drivers using administrative functions
4. Assign vehicles to drivers before trip operations

## Input Validation

The contract includes comprehensive validation:
- **Years**: Must be between 1900-2100
- **Strings**: Cannot be empty
- **Vehicle IDs**: Must be greater than 0
- **Fuel Consumption**: Cannot exceed 100%
- **Maintenance Dates**: Must be in the future

## Security Considerations

- Only contract owner can perform administrative operations
- Drivers can only operate assigned vehicles
- All inputs are validated before processing
- State consistency maintained across all operations
- Protected against common smart contract vulnerabilities

