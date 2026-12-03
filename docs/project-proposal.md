# Project Proposal

## Project Title

**Design and Implementation of a Cloud-Integrated Honeypot and Digital Forensics System**

## 1. Introduction

Cybersecurity threats targeting Internet-facing systems continue to increase. Servers and network services are regularly exposed to suspicious activities, including automated scanning, brute-force authentication attempts, and unauthorized access attempts.

Security logs provide valuable information about these activities. However, collecting, organizing, preserving, and analyzing this information manually can be time-consuming.

This project proposes the design and implementation of a cloud-integrated Honeypot and Digital Forensics System capable of capturing suspicious interactions, collecting digital evidence, performing automated forensic analysis, and presenting investigation results through a centralized web dashboard.

## 2. Problem Statement

How can a cloud-integrated Honeypot and Digital Forensics System be designed and implemented to capture suspicious network interactions, preserve digital evidence, automate forensic analysis, and facilitate the investigation of cybersecurity incidents?

## 3. General Objective

The main objective of this project is to design and implement a cloud-integrated cybersecurity platform capable of capturing suspicious SSH and Telnet interactions through a Honeypot, collecting and preserving digital evidence, performing automated forensic analysis, reconstructing attack timelines, extracting Indicators of Compromise (IOCs), and presenting investigation results through a centralized web dashboard.

## 4. Specific Objectives

The project aims to achieve the following objectives:

- Deploy a cloud infrastructure using Amazon Web Services (AWS).
- Install and configure Cowrie Honeypot to capture suspicious SSH and Telnet interactions.
- Collect Honeypot logs, session recordings, and captured files.
- Develop a Python-based Digital Forensics Engine.
- Parse, normalize, and process collected security events.
- Design an SQLite database for storing structured forensic records.
- Implement SHA-256 hashing to verify digital evidence integrity.
- Reconstruct chronological timelines of recorded attacker activities.
- Extract relevant Indicators of Compromise (IOCs).
- Develop a web-based investigation dashboard using Flask.
- Integrate Amazon S3 for digital evidence storage.
- Generate structured forensic investigation reports in PDF format.

## 5. Project Scope

### 5.1 Included Features

The initial implementation will cover:

- AWS EC2 cloud infrastructure.
- Ubuntu Server environment.
- Cowrie Honeypot in Shell Mode.
- SSH and Telnet interaction monitoring.
- JSON logs and TTY session recordings.
- Captured file management.
- Python-based Digital Forensics Engine.
- SQLite database integration.
- SHA-256 evidence integrity verification.
- Attack timeline reconstruction.
- IOC extraction.
- Flask web dashboard.
- Amazon S3 evidence storage.
- PDF forensic investigation reports.

### 5.2 Excluded Features

The following features are outside the scope of the initial implementation:

- Cowrie Proxy Mode.
- Cowrie LLM Mode.
- Real malware execution.
- Automated attacker identity attribution.
- Large-scale SIEM integration.
- Machine-learning-based threat detection.

These features may be considered as future improvements if the core system is completed successfully.

## 6. Proposed Technologies

| Category | Technology |
|---|---|
| Cloud Infrastructure | Amazon Web Services (AWS) |
| Cloud Computing | Amazon EC2 |
| Operating System | Ubuntu Server |
| Honeypot | Cowrie |
| Programming Language | Python |
| Database | SQLite |
| Web Framework | Flask |
| Cloud Storage | Amazon S3 |
| Integrity Verification | SHA-256 |
| Version Control | Git and GitHub |

## 7. Expected Results and Deliverables

At the end of the project, the expected deliverables are:

1. A deployed cloud-based Honeypot environment.
2. A configured Cowrie Honeypot capturing suspicious interactions.
3. A Python-based Digital Forensics Engine.
4. A structured SQLite forensic database.
5. A digital evidence integrity verification module.
6. An attack timeline reconstruction module.
7. An IOC extraction module.
8. A Flask-based investigation dashboard.
9. An Amazon S3 evidence storage integration.
10. Automated PDF forensic investigation reports.
11. Technical documentation and a final PFE report.

## 8. Security and Ethical Considerations

This project is intended for educational and defensive cybersecurity research.

All testing activities will be conducted in controlled and authorized environments. The Honeypot infrastructure will be isolated and configured with appropriate security restrictions.

Collected digital evidence will be preserved and handled using integrity verification mechanisms. Access to cloud resources and stored evidence will be restricted through appropriate security configurations.

The system will analyze interactions recorded by the Honeypot and will not attempt to identify the real-world identity of attackers.

## 9. Conclusion

This project aims to provide a practical solution combining Cloud Computing, Honeypot technology, Python development, and Digital Forensics.

By integrating these technologies, the proposed system will facilitate the collection, preservation, and analysis of suspicious network activities while providing investigators with structured evidence, attack timelines, IOC information, and investigation reports.

The project will also provide an opportunity to apply and develop practical skills in systems administration, networking, cloud infrastructure, cybersecurity, and digital forensic investigation.