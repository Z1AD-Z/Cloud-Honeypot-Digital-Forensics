# System Architecture
 
## 1. Introduction
 
This document describes the proposed architecture of the Cloud-Integrated Honeypot and Digital Forensics System.
 
The architecture defines the main system components, their responsibilities, and the interactions between the Honeypot infrastructure, evidence acquisition services, digital forensic processing modules, storage services, and investigator interface.
 
The platform combines cloud infrastructure, Cowrie Honeypot technology, automated evidence collection, Python-based forensic processing, structured data storage, and cloud evidence archiving.
 
The main objective is to establish a modular system capable of capturing suspicious network interactions, preserving the resulting digital evidence, processing collected artifacts, reconstructing attack activity, and presenting investigation results through a centralized web application.
 
The system is deployed in two separate environments: a **cloud acquisition environment** on AWS, where evidence is generated, hashed and archived, and a **local investigation workstation**, where evidence is downloaded, verified, examined and analyzed.
 
This document describes the intended architecture. The infrastructure and software components will be implemented and validated progressively during the project.
 
## 2. Architecture Overview
 
The proposed system follows a modular architecture composed of five main layers:
 
1. **Cloud Infrastructure Layer**
2. **Honeypot Layer**
3. **Digital Evidence Acquisition and Processing Layer**
4. **Data Storage Layer**
5. **Application and Presentation Layer**
 
Each layer has a specific responsibility and communicates with the other components to support the complete forensic investigation workflow.
 
The architecture also incorporates cross-cutting security and evidence-integrity controls to protect collected information throughout its lifecycle.
 
### 2.1 Architectural Principles
 
The system is designed around the following principles:
 
- **Modularity:** Each component performs a clearly defined function.
- **Separation of Concerns:** Evidence acquisition, processing, storage, analysis, and presentation are handled by separate components.
- **Evidence Preservation:** Original acquired evidence is kept separate from the working copies used for analysis.
- **Integrity Verification:** SHA-256 hashing is used to detect changes to collected evidence.
- **Controlled Access:** Access to the Honeypot infrastructure, cloud resources, and preserved evidence is restricted.
- **Traceability:** Evidence collection, transfer, verification, and access activities are documented.
- **Maintainability:** Individual modules can be developed, tested, and improved independently.
 
### 2.2 Deployment Environments and Trust Boundary
 
The components are distributed across two environments.
 
| Environment | Components | Role |
| ----------- | ---------- | ---- |
| **AWS cloud (acquisition environment)** | Amazon EC2 (Ubuntu Server 24.04 LTS), Cowrie, Collector, Amazon S3 | Generate, hash, and archive evidence |
| **Local investigation workstation** | Integrity Module (verification), Parser, Normalizer, Timeline Module, IOC Extraction Module, SQLite, Flask dashboard, ReportLab, pytest | Verify, examine, analyze, and report |
 
The Honeypot host is exposed to hostile activity and must be treated as untrusted. For this reason:
 
- Evidence leaves the EC2 instance promptly, after being hashed and uploaded to private S3 storage.
- Forensic examination and analysis are not performed on the EC2 instance.
- Evidence downloaded to the workstation is verified against the manifest before it is examined.
 
The Collector hashes evidence on the EC2 instance. This hash establishes a reference value at the time of collection. It cannot prove that the data was unmodified before the Collector acquired it.
 
The Python package `forensics_engine.integrity` provides the hashing, manifest, and verification functions. The Collector uses them on EC2 to hash evidence and generate the manifest, and the workstation uses them to verify downloaded evidence.
 
## 3. System Components
 
### 3.1 Cloud Infrastructure Layer
 
**Technology:** Amazon Web Services (AWS)
 
This layer provides the cloud environment in which the Honeypot operates.
 
The initial deployment is planned around an Amazon EC2 instance running Ubuntu Server 24.04 LTS.
 
**Main component:**
 
- **Amazon EC2:** Provides the virtual computing environment hosting Cowrie and the Collector.
 
**Responsibilities:**
 
- Provide the computing environment for the Honeypot.
- Maintain the required network connectivity.
- Apply network access restrictions through AWS Security Groups.
- Support controlled remote administration.
- Provide access to the required AWS services through appropriately restricted IAM permissions.
- Isolate Honeypot services from sensitive internal resources.
 
Administrative access must remain separate from attacker-facing SSH and Telnet services.
 
### 3.2 Honeypot Layer
 
**Technology:** Cowrie
 
Cowrie is a medium-interaction SSH and Telnet Honeypot designed to record suspicious interactions with simulated services.
 
It provides a controlled environment in which remote users can interact with a simulated shell without receiving direct access to the underlying host operating system.
 
**Responsibilities:**
 
- Simulate a Linux shell environment.
- Capture authentication attempts.
- Record commands entered during sessions.
- Generate structured JSON audit events.
- Record interactive TTY session activity.
- Store files transferred from attackers through supported interactions.
- Provide session information for subsequent forensic investigation.
 
The main evidence sources generated by Cowrie include:
 
| Evidence Type          | Description                                                     | Expected Location            |
| ---------------------- | --------------------------------------------------------------- | ---------------------------- |
| JSON Audit Logs        | Structured events describing Honeypot activity                  | `var/log/cowrie/cowrie.json` |
| TTY Session Recordings | Recorded interactive session activity                           | `var/lib/cowrie/tty/`        |
| Captured Files         | Files transferred from attackers through supported interactions | `var/lib/cowrie/downloads/`  |
 
These artifacts provide the primary data sources for the Digital Forensics Engine.
 
### 3.3 Digital Evidence Acquisition and Processing Layer
 
**Technology:** Python
 
This layer contains the Python-based Digital Forensics Engine.
 
Its responsibility is to acquire evidence from Cowrie, preserve its integrity, extract relevant information, normalize collected events, and perform forensic analysis.
 
The layer spans both environments. The Collector runs on the EC2 instance next to Cowrie. The Integrity Module (verification), Parser, Normalizer, Timeline Module, and IOC Extraction Module run on the local investigation workstation.
 
#### 3.3.1 Collector Module
 
**Environment:** AWS EC2
 
The Collector is responsible for acquiring evidence generated by Cowrie, hashing it, and archiving it in Amazon S3.
 
**Responsibilities:**
 
- Identify the available Cowrie evidence sources.
- Collect JSON audit logs.
- Retrieve TTY session recordings.
- Collect captured files.
- Associate acquired artifacts with their source and collection context.
- Record collection timestamps and relevant metadata.
- Calculate SHA-256 hashes immediately after acquisition, using the shared integrity functions.
- Generate a hash manifest before any transfer.
- Upload the original evidence and the manifest to Amazon S3.
 
The Collector must use a consistent acquisition method for files that may still be actively written, such as Cowrie's current JSON log.
 
Collection boundaries and timestamps must be documented so that the acquired dataset can be identified and reproduced.
 
The Collector must not modify the acquired evidence during subsequent processing.
 
#### 3.3.2 Integrity Module
 
**Environment:** shared code; verification runs on the local investigation workstation
 
