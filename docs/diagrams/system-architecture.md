# System Architecture Diagram

## 1. Overview

This document presents the proposed high-level architecture of the Cloud-Integrated Honeypot and Digital Forensics System.

The diagram shows how suspicious SSH and Telnet interactions are captured by Cowrie, how the resulting artifacts are acquired and preserved, and how controlled working copies are processed by the Python Digital Forensics Engine. It also shows the separation between original evidence stored in Amazon S3 and structured forensic records stored in SQLite.

The architecture is a design for the planned implementation. It does not imply that every component has already been deployed or implemented.

## 2. High-Level Architecture

```mermaid
flowchart TB

    A["External Attacker"]

    subgraph AWS["AWS CLOUD ENVIRONMENT"]
        direction TB
        B["Amazon EC2<br/>Ubuntu Server 24.04 LTS"]
        G["Administrative Access<br/>Restricted SSH and IAM Permissions"]
        C["Cowrie SSH / Telnet Honeypot"]
        D["JSON Audit Logs<br/>cowrie.json"]
        E["TTY Session Recordings"]
        F["Captured Files<br/>Supported File Transfers"]

        B --> C
        C --> D
        C --> E
        C --> F
        G -.-> B
    end

    subgraph ENGINE["PYTHON DIGITAL FORENSICS ENGINE"]
        direction TB
        H["Collector"]
        I["Integrity Module<br/>SHA-256, Hash Manifest, and Transfer Verification"]
        J["Parser"]
        K["Normalizer"]
        L["Timeline Reconstruction"]
        M["IOC Extraction"]

        H --> I
        I -->|"Controlled Working Copies"| J
        J --> K
        K --> L
        K --> M
    end

    subgraph STORAGE["DATA STORAGE"]
        direction LR
        N["Amazon S3<br/>Original Evidence and Hash Manifest<br/>Encryption, Versioning, and Configured Object Lock"]
        O["SQLite Database<br/>Normalized Events, Evidence Metadata,<br/>Timelines, and IOCs"]
    end

    subgraph APP["INVESTIGATOR INTERFACE"]
        direction TB
        P["Flask Web Dashboard"]
        Q["PDF Report Generation<br/>ReportLab"]
        P --> Q
    end

    subgraph VALIDATION["PROJECT VALIDATION AND DOCUMENTATION"]
        direction LR
        R["pytest<br/>Automated Tests"]
        S["Documentation<br/>and Screenshots"]
    end

    A -->|"SSH / Telnet Interaction"| B

    D --> H
    E --> H
    F --> H

    I -->|"Original Evidence and Hash Manifest"| N
    I -->|"Integrity Metadata and Verification Records"| O
    K -->|"Normalized Events"| O
    L -->|"Timeline Results"| O
    M -->|"Extracted Indicators"| O

    O -->|"Investigation Data"| P
    N -.->|"Authorized Evidence Retrieval"| P
    Q -->|"Generated PDF Reports"| N

    classDef component fill:#123B63,stroke:#0B2945,color:#FFFFFF,stroke-width:1.5px
    classDef support fill:#FFFFFF,stroke:#64748B,color:#243247,stroke-width:1.3px

    class A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q component
    class R,S support

    style AWS fill:#EAF2FF,stroke:#6B93C7,color:#193653,stroke-width:1.5px
    style ENGINE fill:#EAF7F0,stroke:#68A889,color:#1E4935,stroke-width:1.5px
    style STORAGE fill:#FFF4DB,stroke:#D4A84D,color:#5B4216,stroke-width:1.5px
    style APP fill:#F2EAFE,stroke:#9B7BC7,color:#3F2B5B,stroke-width:1.5px
    style VALIDATION fill:#F1F4F8,stroke:#9AA7B7,color:#344256,stroke-width:1.5px
```

### 2.1 Evidence Preservation and Processing

The Integrity Module calculates SHA-256 hashes for acquired evidence and creates a hash manifest. The original acquired artifacts and their manifest are archived in Amazon S3. The system verifies transferred evidence against the recorded hashes.

