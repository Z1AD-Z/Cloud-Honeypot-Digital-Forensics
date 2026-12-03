
# System Requirements

## 1. Introduction

This document defines the functional and non-functional requirements of the Cloud-Integrated Honeypot and Digital Forensics System.

It establishes the expected system capabilities, technical constraints, and quality requirements that will guide the design, implementation, and testing phases.

## 2. System Overview

The proposed system aims to capture suspicious SSH and Telnet interactions through a Cowrie Honeypot deployed on AWS EC2.

Collected data will be processed by a Python-based Digital Forensics Engine to extract relevant information, preserve digital evidence, reconstruct attack timelines, and identify Indicators of Compromise (IOCs).

A Flask-based web dashboard will provide an interface for viewing and investigating collected activities. Amazon S3 will be used for storing digital evidence and investigation reports.

## 3. Functional Requirements

Functional requirements describe the operations and services that the system must provide.

| ID | Requirement | Description |
|---|---|---|
| FR-01 | Honeypot Deployment | The system must deploy Cowrie in an AWS cloud environment. |
| FR-02 | Interaction Capture | The Honeypot must capture suspicious SSH and Telnet interactions. |
| FR-03 | Log Collection | The system must collect Cowrie JSON logs and TTY session recordings. |
| FR-04 | Event Parsing | The Forensics Engine must parse collected JSON events. |
| FR-05 | Event Normalization | The system must normalize collected events into a consistent structure. |
| FR-06 | Data Storage | The system must store structured forensic records in an SQLite database. |
| FR-07 | Evidence Integrity | The system must calculate SHA-256 hashes to verify digital evidence integrity. |
| FR-08 | Timeline Reconstruction | The system must reconstruct chronological timelines of recorded activities. |
| FR-09 | IOC Extraction | The system must extract relevant Indicators of Compromise from collected data. |
| FR-10 | Dashboard Visualization | The system must display investigation data through a Flask web dashboard. |
| FR-11 | Cloud Evidence Storage | The system must support storing digital evidence in Amazon S3. |
| FR-12 | Report Generation | The system must generate structured forensic investigation reports in PDF format. |

## 4. Non-Functional Requirements

Non-functional requirements define the quality attributes and operational constraints of the system.

### 4.1 Security

- Cloud infrastructure must be configured with appropriate security restrictions.
- Administrative access must be restricted to authorized users.
- Honeypot services must operate in an isolated environment.
- Access to stored evidence must be controlled.
- Sensitive configuration values must not be exposed in source code.

### 4.2 Evidence Integrity

- The system must calculate SHA-256 hashes for collected evidence.
- Original evidence files must be preserved.
- Integrity verification must allow comparison between recorded and subsequently calculated hashes.
- Evidence metadata must include relevant collection information.

### 4.3 Performance

- The system should process collected events efficiently.
- Database operations should remain responsive under the expected project workload.
- Dashboard pages should display investigation information without unnecessary delays.

### 4.4 Reliability

- The system should handle malformed or incomplete log entries without stopping the entire processing pipeline.
- Errors during evidence collection and analysis should be recorded.
- Original evidence should remain available if an analysis operation fails.

### 4.5 Maintainability

- The application must use a modular architecture.
- Each forensic processing component should have a clearly defined responsibility.
- Source code should follow consistent naming and documentation conventions.
- Git should be used to track development changes.

### 4.6 Usability

- The dashboard should provide a clear interface for viewing recorded activities.
- Investigation information should be organized and easy to understand.
- Generated reports should present findings in a structured format.

### 4.7 Scalability

- The architecture should allow additional processing modules to be integrated.
- Cloud resources should be adjustable according to system requirements.
- The storage architecture should support increasing evidence volumes.

## 5. Technical Requirements

| Component | Requirement |
|---|---|
| Cloud Platform | Amazon Web Services |
| Compute Service | Amazon EC2 |
| Operating System | Ubuntu Server |
| Honeypot | Cowrie |
| Programming Language | Python |
| Database | SQLite |
| Web Framework | Flask |
| Cloud Storage | Amazon S3 |
| Integrity Algorithm | SHA-256 |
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

### 6.2 Cloud Environment

The cloud infrastructure will include:

- An AWS account.
- An Ubuntu Server EC2 instance.
- Cowrie Honeypot.
- Appropriate network security configurations.
- An Amazon S3 bucket for evidence storage.

The initial EC2 instance size will be selected according to resource availability and observed workload.

## 7. Constraints and Limitations

The initial implementation will operate under the following constraints:

- The project will use Cowrie Shell Mode.
- The system will focus on SSH and Telnet interactions.
- Analysis will be based on information recorded by the Honeypot.
- SQLite will be used for structured forensic records.
- Amazon S3 will be used for evidence storage.
- The system will not execute real malware.
- The system will not attempt to identify the real-world identity of attackers.
- Advanced machine-learning detection and large-scale SIEM integration are outside the initial scope.

## 8. Acceptance Criteria

The system will be considered functionally successful when:

1. Cowrie is successfully deployed and captures test interactions.
2. Honeypot events are collected and processed by the Python Forensics Engine.
3. Parsed events are stored correctly in SQLite.
4. SHA-256 hashes are calculated and integrity verification works.
5. Attack timelines can be reconstructed from collected events.
6. Relevant IOCs can be extracted from recorded activities.
7. Investigation information is accessible through the Flask dashboard.
8. Digital evidence can be stored and retrieved from Amazon S3.
9. Structured PDF investigation reports can be generated.

## 9. Conclusion

This requirements document establishes the functional capabilities, quality attributes, technical environment, and limitations of the proposed system.

These requirements will serve as a reference throughout the development and testing phases to ensure that the final implementation meets the project's objectives.