**Technology:** SHA-256
 
The Integrity Module is responsible for calculating and verifying evidence hashes. Its functions are used in two places:
 
- **On EC2 (through the Collector):** calculate the initial SHA-256 hashes and generate the hash manifest before transfer.
- **On the workstation:** recalculate the hashes of the downloaded evidence and compare them with the manifest before examination.
 
**Responsibilities:**
 
- Calculate SHA-256 hashes of evidence files.
- Generate a hash manifest containing the associated evidence metadata.
- Record evidence identifiers, filenames, file sizes, collection timestamps, and hash values.
- Verify evidence integrity after transfer from cloud storage (transfer verification).
- Verify evidence integrity before forensic examination.
- Record verification results and relevant evidence-handling operations.
 
The integrity process follows this sequence:
 
1. The Collector acquires the evidence on EC2.
2. The Collector calculates the SHA-256 hash of each file and generates the hash manifest.
3. The original evidence and the manifest are uploaded to Amazon S3.
4. An authorized download retrieves the evidence and the manifest to the investigation workstation.
5. The Integrity Module recalculates the hashes and compares them with the manifest.
6. The result of each comparison (match, mismatch, or missing) is recorded in SQLite.
7. Only verified evidence is used to prepare controlled working copies for forensic examination. Files that fail verification are flagged and excluded.
 
The preserved evidence master must not be modified by the parsing or analysis modules.
 
SHA-256 verification helps detect changes to evidence after acquisition. It does not, by itself, prove the authenticity of the original source or replace proper evidence-handling documentation.
 
The hash manifest is stored together with the evidence, so it needs its own protection. The planned controls are private S3 storage, restricted IAM permissions, S3 Versioning, and Object Lock where it is configured. Signing the manifest is a possible future improvement.
 
#### 3.3.3 Parser Module
 
**Environment:** local investigation workstation
 
The Parser is responsible for extracting relevant information from the verified evidence working copies.
 
**Responsibilities:**
 
- Read and parse Cowrie JSON event records.
- Extract relevant event attributes.
- Associate events with their corresponding Honeypot sessions when identifiers are available.
- Handle malformed or incomplete JSON records.
- Identify references to associated TTY recordings and captured files.
- Support format-specific examination of collected artifacts where required.
 
JSON event records, TTY recordings, and captured files must be handled according to their respective formats. TTY recordings and captured files are not treated as JSON event records.
 
Captured files are examined as data and must never be executed.
 
The Parser prepares the extracted information for normalization.
 
#### 3.3.4 Normalizer Module
 
**Environment:** local investigation workstation
 
The Normalizer converts extracted event information into a consistent data structure.
 
**Responsibilities:**
 
- Standardize event attributes.
- Normalize timestamps to UTC while retaining original timestamp information where available.
- Standardize relevant IP addresses, session identifiers, and event types.
- Handle missing or optional event attributes.
- Prepare records for structured database storage.
- Maintain associations between normalized events and their source evidence.
 
The normalized records are stored in SQLite and also feed the Timeline Module and the IOC Extraction Module, which operate as two independent, parallel analysis branches.
 
#### 3.3.5 Timeline Module
 
**Environment:** local investigation workstation
 
The Timeline Module reconstructs chronological Honeypot activity.
 
**Responsibilities:**
 
- Organize normalized events chronologically.
- Associate related events with their corresponding sessions.
- Identify the sequence of recorded authentication attempts and commands.
- Reconstruct recorded attacker interactions.
- Highlight gaps, incomplete records, and timestamp inconsistencies where identifiable.
 
The resulting timelines help investigators understand the chronological progression of suspicious activity.
 
#### 3.3.6 IOC Extraction Module
 
**Environment:** local investigation workstation
 
The IOC Extraction Module identifies potentially relevant Indicators of Compromise (IOCs) from the processed information.
 
**Responsibilities:**
 
- Extract recorded source IP addresses.
- Identify suspicious domains and URLs when available.
- Extract file hashes.
- Identify relevant filenames and file-related indicators.
- Associate extracted indicators with their corresponding events or sessions.
- Store extracted indicators for subsequent investigation.
 
Extracted indicators are candidates for investigation and should not automatically be considered confirmed malicious activity.
 
The Timeline Module and the IOC Extraction Module do not depend on each other.
 
### 3.4 Data Storage Layer
 
This layer stores structured forensic records, preserved evidence, and generated investigation reports.
 
The architecture uses two separate storage technologies in two different environments: Amazon S3 in the cloud for original evidence, and SQLite on the investigation workstation for structured records.
 
#### 3.4.1 SQLite Database
 
**Technology:** SQLite
**Environment:** local investigation workstation
 
SQLite is intended to store structured information generated and used by the Digital Forensics Engine.
 
**Information stored includes:**
 
- Normalized Honeypot events.
- Session information.
- Reconstructed attack timelines.
- Extracted Indicators of Compromise.
- Evidence identifiers and metadata.
- SHA-256 hash values.
- Evidence verification results.
- Evidence-handling and transfer records (chain of custody).
- Investigation information.
- Generated report metadata.
 
The initial schema is defined in `database/schema.sql`. It contains the tables `evidence_files`, `verification_results`, `sessions`, `events`, `iocs`, and `custody_log`, and a `timeline` view.
 
The database provides the structured information required by the investigator dashboard and reporting functionality.
 
SQLite stores derived data that can be rebuilt from the original evidence. It never replaces the original evidence stored in S3.
 
#### 3.4.2 Amazon S3
 
**Technology:** Amazon Simple Storage Service (Amazon S3)
**Environment:** AWS
 
Amazon S3 is intended to provide private cloud storage for preserved evidence and generated investigation reports.
 
**Information stored includes:**
 
- Original acquired Cowrie JSON audit logs.
- Original acquired TTY session recordings.
- Original captured files.
- Evidence hash manifests.
- Generated PDF investigation reports.
 
The S3 bucket must remain private and use restricted access permissions.
 
The proposed storage configuration includes:
 
- S3 Versioning to maintain object versions.
- Server-side encryption to protect stored evidence.
- Restricted IAM permissions for evidence access.
- S3 Object Lock for evidence objects. This is planned and will be evaluated during implementation. The retention mode and retention period have not yet been decided.
 
S3 Object Lock requires Versioning to be enabled. Appropriate retention periods or legal holds must also be configured when this protection is used. A strict retention mode cannot be undone before the retention period ends, so its configuration must be chosen carefully for a laboratory environment.
 
Original evidence stored in Amazon S3 must remain separate from the structured records stored in SQLite.
 
### 3.5 Application and Presentation Layer
 
**Environment:** local investigation workstation
 
This layer provides the interface through which an investigator can access and examine forensic information.
 
#### 3.5.1 Web Dashboard
 
**Technology:** Flask
 
The Flask web application provides a centralized investigator interface.
 
**Main functionalities:**
 
- Display collected Honeypot events.
- View session information.
- Explore reconstructed attack timelines.
- Examine extracted Indicators of Compromise.
- Review evidence metadata and integrity verification results.
- Access investigation records.
- Retrieve preserved evidence through controlled backend operations.
- Initiate PDF investigation report generation.
 
