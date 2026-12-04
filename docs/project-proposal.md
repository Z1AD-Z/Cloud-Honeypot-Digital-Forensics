
# Project Proposal

## Project Title

**Design and Implementation of a Cloud-Integrated Honeypot and Digital Forensics System**

## 1. Introduction

Cybersecurity threats targeting Internet-facing systems continue to increase. Servers and network services are regularly exposed to suspicious activities, including automated scanning, brute-force authentication attempts, and unauthorized access attempts.

Security logs and recorded system interactions provide valuable information about these activities. However, collecting, organizing, preserving, and analyzing this information manually can be time-consuming and may make it difficult to reconstruct the sequence of recorded events.

This project proposes the design and implementation of a cloud-integrated Honeypot and Digital Forensics System capable of capturing suspicious network interactions, collecting digital evidence, preserving its integrity, performing automated forensic analysis, and presenting investigation results through a centralized web dashboard.

The proposed solution will combine cloud infrastructure, Honeypot technology, Python-based forensic processing, structured data storage, and a web-based investigation interface.

## 2. Problem Statement

How can a cloud-integrated Honeypot and Digital Forensics System be designed and implemented to capture suspicious network interactions, collect and preserve digital evidence, automate forensic analysis, reconstruct recorded attack activities, and facilitate the investigation of cybersecurity incidents?

## 3. General Objective

The main objective of this project is to design and implement a cloud-integrated cybersecurity platform capable of capturing suspicious SSH and Telnet interactions through a Honeypot, collecting and preserving digital evidence, performing automated forensic analysis, reconstructing chronological timelines of recorded activities, extracting relevant Indicators of Compromise (IOCs), and presenting investigation results through a centralized web dashboard.

## 4. Specific Objectives

The project aims to achieve the following objectives:

- Design and deploy a cloud infrastructure using Amazon Web Services (AWS).
- Install and configure Cowrie Honeypot in Shell Mode to capture suspicious SSH and Telnet interactions.
- Collect Honeypot event logs, session recordings, and supported captured files.
- Develop a Python-based Digital Forensics Engine.
- Parse, normalize, and process collected security events.
- Design and implement an SQLite database for storing structured forensic records.
- Implement SHA-256 hashing to calculate and verify digital evidence integrity.
- Reconstruct chronological timelines based on recorded Honeypot events.
- Extract relevant Indicators of Compromise (IOCs) from available evidence.
- Develop a web-based investigation dashboard using Flask.
- Integrate Amazon S3 for private digital evidence storage.
- Generate structured forensic investigation reports in PDF format.
- Implement automated tests to validate the functionality and reliability of the system.
- Document the system architecture, implementation, security configurations, and testing results.

## 5. Project Scope

### 5.1. Included Features

The initial implementation will cover the following features:

- AWS EC2 cloud infrastructure.
- Ubuntu Server environment.
- Cowrie Honeypot in Shell Mode.
- SSH and Telnet interaction monitoring.
- JSON event logs and TTY session recordings.
- Management of supported captured files.
- Python-based Digital Forensics Engine.
- Evidence collection and processing.
- JSON event parsing and normalization.
- SQLite database integration.
- SHA-256 digital evidence integrity verification.
- Chronological attack timeline reconstruction.
- IOC extraction.
- Flask-based web investigation dashboard.
- Amazon S3 private evidence storage.
- PDF forensic investigation reports.
- Automated testing and system validation.

### 5.2. Excluded Features

The following features are outside the scope of the initial implementation:

- Cowrie Proxy Mode.
- Cowrie LLM Mode.
- Execution of captured malware or suspicious files.
- Automated attacker identity attribution.
- Large-scale Security Information and Event Management (SIEM) integration.
- Machine-learning-based threat detection and classification.
- Full network packet capture and analysis.

These features may be considered as future improvements if the core system is completed successfully.

### 5.3. Initial Deployment Architecture

The proposed system will use a distributed deployment approach in which the Honeypot environment and the main investigation application operate in separate environments.

The initial deployment is planned as follows:

