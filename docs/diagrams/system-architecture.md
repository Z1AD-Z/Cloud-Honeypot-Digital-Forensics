# System Architecture Diagram
 
## 1. Overview
 
This document contains the editable Mermaid source of the system architecture diagram of the Cloud-Integrated Honeypot and Digital Forensics System.
 
The diagram shows two deployment environments:
 
- the **AWS cloud environment**, where evidence is generated, hashed, and archived;
- the **local investigation workstation**, where evidence is downloaded, verified, examined, analyzed, and reported.
 
The exported diagram is available in `docs/resources/system-architecture.svg` (and `.png`). The Mermaid source and the exported image must be kept synchronized whenever the architecture is modified.
 
## 2. Architecture Diagram
 
```mermaid
flowchart TB
    ATT["External Attacker<br/>SSH / Telnet client"]
 
    subgraph AWS["01 - AWS Cloud Environment"]
        ADM["Administrative Access<br/>Restricted SSH and IAM"]
        subgraph EC2["Amazon EC2 - Ubuntu Server 24.04 LTS"]
            COW["Cowrie Honeypot"]
            ART["JSON Audit Logs<br/>TTY Session Recordings<br/>Captured Files"]
            COL["Collector<br/>SHA-256 hashing + hash manifest"]
        end
        S3["Amazon S3 - private evidence storage<br/>Original evidence + hash manifest<br/>Encryption and versioning, Object Lock planned"]
    end
 
    subgraph WS["Local Investigation Workstation"]
        subgraph ENG["02 - Python Digital Forensics Engine"]
            INT["Integrity Module<br/>Transfer verification"]
            PAR["Parser"]
            NOR["Normalizer"]
            TIM["Timeline Reconstruction"]
            IOC["IOC Extraction"]
        end
        subgraph STO["03 - Local Data Storage"]
            SQL[("SQLite Database")]
        end
        subgraph INTF["04 - Investigator Interface"]
            FLK["Flask Web Dashboard"]
            RPT["PDF Report Generation<br/>ReportLab"]
        end
        subgraph SUP["05 - Project Validation"]
            TST["pytest"]
            DOC["Documentation and screenshots"]
        end
    end
 
    ATT -->|"SSH / Telnet"| COW
    ADM -.->|"Admin access"| EC2
    COW --> ART
    ART --> COL
    COL -->|"Evidence + manifest"| S3
    S3 -.->|"Authorized download"| INT
    INT --> PAR
    PAR --> NOR
    NOR --> TIM
    NOR --> IOC
    INT -->|"Verification results"| SQL
    NOR -->|"Normalized events"| SQL
    TIM -->|"Timeline results"| SQL
    IOC -->|"Extracted IOCs"| SQL
    SQL -->|"Investigation data"| FLK
    S3 -.->|"Authorized evidence retrieval"| FLK
    FLK --> RPT
    RPT -->|"Archive PDF reports"| S3
    TST -.->|"Validates"| ENG
```
 
Solid arrows represent evidence or application data flow. Dashed arrows represent administrative access, controlled evidence retrieval, or validation.
 
## 3. Diagram Containers
 
| Container | Environment | Components |
| --------- | ----------- | ---------- |
| 01 - Infrastructure, Honeypot, and Evidence Storage | AWS | Amazon EC2, Cowrie, JSON audit logs, TTY recordings, captured files, Collector (hashing and manifest), Administrative Access, Amazon S3 |
| 02 - Verification, Examination, and Analysis | Local workstation | Integrity Module (verification), Parser, Normalizer, Timeline Reconstruction, IOC Extraction |
| 03 - Structured Forensic Records | Local workstation | SQLite database |
| 04 - Investigation and Reporting | Local workstation | Flask web dashboard, ReportLab PDF report generation |
| 05 - Supporting Activities | Local workstation | pytest, documentation and screenshots |
 
## 4. Key Design Decisions Shown in the Diagram
 
- **Two environments.** The honeypot host is exposed and untrusted. Analysis is performed on a separate local workstation.
- **Hash before transfer.** The Collector hashes the evidence and generates the manifest on EC2, before the upload to S3.
- **Verify after transfer.** The local Integrity Module recalculates the hashes after the authorized download and before the Parser examines the evidence.
- **Original evidence and derived data are separate.** S3 holds the original evidence and the manifest. SQLite holds the derived forensic records.
- **Parallel analysis branches.** Timeline Reconstruction and IOC Extraction both receive the normalized events and do not depend on each other.
- **Object Lock is planned.** Its retention mode and period will be decided during implementation.
 
## 5. Exported Diagram
 
![Cloud-Integrated Honeypot and Digital Forensics System Architecture](../resources/system-architecture.svg)
 
## 6. Related Documents
 
- [Architecture Overview](../architecture.md)
- [Data Flow Diagram](data-flow.md)
- [AWS Infrastructure Diagram](aws-infrastructure.md)
- [Forensic Workflow](forensic-workflow.md)
 