Access to evidence stored in S3 must be handled through authorized application-side operations. The dashboard must not expose the private S3 bucket or unrestricted storage credentials to the browser.
 
#### 3.5.2 PDF Report Generation
 
**Technology:** ReportLab
 
ReportLab is intended to generate structured PDF forensic investigation reports.
 
**Report contents may include:**
 
- Investigation identification and scope.
- Honeypot event summaries.
- Relevant session information.
- Reconstructed attack timelines.
- Extracted Indicators of Compromise.
- Evidence metadata.
- SHA-256 hash information.
- Evidence integrity verification results.
- Investigation findings.
 
Generated reports will be archived in Amazon S3 and associated with their corresponding investigation records in SQLite.
 
### 3.6 Project Validation
 
**Technology:** pytest
 
Automated tests are intended to validate the reliability of the implemented components.
 
**Testing objectives include:**
 
- Evidence collection functionality.
- SHA-256 hash calculation, manifest generation, and verification.
- JSON parsing.
- Event normalization.
- Timeline reconstruction.
- IOC extraction.
- Database operations.
- Dashboard functionality.
- PDF report generation.
 
Tests use sanitized sample Cowrie records stored in `tests/fixtures/`, so that they can run without a live Honeypot.
 
Project documentation and screenshots will provide supporting technical records of the configuration, implementation, and testing activities.
 
## 4. Data Flow
 
The proposed data flow follows the stages described below.
 
### 4.1 Honeypot Interaction and Evidence Generation (AWS EC2)
 
1. External users establish SSH or Telnet interactions with the Cowrie Honeypot.
2. Cowrie records authentication attempts, commands, session activity, and supported file transfers.
3. Cowrie generates JSON audit logs, TTY session recordings, and captured files.
 
### 4.2 Evidence Acquisition, Hashing, and Archiving (AWS EC2 to Amazon S3)
 
4. The Collector identifies and acquires the relevant Cowrie evidence.
5. Collection metadata and evidence identifiers are recorded.
6. The Collector calculates SHA-256 hashes for the acquired evidence.
7. A hash manifest is generated to associate the evidence files with their recorded metadata and hash values.
8. The original evidence and the hash manifest are uploaded to private Amazon S3 storage.
 
### 4.3 Download and Integrity Verification (local investigation workstation)
 
9. An authorized download retrieves the evidence and the manifest from Amazon S3.
10. The Integrity Module recalculates the SHA-256 hashes and compares them with the manifest.
11. Verification results are stored in SQLite.
12. Controlled working copies are prepared from the verified evidence. The preserved evidence master remains unchanged.
 
### 4.4 Forensic Examination and Processing
 
13. The Parser examines the working copies and extracts relevant information from Cowrie JSON records and associated artifacts.
14. The Normalizer converts extracted event information into a consistent structure.
15. Normalized event records are stored in the SQLite database.
 
### 4.5 Forensic Analysis
 
16. The Timeline Module and the IOC Extraction Module process the normalized events as two parallel branches.
17. The Timeline Module reconstructs chronological Honeypot activity.
18. The IOC Extraction Module identifies potentially relevant indicators.
19. Timeline results, extracted indicators, and associated analysis information are stored in SQLite.
 
### 4.6 Investigation and Reporting
 
20. The Flask dashboard retrieves structured forensic information from SQLite.
21. Authorized evidence retrieval operations allow investigators to access preserved artifacts from Amazon S3.
22. ReportLab generates PDF investigation reports using the available forensic records.
23. Generated reports are archived in Amazon S3 and associated with their investigation records.
 
Throughout these stages, relevant evidence collection, hashing, transfer, verification, access, and processing activities must be documented to support evidence traceability.
 
## 5. Logical Architecture Diagram
 
The following diagram represents the proposed system architecture, including the AWS acquisition environment and the local investigation workstation.
 
![Cloud-Integrated Honeypot and Digital Forensics System Architecture](resources/system-architecture.svg)
 
The editable Mermaid source is maintained separately:
 
[System Architecture Diagram](diagrams/system-architecture.md)
 
The Mermaid source and exported SVG should be kept synchronized whenever the architecture is modified. The data flow is described in [Data Flow Diagram](diagrams/data-flow.md).
 
## 6. Component Interaction
 
The main component interactions are summarized below.
 
| Source Component | Destination Component | Purpose |
| ---------------- | --------------------- | ------- |
| External Network Activity | Cowrie | Generate recorded Honeypot interactions |
| Administrative Access (restricted SSH and IAM) | Amazon EC2 | Controlled administration of the Honeypot host |
| Cowrie | Collector | Provide generated evidence artifacts (on EC2) |
| Collector | Amazon S3 | Upload original evidence and hash manifest, after SHA-256 hashing |
| Amazon S3 | Integrity Module | Authorized download of evidence and manifest for verification |
| Integrity Module | Parser | Provide verified, controlled working copies |
| Integrity Module | SQLite | Store evidence metadata and verification results |
| Parser | Normalizer | Transfer extracted event information |
| Normalizer | SQLite | Store normalized event records |
| Normalizer | Timeline Module | Provide normalized events (parallel branch) |
| Normalizer | IOC Extraction Module | Provide normalized events (parallel branch) |
| Timeline Module | SQLite | Store reconstructed timelines |
| IOC Extraction Module | SQLite | Store extracted indicators |
| SQLite | Flask Dashboard | Provide structured investigation information |
| Amazon S3 | Flask Backend | Authorized evidence retrieval |
| Flask Dashboard | ReportLab | Initiate PDF investigation report generation |
| ReportLab | Amazon S3 | Archive generated PDF reports |
| pytest | Forensics Engine | Validate implemented functionality |
 
## 7. Forensic Standards and Methodology
 
The proposed architecture takes guidance from the following digital forensic references:
 
- NIST Special Publication 800-86.
- RFC 3227: Guidelines for Evidence Collection and Archiving.
 
These references provide guidance for designing the evidence collection, examination, analysis, preservation, and reporting processes.
 
### 7.1 NIST SP 800-86
 
**Reference:** Guide to Integrating Forensic Techniques into Incident Response.
 
NIST SP 800-86 describes a four-phase digital forensic process:
 
1. **Collection:** Identifying, acquiring, labeling, and preserving relevant data.
2. **Examination:** Processing collected data and extracting relevant information while preserving its integrity.
3. **Analysis:** Interpreting examination results to derive useful information.
4. **Reporting:** Documenting findings, methods, and investigation results.
 
The proposed project maps its components to these phases as follows:
 
| NIST Phase | Project Components | Main Activities |
| ---------- | ------------------ | --------------- |
| Collection | Honeypot, Collector (EC2), hashing and manifest, Amazon S3, Integrity Module (verification) | Acquire evidence, calculate hashes, archive it, and verify it after transfer |
| Examination | Parser and Normalizer | Extract and standardize relevant information |
| Analysis | Timeline and IOC Extraction Modules | Reconstruct activity and identify potentially relevant indicators |
| Reporting | Flask Dashboard and ReportLab | Present investigation results and generate PDF reports |
 