| Component | Deployment Environment | Responsibility |
|---|---|---|
| Cowrie Honeypot | AWS EC2 | Capture and record suspicious SSH and Telnet interactions |
| Collector | AWS EC2 | Collect recorded Honeypot evidence |
| Collection-side Integrity Processing | AWS EC2 | Calculate SHA-256 hashes of collected evidence before transfer |
| Main Digital Forensics Engine | Local Workstation | Process, normalize, and analyze collected evidence |
| SQLite Database | Local Workstation | Store structured forensic records and investigation metadata |
| Flask Dashboard | Local Workstation | Display investigation results and provide access to forensic information |
| Amazon S3 | AWS Cloud | Store collected digital evidence privately |

This deployment arrangement is the initial implementation plan. Communication and evidence-transfer mechanisms between the cloud infrastructure and the local investigation environment will be defined and validated during the design and implementation phases.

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
| PDF Report Generation | ReportLab |
| Automated Testing | pytest |
| Version Control | Git and GitHub |
| Forensic References | NIST SP 800-86 and RFC 3227 |

## 7. Digital Evidence Processing Workflow

The system will follow a structured workflow to collect, preserve, process, analyze, and present digital evidence.

The main stages are:

1. **Capture:** Cowrie records suspicious interactions and supported session information.
2. **Collection:** The Collector retrieves the available Honeypot logs, session recordings, and supported captured files.
3. **Integrity Preservation:** SHA-256 hashes are calculated for collected evidence files, and the corresponding integrity information is recorded.
4. **Evidence Storage:** Collected evidence is transferred to private Amazon S3 storage.
5. **Processing:** The Parser extracts relevant information from recorded event logs, while the Normalizer converts the extracted information into a consistent internal format.
6. **Database Storage:** Structured forensic records and relevant metadata are stored in SQLite.
7. **Analysis:** The Timeline module organizes recorded events chronologically, while the IOC module extracts relevant indicators from available evidence.
8. **Visualization:** The Flask dashboard presents investigation results and relevant forensic information.
9. **Reporting:** Structured PDF reports are generated to document investigation findings.

The SHA-256 integrity mechanism will be used to detect changes by comparing calculated hashes with previously recorded values. Hash verification alone does not establish the authenticity or completeness of digital evidence.

The analysis will remain limited to information recorded and collected by the Honeypot.

## 8. Expected Results and Deliverables

At the end of the project, the expected deliverables are:

1. A deployed and secured cloud-based Honeypot environment.
2. A configured Cowrie Honeypot capturing suspicious SSH and Telnet interactions.
3. A functioning evidence collection mechanism.
4. A Python-based Digital Forensics Engine.
5. A JSON event parsing and normalization mechanism.
6. A structured SQLite forensic database.
7. A digital evidence integrity verification module using SHA-256.
8. An attack timeline reconstruction module.
9. An IOC extraction module.
10. A Flask-based investigation dashboard.
11. An Amazon S3 private evidence storage integration.
12. Automated PDF forensic investigation reports.
13. Automated testing and validation results.
14. Technical documentation and a final PFE report.
15. A demonstration scenario presenting the complete system workflow.

## 9. Security and Ethical Considerations

This project is intended for educational and defensive cybersecurity research.

All testing activities will be conducted in controlled and authorized environments. The Honeypot infrastructure will be isolated from personal and internal networks and configured with appropriate security restrictions.

Cowrie will operate under a dedicated non-root account. Administrative access to the cloud infrastructure will be restricted to authorized users and appropriately secured.

Amazon S3 will be configured as private evidence storage, with access controlled through appropriate AWS security mechanisms and permissions.

Collected digital evidence will be preserved using SHA-256 hashing mechanisms to detect unauthorized modifications. Integrity information will be recorded to support subsequent verification.

Captured files and suspicious artifacts will be treated as untrusted data and will never be executed as part of the project.

The system will analyze interactions recorded by the Honeypot and will not attempt to identify the real-world identity of attackers. Investigation findings will be limited to the information available in the collected evidence.

## 10. Conclusion

This project aims to provide a practical solution combining Cloud Computing, Honeypot technology, Python development, and Digital Forensics.

By integrating these technologies, the proposed system will facilitate the collection, preservation, and analysis of suspicious network activities while providing investigators with structured evidence, chronological attack timelines, IOC information, and forensic investigation reports.

The project will also provide an opportunity to apply and develop practical skills in systems administration, networking, cloud infrastructure, cybersecurity, Python programming, and digital forensic investigation.
