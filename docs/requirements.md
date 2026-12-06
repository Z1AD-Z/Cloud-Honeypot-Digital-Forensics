# System Requirements
 
## 1. Introduction
 
This document defines the functional and non-functional requirements of the Cloud-Integrated Honeypot and Digital Forensics System.
 
It establishes the expected system capabilities, technical constraints, and quality requirements that will guide the design, implementation, and testing phases.
 
Every requirement has an identifier so that design decisions, tests, and acceptance criteria can refer to it.
 
## 2. System Overview
 
The proposed system aims to capture suspicious SSH and Telnet interactions through a Cowrie Honeypot deployed on an Amazon EC2 instance.
 
Collected data will be processed by a Python-based Digital Forensics Engine to extract relevant information, preserve digital evidence, reconstruct chronological timelines of recorded activities, and identify Indicators of Compromise (IOCs).
 
The deployment uses two environments and a private storage service:
 
- **AWS EC2 (acquisition environment):** Hosts the Cowrie Honeypot and the Collector. The Collector acquires the evidence, calculates its SHA-256 hashes, generates a hash manifest, and uploads the original evidence and the manifest to Amazon S3.
- **Amazon S3:** Provides private cloud storage for the original digital evidence, the hash manifests, and the generated reports.
- **Local investigation workstation:** Downloads the evidence and verifies it against the manifest (Integrity Module). It hosts the Parser, Normalizer, Timeline and IOC modules, the SQLite database, the Flask web dashboard, and the PDF report generation.
 
The honeypot host is exposed to hostile activity and is treated as untrusted. Forensic examination and analysis are not performed on the EC2 instance.
 
The Flask-based dashboard will provide an interface for viewing and investigating collected activities. Structured forensic investigation reports will be generated in PDF format.
 
Evidence is transferred through private Amazon S3 storage using restricted IAM permissions. The details of the transfer mechanism, such as the frequency of uploads, will be defined and validated during implementation.
 
## 3. Functional Requirements
 
Functional requirements describe the operations and services that the system must provide.
 
| ID | Requirement | Description |
|---|---|---|
| FR-01 | Honeypot Deployment | The system must deploy Cowrie in an AWS cloud environment. |
| FR-02 | Interaction Capture | The Honeypot must capture and record suspicious SSH and Telnet interactions supported by Cowrie. |
| FR-03 | Evidence Collection | The Collector, running on the EC2 instance, must collect available Cowrie JSON event logs, TTY session recordings, and supported captured files. |
| FR-04 | Event Parsing | The Forensics Engine must parse collected JSON events and extract relevant information. |
| FR-05 | Event Normalization | The system must normalize parsed events into a consistent internal structure, with timestamps expressed in UTC. |
| FR-06 | Data Storage | The system must store structured forensic records, evidence metadata, verification results, and chain-of-custody records in an SQLite database. |
| FR-07 | Evidence Hashing | The Collector must calculate a SHA-256 hash of each collected evidence file immediately after acquisition and before transfer, and must generate a hash manifest containing the file names, sizes, collection timestamps, and hashes. |
| FR-08 | Timeline Reconstruction | The system must reconstruct chronological timelines based on recorded Honeypot events. |
| FR-09 | IOC Extraction | The system must extract relevant Indicators of Compromise from available collected data. |
| FR-10 | Dashboard Visualization | The system must display investigation information through a Flask-based web dashboard. |
| FR-11 | Cloud Evidence Storage | The system must upload the original evidence and the hash manifest to a private Amazon S3 bucket, and must support authorized download and retrieval of that evidence. |
| FR-12 | Report Generation | The system must generate structured forensic investigation reports in PDF format and archive them in the private Amazon S3 bucket. |
| FR-13 | Automated Testing | The system must include automated tests to validate the functionality of its main components. |
| FR-14 | Transfer Verification | After evidence is downloaded to the investigation workstation, the Integrity Module must recalculate the SHA-256 hashes, compare them with the manifest, and record each result as match, mismatch, or missing. Evidence that fails verification must be flagged and excluded from examination. |
| FR-15 | Controlled Working Copies | The Parser must work only on working copies prepared from verified evidence. The downloaded original evidence must not be modified. |
| FR-16 | Chain of Custody | The system must record evidence-handling operations (collection, hashing, upload, download, verification, working-copy creation, and report generation) with the time and the actor or component responsible. |
 
## 4. Non-Functional Requirements
 