Infrastructure configuration, security controls, and tool preparation are considered project preparation activities. They are not presented as an additional phase in the four-phase NIST forensic process.
 
### 7.2 RFC 3227
 
**Reference:** Guidelines for Evidence Collection and Archiving.
 
RFC 3227 provides guidance on collecting and archiving evidence during security incidents.
 
Relevant principles include:
 
- Following an appropriate order of volatility when collecting evidence.
- Minimizing changes to the data during evidence acquisition.
- Recording collection procedures and timestamps.
- Documenting clock differences and using clear time references.
- Performing evidence collection before analysis.
- Maintaining evidence-handling and chain-of-custody records.
- Restricting access to archived evidence.
- Protecting collected evidence against unauthorized modification.
 
The project applies these principles to the collection and preservation of Cowrie-generated artifacts.
 
The implementation will document evidence identifiers, source information, collection timestamps, SHA-256 hashes, transfers, verification results, and relevant access or handling activities.
 
The project does not claim to perform a complete forensic acquisition of the EC2 instance's memory or disk. Its initial evidence scope focuses on Cowrie-generated logs, session recordings, and captured files.
 
### 7.3 Evidence Integrity and Chain of Custody
 
Evidence integrity is a central requirement of the proposed system.
 
The following measures are planned:
 
- Calculate SHA-256 hashes on EC2 immediately after evidence acquisition.
- Generate a hash manifest for the acquired files before transfer.
- Preserve acquired evidence separately from working copies.
- Recalculate and verify hashes after the download to the investigation workstation.
- Verify evidence integrity before examination.
- Record relevant evidence-handling operations in the chain-of-custody log.
- Restrict access to preserved evidence.
- Associate evidence artifacts with their corresponding investigation records.
 
Hash verification helps detect changes to acquired evidence. Proper collection procedures, documentation, access controls, and evidence-handling records are also necessary to support traceability.
 
These technical measures do not independently guarantee legal admissibility. Applicable legal and organizational requirements must be considered when handling evidence.
 
## 8. Security Considerations
 
The architecture must incorporate appropriate security controls to protect the Honeypot environment, forensic components, and collected evidence.
 
### 8.1 Infrastructure Security
 
- Restrict administrative SSH access to authorized source IP addresses.
- Apply restrictive AWS Security Group rules.
- Separate administrative access from attacker-facing Honeypot services.
- Use IAM roles and least-privilege permissions for AWS resource access. On EC2, use an instance role instead of stored access keys.
- Protect AWS credentials and application secrets.
- Restrict outbound network communication where appropriate to reduce the risk of abuse or unintended access to other systems.
 
### 8.2 Honeypot Security
 
- Run Cowrie under a dedicated non-root operating system user.
- Isolate the Honeypot from personal devices and sensitive internal networks.
- Avoid placing sensitive credentials or administrative files within the simulated environment.
- Monitor the Honeypot host and its services.
- Keep Cowrie and its dependencies maintained.
- Treat the Honeypot host as untrusted and ship evidence off the host promptly.
 
### 8.3 Evidence Security
 
- Keep Amazon S3 buckets private.
- Apply restrictive IAM permissions to evidence objects.
- Enable server-side encryption for stored evidence.
- Use secure connections for evidence transfers.
- Apply S3 Versioning and, where it is configured, Object Lock retention settings.
- Record evidence access and handling activities.
- Keep original evidence separate from processing copies.
- Never execute captured files.
 
### 8.4 Application Security
 
- Protect the Flask dashboard with authentication.
- Enforce authorization for investigation and evidence access.
- Use HTTPS when the application is accessed over a network.
- Protect sensitive application configuration values.
- Validate application inputs.
- Avoid exposing private S3 credentials or unrestricted storage access to users.
 
## 9. Deployment Considerations
 
The deployment uses AWS EC2 (Ubuntu Server 24.04 LTS) and Amazon S3 for the acquisition environment, and a local investigation workstation for processing and presentation.
 
| Component | Deployment Environment |
| --------- | ---------------------- |
| Ubuntu Server 24.04 LTS | AWS EC2 |
| Cowrie Honeypot | AWS EC2 |
| Collector, with SHA-256 hashing and manifest generation | AWS EC2 |
| Amazon S3 (private evidence storage) | AWS |
| Integrity Module (verification) | Local investigation workstation |
| Parser and Normalizer | Local investigation workstation |
| Timeline Module | Local investigation workstation |
| IOC Extraction Module | Local investigation workstation |
| SQLite Database | Local investigation workstation |
| Flask Dashboard | Local investigation workstation |
| ReportLab | Local investigation workstation |
| Automated Tests and documentation | Development workstation |
 
The implementation must ensure that evidence is hashed immediately after acquisition and before its transfer to cloud storage. Evidence downloaded to the workstation must be verified against the manifest before examination.
 
Remote access to the dashboard, if needed later, is outside the initial scope and would require authentication and HTTPS.
 
## 10. Future Improvements
 
After completing and validating the initial implementation, the architecture may be extended with additional capabilities, including:
 
- MITRE ATT&CK technique mapping.
- Threat intelligence integration.
- Automated investigation notifications.
- Advanced forensic analytics.
- Deployment of additional Honeypot instances.
- Wazuh integration.
- Advanced investigation visualization.
- Additional evidence sources and analysis modules.
- Signing of the hash manifest.
 
These improvements are optional extensions and are not mandatory requirements for the initial project version.
 
## 11. Conclusion
 
The proposed architecture provides a modular foundation for integrating cloud infrastructure, Honeypot technology, and digital forensic investigation capabilities.
 
By separating evidence acquisition, integrity verification, examination, analysis, storage, and presentation, and by placing them in a cloud acquisition environment and a local investigation workstation, the system establishes a structured workflow for handling Cowrie-generated digital evidence.
 
The combination of Python-based forensic processing, SHA-256 integrity verification, SQLite structured storage, Amazon S3 evidence archiving, and a Flask investigation dashboard provides the technical foundation for the planned implementation.
 
This architecture will serve as the technical reference for the development, testing, and validation phases of the project.
 
## 12. References
 
1. National Institute of Standards and Technology (NIST).
   *SP 800-86: Guide to Integrating Forensic Techniques into Incident Response.*
   https://csrc.nist.gov/pubs/sp/800/86/final
 
2. Brezinski, D., and Killalea, T.
   *RFC 3227: Guidelines for Evidence Collection and Archiving.*
   https://www.rfc-editor.org/rfc/rfc3227
 
3. Cowrie Project.
   *Cowrie Documentation.*
   https://docs.cowrie.org/en/stable/README.html
 
4. Amazon Web Services.
   *Amazon S3 Object Lock.*
   https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lock.html
 
5. Amazon Web Services.
   *AWS Identity and Access Management Documentation.*
   https://docs.aws.amazon.com/iam/
 
6. Amazon Web Services.
   *Amazon EC2 Documentation.*
   https://docs.aws.amazon.com/ec2/
 # System Architecture
 
