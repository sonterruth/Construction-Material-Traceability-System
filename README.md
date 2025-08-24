# Construction Material Traceability System

A comprehensive blockchain-based system for tracking construction materials from origin to installation, ensuring building safety and compliance through transparent supply chain management.

## System Overview

This system provides end-to-end traceability for construction materials using five interconnected Clarity smart contracts:

### Core Contracts

1. **Material Registry (`material-registry.clar`)** - Central registry for all construction materials
2. **Quality Certification (`quality-certification.clar`)** - Manages quality certifications and testing
3. **Installation Tracking (`installation-tracking.clar`)** - Tracks material installation and compliance
4. **Warranty Management (`warranty-management.clar`)** - Handles warranties and claims
5. **Recall Coordination (`recall-coordination.clar`)** - Manages product recalls and safety alerts

## Key Features

### Material Origin Verification
- Unique material identification and batch tracking
- Supplier verification and certification
- Manufacturing date and location recording
- Chain of custody documentation

### Quality Certification
- Third-party testing and certification records
- Compliance with building codes and standards
- Quality assurance documentation
- Certification expiry tracking

### Installation Tracking
- Real-time installation progress monitoring
- Building code compliance verification
- Inspector approval and sign-off
- Installation date and location recording

### Warranty Management
- Comprehensive warranty coverage tracking
- Automated warranty period calculations
- Claims processing and resolution
- Warranty transfer for property sales

### Recall Coordination
- Immediate recall notification system
- Affected material identification
- Remediation tracking and verification
- Safety compliance restoration

## Data Structures

### Material Record
```clarity
{
  material-id: uint,
  batch-number: (string-ascii 50),
  manufacturer: principal,
  material-type: (string-ascii 100),
  manufacturing-date: uint,
  origin-location: (string-ascii 200),
  specifications: (string-ascii 500),
  status: (string-ascii 20)
}
c
