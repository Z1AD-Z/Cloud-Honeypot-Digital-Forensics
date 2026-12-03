
# System Architecture

## 1. Introduction

This document describes the proposed architecture of the Cloud-Integrated Honeypot and Digital Forensics System.

The architecture defines the main system components, their responsibilities, and the interactions between them.

The platform combines cloud infrastructure, Honeypot technology, automated forensic processing, database management, and cloud evidence storage.

## 2. Architecture Overview

The proposed system follows a modular architecture composed of five main layers:

1. Cloud Infrastructure Layer
2. Honeypot Layer
3. Digital Evidence Processing Layer
4. Data Storage Layer
5. Application and Presentation Layer

Each layer has a specific responsibility and communicates with other components to support the complete forensic investigation workflow.

## 3. System Components

### 3.1 Cloud Infrastructure Layer

**Technology:** Amazon Web Services (AWS)

This layer provides the cloud environment in which the Honeypot operates.

Main component:

- **Amazon EC2:** Hosts the Ubuntu Server instance running Cowrie and the required collection services.

Responsibilities:

- Provide the computing environment.
- Maintain network connectivity.
- Apply security restrictions.
- Support remote administration.

### 3.2 Honeypot Layer

**Technology:** Cowrie

Cowrie is a medium-interaction SSH and Telnet Honeypot designed to record suspicious interactions.

Responsibilities:

- Simulate a Linux shell environment.
- Capture authentication attempts.
- Record commands entered during sessions.
- Generate JSON event logs.
- Record TTY session activity.
- Manage files downloaded or uploaded through supported interactions.

The collected information provides the raw material for subsequent forensic analysis.

### 3.3 Digital Evidence Processing Layer

**Technology:** Python

This layer contains the Digital Forensics Engine, responsible for processing and analyzing evidence collected from Cowrie.

It consists of the following modules:

#### 3.3.1 Collector

- Collect Cowrie JSON logs.
- Retrieve TTY session recordings.
- Identify captured files.
- Prepare evidence for processing.

#### 3.3.2 Parser

- Read and parse JSON event records.
- Extract relevant event attributes.
- Handle malformed or incomplete records.

#### 3.3.3 Normalizer

- Convert collected events into a consistent data structure.
- Standardize timestamps and event attributes.
- Prepare records for database storage and analysis.

#### 3.3.4 Integrity Module

- Calculate SHA-256 hashes.
- Record evidence metadata.
- Verify evidence integrity against previously recorded hashes.

#### 3.3.5 Timeline Module

- Organize recorded events chronologically.
- Associate related activities with their Honeypot sessions.
- Reconstruct attack activity timelines.

#### 3.3.6 IOC Extraction Module

- Extract relevant IP addresses.
- Identify suspicious domains and URLs when available.
- Identify file hashes.
- Extract other relevant indicators from recorded interactions.

### 3.4 Data Storage Layer

This layer is responsible for storing structured forensic records and original digital evidence.

**SQLite Database**

Used to store:

- Processed events.
- Session information.
- Extracted indicators.
- Evidence metadata.
- SHA-256 hashes.
- Investigation records.

**Amazon S3**

Used to store:

- Original JSON log files.
- TTY session recordings.
- Captured files.
- Evidence manifests.
- Generated investigation reports.

The original evidence should be preserved separately from the processed database records.

### 3.5 Application and Presentation Layer

**Technology:** Flask

The Flask web application provides the interface through which an investigator can access and examine forensic information.

Main functionalities:

- Display collected Honeypot events.
- View session information.
- Explore attack timelines.
- Examine extracted IOCs.
- Review evidence integrity information.
- Access investigation records.
- Generate and view PDF reports.

## 4. Data Flow

The proposed data flow follows these stages:

1. Suspicious users interact with the Cowrie Honeypot.
2. Cowrie records authentication attempts, commands, session activity, and supported file transfers.
3. Cowrie generates JSON logs, TTY recordings, and captured files.
4. The Collector retrieves the generated evidence.
5. The original evidence is preserved and its SHA-256 hash is calculated.
6. The Parser extracts relevant information from the collected events.
7. The Normalizer converts the extracted information into a consistent structure.
8. Processed events and associated metadata are stored in SQLite.
9. The Timeline Module reconstructs chronological activity.
10. The IOC Module extracts relevant indicators.
11. Original evidence and generated reports are stored in Amazon S3.
12. The Flask dashboard presents the investigation results.
13. The investigator can generate structured PDF reports.

## 5. Logical Architecture Diagram

The following diagram represents the main components and their relationships.

```mermaid
flowchart TD
    A["Suspicious Network Activity"] --> B["AWS EC2 - Ubuntu Server"]
    B --> C["Cowrie Honeypot"]
    
    C --> D["JSON Event Logs"]
    C --> E["TTY Recordings"]
    C --> F["Captured Files"]
    
    D --> G["Evidence Collector"]
    E --> G
    F --> G
    
    G --> H["Evidence Preservation"]
    H --> I["SHA-256 Integrity Verification"]
    H --> J["Python Digital Forensics Engine"]
    
    J --> K["Parser"]
    K --> L["Normalizer"]
    L --> M["SQLite Database"]
    
    M --> N["Timeline Reconstruction"]
    M --> O["IOC Extraction"]
    
    H --> P["Amazon S3"]
    
    N --> Q["Flask Web Dashboard"]
    O --> Q
    M --> Q
    
    Q --> R["PDF Investigation Reports"]
    R --> P
```

## 6. Component Interaction

The main component interactions are summarized below:

| Source Component | Destination Component | Purpose |
|---|---|---|
| Network Activity | Cowrie | Generate Honeypot interactions |
| Cowrie | Collector | Provide recorded evidence |
| Collector | Integrity Module | Calculate evidence hashes |
| Collector | Parser | Provide collected event records |
| Parser | Normalizer | Transfer extracted event information |
| Normalizer | SQLite | Store structured events |
| SQLite | Timeline Module | Provide chronological event data |
| SQLite | IOC Module | Provide data for indicator extraction |
| Integrity Module | SQLite | Store evidence integrity metadata |
| Collector | Amazon S3 | Preserve original evidence |
| SQLite | Flask | Provide investigation records |
| Timeline and IOC Modules | Flask | Provide analysis results |
| Flask | Amazon S3 | Store generated reports |

## 7. Security Considerations

The architecture must incorporate appropriate security controls:

- Restrict administrative SSH access to authorized IP addresses.
- Run Cowrie under a dedicated non-root user.
- Isolate the Honeypot from personal devices and sensitive internal networks.
- Apply restrictive AWS Security Group rules.
- Keep Amazon S3 buckets private.
- Use IAM permissions to control cloud resource access.
- Protect sensitive credentials and configuration values.
- Preserve original evidence files.
- Record evidence hashes and relevant collection metadata.
- Protect the dashboard with authentication before exposing it beyond a trusted environment.

## 8. Deployment Considerations

The initial deployment will use the following infrastructure:

| Component | Deployment Environment |
|---|---|
| Cowrie Honeypot | AWS EC2 |
| Ubuntu Server | AWS EC2 |
| Evidence Collector | Python on the cloud server |
| Digital Forensics Engine | Python development environment |
| SQLite Database | Application environment |
| Flask Dashboard | Development environment initially |
| Evidence Storage | Amazon S3 |

The exact distribution of processing components between the cloud server and development environment will be finalized during implementation.

## 9. Future Improvements

After completing the initial implementation, the architecture may be extended with:

- MITRE ATT&CK technique mapping.
- Threat intelligence integration.
- Automated notifications.
- Advanced forensic analytics.
- Additional Honeypot instances.
- Wazuh integration.
- Advanced visualization capabilities.

These improvements are optional and will not be considered mandatory for the initial version.

## 10. Conclusion

The proposed architecture provides a modular foundation for integrating Honeypot technology, cloud infrastructure, and digital forensic analysis.

By separating evidence collection, processing, storage, analysis, and presentation, the system will be easier to develop, test, maintain, and extend.

This architecture will serve as the technical reference for the implementation phase.