## 1. Introduction
 
This document describes the proposed architecture of the Cloud-Integrated Honeypot and Digital Forensics System.
 
The architecture defines the main system components, their responsibilities, and the interactions between the Honeypot infrastructure, evidence acquisition services, digital forensic processing modules, storage services, and investigator interface.
 
The platform combines cloud infrastructure, Cowrie Honeypot technology, automated evidence collection, Python-based forensic processing, structured data storage, and cloud evidence archiving.
 
The main objective is to establish a modular system capable of capturing suspicious network interactions, preserving the resulting digital evidence, processing collected artifacts, reconstructing attack activity, and presenting investigation results through a centralized web application.
 
The system is deployed in two separate environments: a **cloud acquisition environment** on AWS, where evidence is generated, hashed and archived, and a **local investigation workstation**, where evidence is downloaded, verified, examined and analyzed.
 
This document describes the intended architecture. The infrastructure and software components will be implemented and validated progressively during the project.
 
## 2. Architecture Overview
 
The proposed system follows a modular architecture composed of five main layers:
 
1. **Cloud Infrastructure Layer**
2. **Honeypot Layer**
3. **Digital Evidence Acquisition and Processing Layer**
4. **Data Storage Layer**
5. **Application and Presentation Layer**
 
Each layer has a specific responsibility and communicates with the other components to support the complete forensic investigation workflow.
 
The architecture also incorporates cross-cutting security and evidence-integrity controls to protect collected information throughout its lifecycle.
 
### 2.1 Architectural Principles
 
The system is designed around the following principles:
 
- **Modularity:** Each component performs a clearly defined function.
- **Separation of Concerns:** Evidence acquisition, processing, storage, analysis, and presentation are handled by separate components.
- **Evidence Preservation:** Original acquired evidence is kept separate from the working copies used for analysis.
- **Integrity Verification:** SHA-256 hashing is used to detect changes to collected evidence.
- **Controlled Access:** Access to the Honeypot infrastructure, cloud resources, and preserved evidence is restricted.
- **Traceability:** Evidence collection, transfer, verification, and access activities are documented.
- **Maintainability:** Individual modules can be developed, tested, and improved independently.
 
### 2.2 Deployment Environments and Trust Boundary
 
The components are distributed across two environments.
 
| Environment | Components | Role |
| ----------- | ---------- | ---- |
| **AWS cloud (acquisition environment)** | Amazon EC2 (Ubuntu Server 24.04 LTS), Cowrie, Collector, Amazon S3 | Generate, hash, and archive evidence |
| **Local investigation workstation** | Integrity Module (verification), Parser, Normalizer, Timeline Module, IOC Extraction Module, SQLite, Flask dashboard, ReportLab, pytest | Verify, examine, analyze, and report |
 
The Honeypot host is exposed to hostile activity and must be treated as untrusted. For this reason:
 
- Evidence leaves the EC2 instance promptly, after being hashed and uploaded to private S3 storage.
- Forensic examination and analysis are not performed on the EC2 instance.
- Evidence downloaded to the workstation is verified against the manifest before it is examined.
 
The Collector hashes evidence on the EC2 instance. This hash establishes a reference value at the time of collection. It cannot prove that the data was unmodified before the Collector acquired it.
 
The Python package `forensics_engine.integrity` provides the hashing, manifest, and verification functions. The Collector uses them on EC2 to hash evidence and generate the manifest, and the workstation uses them to verify downloaded evidence.
 
## 3. System Components
 
### 3.1 Cloud Infrastructure Layer
 
**Technology:** Amazon Web Services (AWS)
 
This layer provides the cloud environment in which the Honeypot operates.
 
The initial deployment is planned around an Amazon EC2 instance running Ubuntu Server 24.04 LTS.
 
**Main component:**
 
- **Amazon EC2:** Provides the virtual computing environment hosting Cowrie and the Collector.
 
**Responsibilities:**
 
- Provide the computing environment for the Honeypot.
- Maintain the required network connectivity.
- Apply network access restrictions through AWS Security Groups.
- Support controlled remote administration.
- Provide access to the required AWS services through appropriately restricted IAM permissions.
- Isolate Honeypot services from sensitive internal resources.
 
Administrative access must remain separate from attacker-facing SSH and Telnet services.
 
### 3.2 Honeypot Layer
 
**Technology:** Cowrie
 
Cowrie is a medium-interaction SSH and Telnet Honeypot designed to record suspicious interactions with simulated services.
 
It provides a controlled environment in which remote users can interact with a simulated shell without receiving direct access to the underlying host operating system.
 
**Responsibilities:**
 
- Simulate a Linux shell environment.
- Capture authentication attempts.
- Record commands entered during sessions.
- Generate structured JSON audit events.
- Record interactive TTY session activity.
- Store files transferred from attackers through supported interactions.
- Provide session information for subsequent forensic investigation.
 
The main evidence sources generated by Cowrie include:
 
| Evidence Type          | Description                                                     | Expected Location            |
| ---------------------- | --------------------------------------------------------------- | ---------------------------- |
| JSON Audit Logs        | Structured events describing Honeypot activity                  | `var/log/cowrie/cowrie.json` |
| TTY Session Recordings | Recorded interactive session activity                           | `var/lib/cowrie/tty/`        |
| Captured Files         | Files transferred from attackers through supported interactions | `var/lib/cowrie/downloads/`  |
 
These artifacts provide the primary data sources for the Digital Forensics Engine.
 
### 3.3 Digital Evidence Acquisition and Processing Layer
 
**Technology:** Python
 
This layer contains the Python-based Digital Forensics Engine.
 
Its responsibility is to acquire evidence from Cowrie, preserve its integrity, extract relevant information, normalize collected events, and perform forensic analysis.
 
The layer spans both environments. The Collector runs on the EC2 instance next to Cowrie. The Integrity Module (verification), Parser, Normalizer, Timeline Module, and IOC Extraction Module run on the local investigation workstation.
 
#### 3.3.1 Collector Module
 
**Environment:** AWS EC2
 
The Collector is responsible for acquiring evidence generated by Cowrie, hashing it, and archiving it in Amazon S3.
 
**Responsibilities:**
 
- Identify the available Cowrie evidence sources.
- Collect JSON audit logs.
- Retrieve TTY session recordings.
- Collect captured files.
- Associate acquired artifacts with their source and collection context.
- Record collection timestamps and relevant metadata.
- Calculate SHA-256 hashes immediately after acquisition, using the shared integrity functions.
- Generate a hash manifest before any transfer.
- Upload the original evidence and the manifest to Amazon S3.
 
The Collector must use a consistent acquisition method for files that may still be actively written, such as Cowrie's current JSON log.
 
Collection boundaries and timestamps must be documented so that the acquired dataset can be identified and reproduced.
 
The Collector must not modify the acquired evidence during subsequent processing.
 
#### 3.3.2 Integrity Module
 
**Environment:** shared code; verification runs on the local investigation workstation
 
**Technology:** SHA-256
 
