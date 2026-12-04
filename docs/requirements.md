
# System Requirements

## 1. Introduction

This document defines the functional and non-functional requirements of the Cloud-Integrated Honeypot and Digital Forensics System.

It establishes the expected system capabilities, technical constraints, and quality requirements that will guide the design, implementation, and testing phases.

## 2. System Overview

The proposed system aims to capture suspicious SSH and Telnet interactions through a Cowrie Honeypot deployed on an Amazon EC2 instance.

Collected data will be processed by a Python-based Digital Forensics Engine to extract relevant information, preserve digital evidence, reconstruct chronological timelines of recorded activities, and identify Indicators of Compromise (IOCs).

The initial deployment will use a distributed architecture:

- **AWS EC2:** Hosts the Cowrie Honeypot and evidence collection components.
- **Local Workstation:** Hosts the main Digital Forensics Engine, SQLite database, and Flask web dashboard.
- **Amazon S3:** Provides private cloud storage for collected digital evidence.

The evidence collection process will include SHA-256 hashing before evidence transfer to support subsequent integrity verification.

The Flask-based dashboard will provide an interface for viewing and investigating collected activities. Structured forensic investigation reports will be generated in PDF format.

The communication and evidence-transfer mechanisms between the cloud infrastructure and the local investigation environment will be defined and validated during implementation.

## 3. Functional Requirements

Functional requirements describe the operations and services that the system must provide.

| ID | Requirement | Description |
|---|---|---|
| FR-01 | Honeypot Deployment | The system must deploy Cowrie in an AWS cloud environment. |
| FR-02 | Interaction Capture | The Honeypot must capture and record suspicious SSH and Telnet interactions supported by Cowrie. |
| FR-03 | Evidence Collection | The system must collect available Cowrie JSON event logs, TTY session recordings, and supported captured files. |
| FR-04 | Event Parsing | The Forensics Engine must parse collected JSON events and extract relevant information. |
| FR-05 | Event Normalization | The system must normalize parsed events into a consistent internal structure. |
| FR-06 | Data Storage | The system must store structured forensic records and relevant investigation metadata in an SQLite database. |
| FR-07 | Evidence Integrity | The system must calculate SHA-256 hashes for collected evidence files and support subsequent integrity verification against recorded hashes. |
| FR-08 | Timeline Reconstruction | The system must reconstruct chronological timelines based on recorded Honeypot events. |
| FR-09 | IOC Extraction | The system must extract relevant Indicators of Compromise from available collected data. |
| FR-10 | Dashboard Visualization | The system must display investigation information through a Flask-based web dashboard. |
| FR-11 | Cloud Evidence Storage | The system must support storing and retrieving digital evidence from a private Amazon S3 bucket. |
| FR-12 | Report Generation | The system must generate structured forensic investigation reports in PDF format. |
| FR-13 | Automated Testing | The system must include automated tests to validate the functionality of its main components. |

## 4. Non-Functional Requirements

Non-functional requirements define the quality attributes and operational constraints of the system.

### 4.1 Security

- Cloud infrastructure must be configured with appropriate security restrictions.
- Administrative access to the EC2 instance must be restricted to authorized users.
- The Honeypot environment must be isolated from personal and internal networks.
- Cowrie must operate under a dedicated non-root account.
- Access to stored digital evidence must be restricted through appropriate permissions.
- The Amazon S3 evidence bucket must remain private.
- Sensitive configuration values and credentials must not be exposed in source code or public repositories.
- Captured files and suspicious artifacts must never be executed as part of the project.

### 4.2 Evidence Integrity

- The system must calculate SHA-256 hashes for collected evidence files.
- Original evidence files must be preserved without modification during forensic processing.
- Recorded hashes must be stored with relevant evidence metadata.
- Integrity verification must allow comparison between previously recorded hashes and subsequently calculated hashes.
- Evidence metadata should include relevant collection information, such as the file name, collection time, and calculated hash.
- Hash verification must be used to detect changes and must not be treated as independent proof of evidence authenticity or completeness.