Non-functional requirements define the quality attributes and operational constraints of the system.
 
### 4.1 Security
 
- **SEC-01** Cloud infrastructure must be configured with appropriate security restrictions.
- **SEC-02** Administrative access to the EC2 instance must be restricted to authorized users.
- **SEC-03** The Honeypot environment must be isolated from personal and internal networks.
- **SEC-04** Cowrie must operate under a dedicated non-root account.
- **SEC-05** Access to stored digital evidence must be restricted through least-privilege permissions.
- **SEC-06** The Amazon S3 evidence bucket must remain private, with server-side encryption and Versioning enabled.
- **SEC-07** Sensitive configuration values and credentials must not be exposed in source code or public repositories.
- **SEC-08** Captured files and suspicious artifacts must never be executed as part of the project.
- **SEC-09** The Flask dashboard must require authentication, and it must not expose S3 credentials or unrestricted storage access to the browser.
- **SEC-10** S3 Object Lock is planned for the evidence objects. Its use, retention mode, and retention period will be decided during implementation. It must not be assumed to be active before it is configured and verified.
 
### 4.2 Evidence Integrity
 
- **INT-01** The system must calculate SHA-256 hashes for collected evidence files on the EC2 instance, before any transfer.
- **INT-02** Original evidence files must be preserved without modification during forensic processing.
- **INT-03** Recorded hashes must be stored in a hash manifest and with the relevant evidence metadata.
- **INT-04** Integrity verification must allow comparison between previously recorded hashes and subsequently calculated hashes, after download and before examination.
- **INT-05** Evidence metadata should include relevant collection information, such as the file name, collection time, and calculated hash.
- **INT-06** Hash verification must be used to detect changes and must not be treated as independent proof of evidence authenticity or completeness. A hash calculated on EC2 is a reference value taken at collection time.
- **INT-07** The hash manifest must be protected against modification at least as strongly as the evidence it describes.
 
### 4.3 Performance
 
The targets below are proposed values. They will be confirmed or adjusted after benchmarking on the reference workstation.
 
- **PERF-01** The Parser and Normalizer should process at least 100,000 Cowrie events in under 5 minutes.
- **PERF-02** Dashboard pages should display their results within 3 seconds with 100,000 stored events.
- **PERF-03** Hash verification of the full evidence set should complete within 1 minute per 1 GB, excluding download time.
- **PERF-04** Evidence collection and transfer should operate within the available cloud and network resources and within the project's cost budget.
 
### 4.4 Reliability
 
- **REL-01** The system should handle malformed or incomplete log entries without stopping the entire processing pipeline.
- **REL-02** Errors occurring during evidence collection, processing, and analysis should be recorded.
- **REL-03** Original evidence should remain available if an analysis operation fails.
- **REL-04** The system should avoid losing previously collected evidence when a processing operation encounters an error.
- **REL-05** An interrupted upload or download must be detectable, and must not be treated as verified evidence.
 
### 4.5 Maintainability
 
- **MNT-01** The application must use a modular architecture.
- **MNT-02** Each forensic processing component should have a clearly defined responsibility.
- **MNT-03** Source code should follow consistent naming and documentation conventions.
- **MNT-04** Git should be used to track development changes.
- **MNT-05** Automated tests should support the validation of individual components.
- **MNT-06** The architecture diagram, the written architecture, and the data-flow documentation must be kept consistent with each other.
 
### 4.6 Usability
 
- **USE-01** The dashboard should provide a clear interface for viewing recorded activities.
- **USE-02** Investigation information should be organized and easy to understand.
- **USE-03** Generated PDF reports should present investigation findings in a structured format.
- **USE-04** Relevant evidence and investigation records should be accessible through the dashboard.
 
### 4.7 Scalability
 
- **SCA-01** The architecture should allow additional processing modules to be integrated.
- **SCA-02** Cloud resources should be adjustable according to system requirements.
- **SCA-03** The storage architecture should support increasing evidence volumes within the project's resource constraints.
 
## 5. Technical Requirements
 
| Component | Technology |
|---|---|
| Cloud Platform | Amazon Web Services (AWS) |
| Compute Service | Amazon EC2 |
| Operating System | Ubuntu Server 24.04 LTS |
| Honeypot | Cowrie |
| Programming Language | Python |
| Database | SQLite |
| Web Framework | Flask |
| Cloud Storage | Amazon S3 |
| Cloud Access Library | boto3 |
| Integrity Algorithm | SHA-256 |
| PDF Report Generation | ReportLab |
| Automated Testing | pytest |
| Version Control | Git and GitHub |
 