The Integrity Module is responsible for calculating and verifying evidence hashes. Its functions are used in two places:
 
- **On EC2 (through the Collector):** calculate the initial SHA-256 hashes and generate the hash manifest before transfer.
- **On the workstation:** recalculate the hashes of the downloaded evidence and compare them with the manifest before examination.
 
**Responsibilities:**
 
- Calculate SHA-256 hashes of evidence files.
- Generate a hash manifest containing the associated evidence metadata.
- Record evidence identifiers, filenames, file sizes, collection timestamps, and hash values.
- Verify evidence integrity after transfer from cloud storage (transfer verification).
- Verify evidence integrity before forensic examination.
- Record verification results and relevant evidence-handling operations.
 
The integrity process follows this sequence:
 
1. The Collector acquires the evidence on EC2.
2. The Collector calculates the SHA-256 hash of each file and generates the hash manifest.
3. The original evidence and the manifest are uploaded to Amazon S3.
4. An authorized download retrieves the evidence and the manifest to the investigation workstation.
5. The Integrity Module recalculates the hashes and compares them with the manifest.
6. The result of each comparison (match, mismatch, or missing) is recorded in SQLite.
7. Only verified evidence is used to prepare controlled working copies for forensic examination. Files that fail verification are flagged and excluded.
 
The preserved evidence master must not be modified by the parsing or analysis modules.
 
SHA-256 verification helps detect changes to evidence after acquisition. It does not, by itself, prove the authenticity of the original source or replace proper evidence-handling documentation.
 
The hash manifest is stored together with the evidence, so it needs its own protection. The planned controls are private S3 storage, restricted IAM permissions, S3 Versioning, and Object Lock where it is configured. Signing the manifest is a possible future improvement.
 
#### 3.3.3 Parser Module
 
**Environment:** local investigation workstation
 
The Parser is responsible for extracting relevant information from the verified evidence working copies.
 
**Responsibilities:**
 
- Read and parse Cowrie JSON event records.
- Extract relevant event attributes.
- Associate events with their corresponding Honeypot sessions when identifiers are available.
- Handle malformed or incomplete JSON records.
- Identify references to associated TTY recordings and captured files.
- Support format-specific examination of collected artifacts where required.
 
JSON event records, TTY recordings, and captured files must be handled according to their respective formats. TTY recordings and captured files are not treated as JSON event records.
 
Captured files are examined as data and must never be executed.
 
The Parser prepares the extracted information for normalization.
 
#### 3.3.4 Normalizer Module
 
**Environment:** local investigation workstation
 
The Normalizer converts extracted event information into a consistent data structure.
 
**Responsibilities:**
 
- Standardize event attributes.
- Normalize timestamps to UTC while retaining original timestamp information where available.
- Standardize relevant IP addresses, session identifiers, and event types.
- Handle missing or optional event attributes.
- Prepare records for structured database storage.
- Maintain associations between normalized events and their source evidence.
 
The normalized records are stored in SQLite and also feed the Timeline Module and the IOC Extraction Module, which operate as two independent, parallel analysis branches.
 
#### 3.3.5 Timeline Module
 
**Environment:** local investigation workstation
 
The Timeline Module reconstructs chronological Honeypot activity.
 
**Responsibilities:**
 
- Organize normalized events chronologically.
- Associate related events with their corresponding sessions.
- Identify the sequence of recorded authentication attempts and commands.
- Reconstruct recorded attacker interactions.
- Highlight gaps, incomplete records, and timestamp inconsistencies where identifiable.
 
The resulting timelines help investigators understand the chronological progression of suspicious activity.
 
#### 3.3.6 IOC Extraction Module
 
**Environment:** local investigation workstation
 
The IOC Extraction Module identifies potentially relevant Indicators of Compromise (IOCs) from the processed information.
 
**Responsibilities:**
 
- Extract recorded source IP addresses.
- Identify suspicious domains and URLs when available.
- Extract file hashes.
- Identify relevant filenames and file-related indicators.
- Associate extracted indicators with their corresponding events or sessions.
- Store extracted indicators for subsequent investigation.
 
Extracted indicators are candidates for investigation and should not automatically be considered confirmed malicious activity.
 
The Timeline Module and the IOC Extraction Module do not depend on each other.
 
### 3.4 Data Storage Layer
 
This layer stores structured forensic records, preserved evidence, and generated investigation reports.
 
The architecture uses two separate storage technologies in two different environments: Amazon S3 in the cloud for original evidence, and SQLite on the investigation workstation for structured records.
 
#### 3.4.1 SQLite Database
 
**Technology:** SQLite
**Environment:** local investigation workstation
 
SQLite is intended to store structured information generated and used by the Digital Forensics Engine.
 
**Information stored includes:**
 
- Normalized Honeypot events.
- Session information.
- Reconstructed attack timelines.
- Extracted Indicators of Compromise.
- Evidence identifiers and metadata.
- SHA-256 hash values.
- Evidence verification results.
- Evidence-handling and transfer records (chain of custody).
- Investigation information.
- Generated report metadata.
 
The initial schema is defined in `database/schema.sql`. It contains the tables `evidence_files`, `verification_results`, `sessions`, `events`, `iocs`, and `custody_log`, and a `timeline` view.
 
The database provides the structured information required by the investigator dashboard and reporting functionality.
 
SQLite stores derived data that can be rebuilt from the original evidence. It never replaces the original evidence stored in S3.
 
#### 3.4.2 Amazon S3
 
**Technology:** Amazon Simple Storage Service (Amazon S3)
**Environment:** AWS
 
Amazon S3 is intended to provide private cloud storage for preserved evidence and generated investigation reports.
 
**Information stored includes:**
 
- Original acquired Cowrie JSON audit logs.
- Original acquired TTY session recordings.
- Original captured files.
- Evidence hash manifests.
- Generated PDF investigation reports.
 
The S3 bucket must remain private and use restricted access permissions.
 
The proposed storage configuration includes:
 
- S3 Versioning to maintain object versions.
- Server-side encryption to protect stored evidence.
- Restricted IAM permissions for evidence access.
- S3 Object Lock for evidence objects. This is planned and will be evaluated during implementation. The retention mode and retention period have not yet been decided.
 
S3 Object Lock requires Versioning to be enabled. Appropriate retention periods or legal holds must also be configured when this protection is used. A strict retention mode cannot be undone before the retention period ends, so its configuration must be chosen carefully for a laboratory environment.
 
Original evidence stored in Amazon S3 must remain separate from the structured records stored in SQLite.
 
### 3.5 Application and Presentation Layer
 
**Environment:** local investigation workstation
 
This layer provides the interface through which an investigator can access and examine forensic information.
 
#### 3.5.1 Web Dashboard
 
**Technology:** Flask
 
The Flask web application provides a centralized investigator interface.
 
**Main functionalities:**
 
- Display collected Honeypot events.
- View session information.
- Explore reconstructed attack timelines.
- Examine extracted Indicators of Compromise.
- Review evidence metadata and integrity verification results.
- Access investigation records.
- Retrieve preserved evidence through controlled backend operations.
- Initiate PDF investigation report generation.
 
