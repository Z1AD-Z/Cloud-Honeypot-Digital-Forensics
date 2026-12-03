
# Cloud-Integrated Honeypot and Digital Forensics System

## Overview

The **Cloud-Integrated Honeypot and Digital Forensics System** is a cybersecurity project focused on capturing, collecting, preserving, and analyzing suspicious activities targeting exposed network services.

The platform uses **Cowrie**, a medium-interaction SSH and Telnet honeypot, deployed within an AWS cloud environment to record attacker interactions and generate security events.

A Python-based Digital Forensics Engine processes the collected data, verifies evidence integrity, reconstructs attack timelines, and extracts Indicators of Compromise (IOCs).

Investigation results are presented through a centralized web dashboard, while collected evidence is stored using Amazon S3.

## Project Objectives

The main objectives are to:

- Deploy a cloud-based Honeypot infrastructure using AWS EC2.
- Capture suspicious SSH and Telnet interactions using Cowrie.
- Collect and process honeypot logs and session recordings.
- Develop a Python-based Digital Forensics Engine.
- Preserve digital evidence and verify its integrity using SHA-256.
- Reconstruct chronological attack timelines.
- Extract relevant Indicators of Compromise (IOCs).
- Store forensic evidence using Amazon S3.
- Develop a web-based investigation dashboard using Flask.
- Generate structured digital forensic investigation reports.

## System Architecture

The planned system consists of the following components:

1. **Cloud Infrastructure:** AWS EC2 hosting the Honeypot environment.
2. **Honeypot:** Cowrie capturing suspicious SSH and Telnet interactions.
3. **Evidence Collection:** Collection of JSON logs, TTY recordings, and captured files.
4. **Digital Forensics Engine:** Python modules responsible for evidence processing and analysis.
5. **Database:** SQLite for storing structured forensic records.
6. **Integrity Verification:** SHA-256 hashing for evidence integrity checks.
7. **Attack Timeline:** Reconstruction of chronological attacker activities.
8. **IOC Extraction:** Identification of relevant indicators from recorded interactions.
9. **Web Dashboard:** Flask-based interface for investigation and visualization.
10. **Cloud Storage:** Amazon S3 for storing forensic evidence and investigation reports.

## Technologies

| Category | Technology |
|---|---|
| Cloud Infrastructure | AWS EC2 |
| Operating System | Ubuntu Server |
| Honeypot | Cowrie |
| Programming Language | Python |
| Database | SQLite |
| Web Framework | Flask |
| Cloud Storage | Amazon S3 |
| Integrity Verification | SHA-256 |
| Version Control | Git and GitHub |

## Repository Structure

```text
Cloud-Honeypot-Digital-Forensics/
│
├── README.md
├── .gitignore
├── LICENSE
│
├── docs/
│   └── diagrams/
│
├── honeypot/
│
├── forensics-engine/
│   ├── collector/
│   ├── parser/
│   ├── normalizer/
│   ├── integrity/
│   ├── timeline/
│   └── ioc/
│
├── database/
├── dashboard/
├── reports/
├── tests/
└── screenshots/
```

## Project Status

**Current Phase:** Planning and Requirements Analysis

The project is currently in its initial development phase. Infrastructure deployment, Honeypot configuration, forensic processing, and dashboard implementation will be carried out progressively.

## Security and Ethical Considerations

This project is intended for educational and defensive cybersecurity research.

All testing activities will be conducted in controlled and authorized environments. The Honeypot infrastructure will be isolated and configured with appropriate security restrictions.

Collected evidence will be handled with integrity verification and controlled access.

## Author

**Z1AD-Z**

GitHub: [https://github.com/Z1AD-Z](https://github.com/Z1AD-Z)

---

*This project is developed as part of a Final-Year Project (PFE) in Systems and Network Infrastructure.*

