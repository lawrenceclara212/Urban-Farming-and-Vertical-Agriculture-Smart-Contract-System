# Urban Farming and Vertical Agriculture Smart Contract System

A comprehensive blockchain-based system for managing urban farming operations, vertical agriculture, and community-supported agriculture initiatives.

## Overview

This system provides transparent tracking and management of:
- Growing system monitoring and resource optimization
- Crop yield and quality control in controlled environments
- Energy usage and sustainability metrics
- Technology sharing and best practice documentation
- Local food distribution and community supported agriculture

## Smart Contracts

### 1. Farm Registry (`farm-registry.clar`)
- Register and manage urban farms
- Track farm locations, types, and operators
- Maintain farm certification status

### 2. Growing Systems (`growing-systems.clar`)
- Monitor environmental conditions (temperature, humidity, pH, nutrients)
- Track resource consumption (water, electricity, nutrients)
- Optimize growing parameters based on crop requirements

### 3. Crop Management (`crop-management.clar`)
- Record crop planting, growth stages, and harvest data
- Track yield quantities and quality metrics
- Maintain seed/variety information and performance data

### 4. Energy Tracking (`energy-tracking.clar`)
- Monitor energy consumption across all farm systems
- Track renewable energy usage and carbon footprint
- Calculate sustainability scores and efficiency metrics

### 5. Distribution Network (`distribution-network.clar`)
- Manage local food distribution channels
- Track produce from farm to consumer
- Support community-supported agriculture (CSA) programs

## Key Features

- **Transparency**: All farming data recorded on blockchain
- **Traceability**: Complete supply chain tracking from seed to consumer
- **Optimization**: Data-driven insights for resource efficiency
- **Community**: Support for local food networks and CSA programs
- **Sustainability**: Comprehensive environmental impact tracking

## Getting Started

1. Deploy contracts to Stacks blockchain
2. Register your urban farm using the farm registry
3. Set up growing systems and begin monitoring
4. Record crop data and track yields
5. Monitor energy usage and sustainability metrics
6. Connect to local distribution networks

## Testing

Run the test suite with:
\`\`\`bash
npm test
\`\`\`

## Configuration

- `Clarinet.toml`: Clarinet configuration for local development
- `package.json`: Node.js dependencies and scripts