Access to evidence stored in S3 must be handled through authorized application-side operations. The dashboard must not expose the private S3 bucket or unrestricted storage credentials to the browser.
 
#### 3.5.2 PDF Report Generation
 
**Technology:** ReportLab
 
ReportLab is intended to generate structured PDF forensic investigation reports.
 
**Report contents may include:**
 
- Investigation identification and scope.
- Honeypot event summaries.
- Relevant session information.
- Reconstructed attack timelines.
- Extracted Indicators of Compromise.
- Evidence metadata.
- SHA-256 hash information.
- Evidence integrity verification results.
- Investigation findings.
 
Generated reports will be archived in Amazon S3 and associated with their corresponding investigation records in SQLite.
 
### 3.6 Project Validation
 
**Technology:** pytest
 
Automated tests are intended to validate the reliability of the implemented components.
 
**Testing objectives include:**
 
- Evidence collection functionality.
- SHA-256 hash calculation, manifest generation, and verification.
- JSON parsing.
- Event normalization.
- Timeline reconstruction.
- IOC extraction.
- Database operations.
- Dashboard functionality.
- PDF report generation.
 
Tests use sanitized sample Cowrie records stored in `tests/fixtures/`, so that they can run without a live Honeypot.
 
Project documentation and screenshots will provide supporting technical records of the configuration, implementation, and testing activities.
 
## 4. Data Flow
 
The proposed data flow follows the stages described below.
 
### 4.1 Honeypot Interaction and Evidence Generation (AWS EC2)
 
1. External users establish SSH or Telnet interactions with the Cowrie Honeypot.
2. Cowrie records authentication attempts, commands, session activity, and supported file transfers.
3. Cowrie generates JSON audit logs, TTY session recordings, and captured files.
 
### 4.2 Evidence Acquisition, Hashing, and Archiving (AWS EC2 to Amazon S3)
 
4. The Collector identifies and acquires the relevant Cowrie evidence.
5. Collection metadata and evidence identifiers are recorded.
6. The Collector calculates SHA-256 hashes for the acquired evidence.
7. A hash manifest is generated to associate the evidence files with their recorded metadata and hash values.
8. The original evidence and the hash manifest are uploaded to private Amazon S3 storage.
 
### 4.3 Download and Integrity Verification (local investigation workstation)
 
9. An authorized download retrieves the evidence and the manifest from Amazon S3.
10. The Integrity Module recalculates the SHA-256 hashes and compares them with the manifest.
11. Verification results are stored in SQLite.
12. Controlled working copies are prepared from the verified evidence. The preserved evidence master remains unchanged.
 
### 4.4 Forensic Examination and Processing
 
13. The Parser examines the working copies and extracts relevant information from Cowrie JSON records and associated artifacts.
14. The Normalizer converts extracted event information into a consistent structure.
15. Normalized event records are stored in the SQLite database.
 
### 4.5 Forensic Analysis
 
16. The Timeline Module and the IOC Extraction Module process the normalized events as two parallel branches.
17. The Timeline Module reconstructs chronological Honeypot activity.
18. The IOC Extraction Module identifies potentially relevant indicators.
19. Timeline results, extracted indicators, and associated analysis information are stored in SQLite.
 
### 4.6 Investigation and Reporting
 
20. The Flask dashboard retrieves structured forensic information from SQLite.
21. Authorized evidence retrieval operations allow investigators to access preserved artifacts from Amazon S3.
22. ReportLab generates PDF investigation reports using the available forensic records.
23. Generated reports are archived in Amazon S3 and associated with their investigation records.
 
Throughout these stages, relevant evidence collection, hashing, transfer, verification, access, and processing activities must be documented to support evidence traceability.
 
## 5. Logical Architecture Diagram
 
The following diagram represents the proposed system architecture, including the AWS acquisition environment and the local investigation workstation.
 
![Cloud-Integrated Honeypot and Digital Forensics System Architecture](resources/system-architecture.svg)
 
The editable Mermaid source is maintained separately:
 
[System Architecture Diagram](diagrams/system-architecture.md)
 
The Mermaid source and exported SVG should be kept synchronized whenever the architecture is modified. The data flow is described in [Data Flow Diagram](diagrams/data-flow.md).
 
## 6. Component Interaction
 
The main component interactions are summarized below.
 
| Source Component | Destination Component | Purpose |
| ---------------- | --------------------- | ------- |
| External Network Activity | Cowrie | Generate recorded Honeypot interactions |
| Administrative Access (restricted SSH and IAM) | Amazon EC2 | Controlled administration of the Honeypot host |
| Cowrie | Collector | Provide generated evidence artifacts (on EC2) |
| Collector | Amazon S3 | Upload original evidence and hash manifest, after SHA-256 hashing |
| Amazon S3 | Integrity Module | Authorized download of evidence and manifest for verification |
| Integrity Module | Parser | Provide verified, controlled working copies |
| Integrity Module | SQLite | Store evidence metadata and verification results |
| Parser | Normalizer | Transfer extracted event information |
| Normalizer | SQLite | Store normalized event records |
| Normalizer | Timeline Module | Provide normalized events (parallel branch) |
| Normalizer | IOC Extraction Module | Provide normalized events (parallel branch) |
| Timeline Module | SQLite | Store reconstructed timelines |
| IOC Extraction Module | SQLite | Store extracted indicators |
| SQLite | Flask Dashboard | Provide structured investigation information |
| Amazon S3 | Flask Backend | Authorized evidence retrieval |
| Flask Dashboard | ReportLab | Initiate PDF investigation report generation |
| ReportLab | Amazon S3 | Archive generated PDF reports |
| pytest | Forensics Engine | Validate implemented functionality |
 
## 7. Forensic Standards and Methodology
 
The proposed architecture takes guidance from the following digital forensic references:
 
- NIST Special Publication 800-86.
- RFC 3227: Guidelines for Evidence Collection and Archiving.
 
These references provide guidance for designing the evidence collection, examination, analysis, preservation, and reporting processes.
 
### 7.1 NIST SP 800-86
 
**Reference:** Guide to Integrating Forensic Techniques into Incident Response.
 
NIST SP 800-86 describes a four-phase digital forensic process:
 
1. **Collection:** Identifying, acquiring, labeling, and preserving relevant data.
2. **Examination:** Processing collected data and extracting relevant information while preserving its integrity.
3. **Analysis:** Interpreting examination results to derive useful information.
4. **Reporting:** Documenting findings, methods, and investigation results.
 
The proposed project maps its components to these phases as follows:
 
| NIST Phase | Project Components | Main Activities |
| ---------- | ------------------ | --------------- |
| Collection | Honeypot, Collector (EC2), hashing and manifest, Amazon S3, Integrity Module (verification) | Acquire evidence, calculate hashes, archive it, and verify it after transfer |
| Examination | Parser and Normalizer | Extract and standardize relevant information |
| Analysis | Timeline and IOC Extraction Modules | Reconstruct activity and identify potentially relevant indicators |
| Reporting | Flask Dashboard and ReportLab | Present investigation results and generate PDF reports |
 