### 4.3 Performance

- The system should process collected events efficiently under the expected project workload.
- Database operations should remain responsive during normal investigation activities.
- Dashboard pages should display investigation information without unnecessary delays.
- Evidence collection and transfer should operate within the available cloud and network resources.

### 4.4 Reliability

- The system should handle malformed or incomplete log entries without stopping the entire processing pipeline.
- Errors occurring during evidence collection, processing, and analysis should be recorded.
- Original evidence should remain available if an analysis operation fails.
- The system should avoid losing previously collected evidence when a processing operation encounters an error.

### 4.5 Maintainability

- The application must use a modular architecture.
- Each forensic processing component should have a clearly defined responsibility.
- Source code should follow consistent naming and documentation conventions.
- Git should be used to track development changes.
- Automated tests should support the validation of individual components.

### 4.6 Usability

- The dashboard should provide a clear interface for viewing recorded activities.
- Investigation information should be organized and easy to understand.
- Generated PDF reports should present investigation findings in a structured format.
- Relevant evidence and investigation records should be accessible through the dashboard.

### 4.7 Scalability

- The architecture should allow additional processing modules to be integrated.
- Cloud resources should be adjustable according to system requirements.
- The storage architecture should support increasing evidence volumes within the project's resource constraints.

## 5. Technical Requirements

| Component | Technology |
|---|---|
| Cloud Platform | Amazon Web Services (AWS) |
| Compute Service | Amazon EC2 |
| Operating System | Ubuntu Server |
| Honeypot | Cowrie |
| Programming Language | Python |
| Database | SQLite |
| Web Framework | Flask |
| Cloud Storage | Amazon S3 |
| Integrity Algorithm | SHA-256 |
| PDF Report Generation | ReportLab |
| Automated Testing | pytest |
| Version Control | Git and GitHub |

## 6. Hardware and Software Requirements

### 6.1 Development Environment

The development environment will include:

- A personal computer running Windows or Linux.
- Visual Studio Code.
- Python development environment.
- Git and GitHub.
- SSH client for remote server administration.
- A modern web browser.

The local workstation will host the main Digital Forensics Engine, SQLite database, and Flask dashboard during the initial implementation.

### 6.2 Cloud Environment

The cloud infrastructure will include:

- An AWS account.
- An Ubuntu Server EC2 instance.
- Cowrie Honeypot.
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
- The system will not perform full network packet capture and analysis.
- SQLite will be used for structured forensic records.
- Amazon S3 will be used for private digital evidence storage.
- The system will not execute real malware or suspicious captured files.
- The system will not attempt to identify the real-world identity of attackers.
- Advanced machine-learning-based detection and large-scale SIEM integration are outside the initial scope.

## 8. Acceptance Criteria

The system will be considered functionally successful when the following conditions are demonstrated:

1. Cowrie is successfully deployed on AWS EC2 and captures authorized test interactions.
2. Available Honeypot event logs, TTY recordings, and supported captured files can be collected.
3. The Python Forensics Engine successfully parses collected JSON events.
4. Parsed events are normalized and stored correctly in SQLite.
5. SHA-256 hashes are calculated for collected evidence files.
6. Integrity verification successfully identifies a change made to a test evidence file after its original hash has been recorded.
7. Chronological timelines can be reconstructed from collected events.
8. Relevant IOCs can be extracted from recorded activities.
9. Investigation information is accessible through the Flask dashboard.
10. Digital evidence can be stored in and retrieved from the private Amazon S3 bucket.
11. Structured PDF investigation reports can be generated.
12. Automated tests validate the main forensic processing components.

## 9. Conclusion

This requirements document establishes the functional capabilities, quality attributes, technical environment, and limitations of the proposed system.

These requirements will serve as a reference throughout the design, development, and testing phases to ensure that the final implementation meets the project's objectives.