The Parser receives controlled working copies for examination. Parsing and analysis must not modify the preserved evidence master.

### 2.2 Storage Responsibilities

| Storage Component | Information Stored | Purpose |
|---|---|---|
| Amazon S3 | Original Cowrie JSON logs, TTY recordings, captured files, hash manifests, and generated PDF reports | Preserve original evidence and archive investigation reports |
| SQLite | Normalized events, session information, evidence metadata, hash values, verification records, timelines, IOCs, and report metadata | Store structured information used by the forensic engine and investigator dashboard |

S3 Versioning, encryption, restricted IAM permissions, and Object Lock retention settings are planned security controls. Object Lock retention must be configured according to the project's evidence-retention requirements.

## 3. Architecture Components

| Component | Technology | Responsibility |
|---|---|---|
| Cloud Infrastructure | AWS EC2 | Provides the cloud computing environment |
| Operating System | Ubuntu Server 24.04 LTS | Hosts the Honeypot and collection services |
| Honeypot | Cowrie | Records suspicious SSH and Telnet interactions |
| Evidence Collector | Python | Acquires Cowrie-generated artifacts |
| Integrity Module | SHA-256 | Hashes acquired evidence and verifies integrity |
| Parser | Python | Extracts information from working copies and supported artifact formats |
| Normalizer | Python | Converts extracted event data into a consistent structure |
| Timeline Module | Python | Reconstructs chronological Honeypot activity |
| IOC Extraction Module | Python | Identifies potentially relevant indicators |
| Structured Storage | SQLite | Stores normalized forensic records and analysis results |
| Evidence Archive | Amazon S3 | Preserves original evidence, manifests, and generated reports |
| Web Application | Flask | Provides the investigator interface |
| PDF Report Generation | ReportLab | Generates structured forensic investigation reports |
| Automated Testing | pytest | Tests implemented modules and application functionality |

## 4. Main Data Processing Sequence

1. External users interact with the Cowrie Honeypot through SSH or Telnet.
2. Cowrie generates JSON audit logs, TTY session recordings, and captured files from supported interactions.
3. The Collector acquires the relevant artifacts and records collection metadata.
4. The Integrity Module calculates SHA-256 hashes and generates a hash manifest.
5. Original acquired evidence and its manifest are archived in Amazon S3.
6. The transferred evidence is verified against the recorded hashes.
7. Controlled working copies are prepared for forensic examination.
8. The Parser extracts relevant information, and the Normalizer standardizes event records.
9. Normalized events are stored in SQLite.
10. The Timeline and IOC Extraction modules analyze the normalized records and store their results in SQLite.
11. The Flask dashboard presents investigation information and provides authorized evidence retrieval through backend operations.
12. ReportLab generates PDF investigation reports, which are archived in Amazon S3.

## 5. Design Considerations

- **Modularity:** Each component has a clearly defined responsibility.
- **Separation of Concerns:** Acquisition, preservation, examination, analysis, storage, and presentation are separated.
- **Evidence Integrity:** Original acquired evidence is preserved separately from working copies and checked using SHA-256 hashes.
- **Traceability:** Collection metadata, hash manifests, verification results, and evidence-handling activities are recorded.
- **Security:** Cloud resources, the Honeypot host, the dashboard, and stored evidence are protected through access restrictions.
- **Maintainability:** Individual modules can be developed and tested independently.
- **Scalability:** Cloud resources and storage capacity can be adjusted according to project requirements.

## 6. SVG Export

The following SVG is the visual export of this architecture. Keep it synchronized with the Mermaid source above whenever the architecture changes.

![Cloud-Integrated Honeypot and Digital Forensics System Architecture](../resources/system-architecture.svg)

## 7. Conclusion

The proposed architecture defines how suspicious interactions are captured by Cowrie, how generated artifacts are acquired and preserved, and how controlled working copies are processed to produce structured forensic findings. It also separates original evidence archiving in Amazon S3 from structured investigation data in SQLite and presents the results through a Flask-based investigator interface.