Infrastructure configuration, security controls, and tool preparation are considered project preparation activities. They are not presented as an additional phase in the four-phase NIST forensic process.
 
### 7.2 RFC 3227
 
**Reference:** Guidelines for Evidence Collection and Archiving.
 
RFC 3227 provides guidance on collecting and archiving evidence during security incidents.
 
Relevant principles include:
 
- Following an appropriate order of volatility when collecting evidence.
- Minimizing changes to the data during evidence acquisition.
- Recording collection procedures and timestamps.
- Documenting clock differences and using clear time references.
- Performing evidence collection before analysis.
- Maintaining evidence-handling and chain-of-custody records.
- Restricting access to archived evidence.
- Protecting collected evidence against unauthorized modification.
 
The project applies these principles to the collection and preservation of Cowrie-generated artifacts.
 
The implementation will document evidence identifiers, source information, collection timestamps, SHA-256 hashes, transfers, verification results, and relevant access or handling activities.
 
The project does not claim to perform a complete forensic acquisition of the EC2 instance's memory or disk. Its initial evidence scope focuses on Cowrie-generated logs, session recordings, and captured files.
 
### 7.3 Evidence Integrity and Chain of Custody
 
Evidence integrity is a central requirement of the proposed system.
 
The following measures are planned:
 
- Calculate SHA-256 hashes on EC2 immediately after evidence acquisition.
- Generate a hash manifest for the acquired files before transfer.
- Preserve acquired evidence separately from working copies.
- Recalculate and verify hashes after the download to the investigation workstation.
- Verify evidence integrity before examination.
- Record relevant evidence-handling operations in the chain-of-custody log.
- Restrict access to preserved evidence.
- Associate evidence artifacts with their corresponding investigation records.
 
Hash verification helps detect changes to acquired evidence. Proper collection procedures, documentation, access controls, and evidence-handling records are also necessary to support traceability.
 
These technical measures do not independently guarantee legal admissibility. Applicable legal and organizational requirements must be considered when handling evidence.
 
## 8. Security Considerations
 
The architecture must incorporate appropriate security controls to protect the Honeypot environment, forensic components, and collected evidence.
 
### 8.1 Infrastructure Security
 
- Restrict administrative SSH access to authorized source IP addresses.
- Apply restrictive AWS Security Group rules.
- Separate administrative access from attacker-facing Honeypot services.
- Use IAM roles and least-privilege permissions for AWS resource access. On EC2, use an instance role instead of stored access keys.
- Protect AWS credentials and application secrets.
- Restrict outbound network communication where appropriate to reduce the risk of abuse or unintended access to other systems.
 
### 8.2 Honeypot Security
 
- Run Cowrie under a dedicated non-root operating system user.
- Isolate the Honeypot from personal devices and sensitive internal networks.
- Avoid placing sensitive credentials or administrative files within the simulated environment.
- Monitor the Honeypot host and its services.
- Keep Cowrie and its dependencies maintained.
- Treat the Honeypot host as untrusted and ship evidence off the host promptly.
 
### 8.3 Evidence Security
 
- Keep Amazon S3 buckets private.
- Apply restrictive IAM permissions to evidence objects.
- Enable server-side encryption for stored evidence.
- Use secure connections for evidence transfers.
- Apply S3 Versioning and, where it is configured, Object Lock retention settings.
- Record evidence access and handling activities.
- Keep original evidence separate from processing copies.
- Never execute captured files.
 
### 8.4 Application Security
 
- Protect the Flask dashboard with authentication.
- Enforce authorization for investigation and evidence access.
- Use HTTPS when the application is accessed over a network.
- Protect sensitive application configuration values.
- Validate application inputs.
- Avoid exposing private S3 credentials or unrestricted storage access to users.
 
## 9. Deployment Considerations
 
The deployment uses AWS EC2 (Ubuntu Server 24.04 LTS) and Amazon S3 for the acquisition environment, and a local investigation workstation for processing and presentation.
 
| Component | Deployment Environment |
| --------- | ---------------------- |
| Ubuntu Server 24.04 LTS | AWS EC2 |
| Cowrie Honeypot | AWS EC2 |
| Collector, with SHA-256 hashing and manifest generation | AWS EC2 |
| Amazon S3 (private evidence storage) | AWS |
| Integrity Module (verification) | Local investigation workstation |
| Parser and Normalizer | Local investigation workstation |
| Timeline Module | Local investigation workstation |
| IOC Extraction Module | Local investigation workstation |
| SQLite Database | Local investigation workstation |
| Flask Dashboard | Local investigation workstation |
| ReportLab | Local investigation workstation |
| Automated Tests and documentation | Development workstation |
 
The implementation must ensure that evidence is hashed immediately after acquisition and before its transfer to cloud storage. Evidence downloaded to the workstation must be verified against the manifest before examination.
 
Remote access to the dashboard, if needed later, is outside the initial scope and would require authentication and HTTPS.
 
## 10. Future Improvements
 
After completing and validating the initial implementation, the architecture may be extended with additional capabilities, including:
 
- MITRE ATT&CK technique mapping.
- Threat intelligence integration.
- Automated investigation notifications.
- Advanced forensic analytics.
- Deployment of additional Honeypot instances.
- Wazuh integration.
- Advanced investigation visualization.
- Additional evidence sources and analysis modules.
- Signing of the hash manifest.
 
These improvements are optional extensions and are not mandatory requirements for the initial project version.
 
## 11. Conclusion
 
The proposed architecture provides a modular foundation for integrating cloud infrastructure, Honeypot technology, and digital forensic investigation capabilities.
 
By separating evidence acquisition, integrity verification, examination, analysis, storage, and presentation, and by placing them in a cloud acquisition environment and a local investigation workstation, the system establishes a structured workflow for handling Cowrie-generated digital evidence.
 
The combination of Python-based forensic processing, SHA-256 integrity verification, SQLite structured storage, Amazon S3 evidence archiving, and a Flask investigation dashboard provides the technical foundation for the planned implementation.
 
This architecture will serve as the technical reference for the development, testing, and validation phases of the project.
 
## 12. References
 
1. National Institute of Standards and Technology (NIST).
   *SP 800-86: Guide to Integrating Forensic Techniques into Incident Response.*
   https://csrc.nist.gov/pubs/sp/800/86/final
 
2. Brezinski, D., and Killalea, T.
   *RFC 3227: Guidelines for Evidence Collection and Archiving.*
   https://www.rfc-editor.org/rfc/rfc3227
 
3. Cowrie Project.
   *Cowrie Documentation.*
   https://docs.cowrie.org/en/stable/README.html
 
4. Amazon Web Services.
   *Amazon S3 Object Lock.*
   https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lock.html
 
5. Amazon Web Services.
   *AWS Identity and Access Management Documentation.*
   https://docs.aws.amazon.com/iam/
 
6. Amazon Web Services.
   *Amazon EC2 Documentation.*
   https://docs.aws.amazon.com/ec2/
 