## 6. Hardware and Software Requirements
 
### 6.1 Development and Investigation Environment
 
The local investigation workstation will include:
 
- A personal computer running Windows or Linux.
- Visual Studio Code.
- Python 3.11 or later.
- Git and GitHub.
- SSH client for remote server administration.
- AWS credentials with restricted permissions for evidence download.
- A modern web browser.
 
The local workstation will host the Integrity Module (verification), the Parser, the Normalizer, the Timeline and IOC modules, the SQLite database, the Flask dashboard, and the PDF report generation during the initial implementation.
 
### 6.2 Cloud Environment
 
The cloud infrastructure will include:
 
- An AWS account.
- An Ubuntu Server 24.04 LTS EC2 instance.
- Cowrie Honeypot.
- The Collector.
- A dedicated non-root account for running Cowrie.
- Appropriate network security configurations.
- An Amazon S3 bucket configured for private evidence storage.
- Appropriate AWS permissions for authorized evidence storage operations.
 
The initial EC2 instance size will be selected according to resource availability, observed workload, and estimated operating costs.
 
## 7. Constraints and Limitations
 
The initial implementation will operate under the following constraints:
 
- The project will use Cowrie Shell Mode.
- The system will focus on SSH and Telnet interactions.
- Analysis will be based on information recorded and collected by the Honeypot.
- Cowrie will provide recorded interactions and supported session information; the system will not capture every possible attacker action or the attacker's actual operating system.
- The evidence scope is limited to Cowrie-generated logs, session recordings, and captured files. The system will not acquire the memory or the disk image of the EC2 instance.
- The system will not perform full network packet capture and analysis.
- SQLite will be used for structured forensic records.
- Amazon S3 will be used for private digital evidence storage.
- The system will not execute real malware or suspicious captured files.
- The system will not attempt to identify the real-world identity of attackers.
- The technical measures of the project do not independently guarantee the legal admissibility of the evidence.
- Advanced machine-learning-based detection and large-scale SIEM integration are outside the initial scope.
 
## 8. Acceptance Criteria
 
The system will be considered functionally successful when the following conditions are demonstrated:
 
1. Cowrie is successfully deployed on AWS EC2 and captures authorized test interactions.
2. Available Honeypot event logs, TTY recordings, and supported captured files can be collected on EC2.
3. SHA-256 hashes and a hash manifest are generated on EC2 before the evidence is uploaded.
4. The original evidence and the manifest can be stored in, and retrieved from, the private Amazon S3 bucket.
5. Integrity verification after download identifies a change made to a test evidence file after its original hash has been recorded, and the modified file is excluded from examination.
6. The Python Forensics Engine successfully parses collected JSON events from verified working copies.
7. Parsed events are normalized (with UTC timestamps) and stored correctly in SQLite.
8. Chronological timelines can be reconstructed from collected events.
9. Relevant IOCs can be extracted from recorded activities.
10. Evidence-handling operations are recorded in the chain-of-custody log.
11. Investigation information is accessible through the Flask dashboard, which requires authentication.
12. Structured PDF investigation reports can be generated and archived in the private Amazon S3 bucket.
13. Automated tests validate the main forensic processing components.
 
## 9. Traceability
 
| Area | Requirements | Architecture components |
|---|---|---|
| Acquisition | FR-01, FR-02, FR-03 | EC2, Cowrie, Collector |
| Hashing and transfer | FR-07, FR-11, INT-01, INT-03 | Collector, Integrity Module (shared code), Amazon S3 |
| Verification and custody | FR-14, FR-15, FR-16, INT-04 | Integrity Module, SQLite |
| Examination | FR-04, FR-05, FR-15 | Parser, Normalizer |
| Analysis | FR-08, FR-09 | Timeline Module, IOC Extraction Module |
| Storage | FR-06, FR-11 | SQLite, Amazon S3 |
| Reporting | FR-10, FR-12 | Flask dashboard, ReportLab |
| Validation | FR-13, MNT-05 | pytest |
 
## 10. Conclusion
 
This requirements document establishes the functional capabilities, quality attributes, technical environment, and limitations of the proposed system.
 
These requirements will serve as a reference throughout the design, development, and testing phases to ensure that the final implementation meets the project's objectives.
 