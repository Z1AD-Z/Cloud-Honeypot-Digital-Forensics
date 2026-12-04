
# System Architecture Diagram

## 1. Overview

This document presents the high-level architecture of the Cloud-Integrated Honeypot and Digital Forensics System.

The diagram illustrates the main components of the platform, their responsibilities, and the relationships between the Honeypot infrastructure, evidence processing modules, storage services, and web application.

## 2. High-Level Architecture

```mermaid
flowchart TB
    subgraph CLOUD["AWS Cloud Environment"]
        subgraph INFRA["Infrastructure Layer"]
            EC2["Amazon EC2"]
            UBUNTU["Ubuntu Server"]
            EC2 --> UBUNTU
        end

        subgraph HONEYPOT["Honeypot Layer"]
            COWRIE["Cowrie Honeypot"]
            JSON["JSON Event Logs"]
            TTY["TTY Session Recordings"]
            FILES["Captured Files"]

            COWRIE --> JSON
            COWRIE --> TTY
            COWRIE --> FILES
        end

        UBUNTU --> COWRIE

        subgraph FORENSICS["Digital Forensics Engine - Python"]
            COLLECTOR["Evidence Collector"]
            PARSER["JSON Parser"]
            NORMALIZER["Event Normalizer"]
            INTEGRITY["Integrity Verification - SHA-256"]
            TIMELINE["Timeline Reconstruction"]
            IOC["IOC Extraction"]

            COLLECTOR --> PARSER
            PARSER --> NORMALIZER
            COLLECTOR --> INTEGRITY
            NORMALIZER --> TIMELINE
            NORMALIZER --> IOC
        end

        JSON --> COLLECTOR
        TTY --> COLLECTOR
        FILES --> COLLECTOR

        subgraph STORAGE["Storage Layer"]
            SQLITE[("SQLite Database")]
            S3[("Amazon S3")]
        end

        NORMALIZER --> SQLITE
        INTEGRITY --> SQLITE
        COLLECTOR --> S3

        subgraph APPLICATION["Application Layer"]
            FLASK["Flask Web Application"]
            DASHBOARD["Investigation Dashboard"]
            REPORTS["PDF Investigation Reports"]

            FLASK --> DASHBOARD
            FLASK --> REPORTS
        end

        SQLITE --> FLASK
        TIMELINE --> FLASK
        IOC --> FLASK
        INTEGRITY --> FLASK
        FLASK --> S3
    end

    INVESTIGATOR["Security Investigator"]

    INVESTIGATOR --> DASHBOARD
```

## 3. Architecture Components

| Component | Technology | Responsibility |
|---|---|---|
| Cloud Infrastructure | AWS EC2 | Provides the cloud computing environment |
| Operating System | Ubuntu Server | Hosts the Honeypot services |
| Honeypot | Cowrie | Captures suspicious SSH and Telnet interactions |
| Evidence Collector | Python | Collects generated logs and evidence |
| JSON Parser | Python | Extracts information from JSON events |
| Event Normalizer | Python | Standardizes collected event records |
| Integrity Module | SHA-256 | Calculates and verifies evidence hashes |
| Timeline Module | Python | Reconstructs chronological activities |
| IOC Module | Python | Extracts relevant indicators |
| Database | SQLite | Stores structured forensic records |
| Cloud Storage | Amazon S3 | Preserves original evidence and reports |
| Web Application | Flask | Provides investigation functionalities |
| Dashboard | HTML/CSS/JavaScript | Displays forensic investigation results |

## 4. Main Architecture Layers

### 4.1 Infrastructure Layer

Provides the cloud environment using AWS EC2 and Ubuntu Server.

### 4.2 Honeypot Layer

Uses Cowrie to simulate a Linux shell environment and record suspicious SSH and Telnet interactions.

### 4.3 Evidence Processing Layer

Uses Python modules to collect, parse, normalize, preserve, and analyze the generated evidence.

### 4.4 Storage Layer

Uses SQLite for structured forensic records and Amazon S3 for original evidence files and generated reports.

### 4.5 Application Layer

Uses Flask to provide a centralized interface for reviewing events, timelines, IOCs, and investigation reports.

## 5. Data Processing Sequence

The overall processing sequence is:

1. Suspicious interactions reach the Cowrie Honeypot.
2. Cowrie records session activities and generates evidence files.
3. The Evidence Collector retrieves the generated files.
4. Original evidence is preserved and SHA-256 hashes are calculated.
5. JSON events are parsed and normalized.
6. Structured event records are stored in SQLite.
7. Timeline reconstruction and IOC extraction are performed.
8. Investigation results are presented through the Flask dashboard.
9. Original evidence and generated reports are stored in Amazon S3.

## 6. Design Considerations

The architecture follows these principles:

- **Modularity:** Each component has a clearly defined responsibility.
- **Separation of Concerns:** Evidence collection, processing, storage, and presentation are separated.
- **Evidence Integrity:** Original evidence is preserved and protected through hash verification.
- **Security:** Cloud infrastructure and stored evidence are protected through access restrictions.
- **Maintainability:** New analysis modules can be integrated without redesigning the entire system.
- **Scalability:** Cloud resources and storage capacity can be adjusted according to project requirements.

## 7. Conclusion

The proposed architecture establishes the technical foundation of the Cloud-Integrated Honeypot and Digital Forensics System.

It defines how suspicious interactions are captured, how digital evidence is collected and processed, and how forensic investigation results are made accessible through a centralized web application.
