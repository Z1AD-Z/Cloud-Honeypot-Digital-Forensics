
# Project Methodology

## 1. Introduction

This document describes the methodology adopted for developing the Cloud-Integrated Honeypot and Digital Forensics System.

The project follows a structured and iterative development approach combining cybersecurity research, cloud infrastructure deployment, Honeypot implementation, evidence collection, and digital forensic analysis.

The objective is to develop a controlled environment capable of capturing suspicious network interactions, preserving digital evidence, analyzing recorded activities, and presenting investigation results through a centralized web dashboard.

## 2. Development Approach

The project follows an iterative development methodology.

Each phase is implemented, tested, and documented before proceeding to the next phase. This approach facilitates early problem identification, continuous validation, and progressive integration of system components.

The methodology is divided into the following phases:

1. Research and Requirements Analysis
2. System Architecture Design
3. Cloud Environment Preparation
4. Honeypot Deployment and Configuration
5. Evidence Collection and Processing
6. Digital Forensic Analysis
7. Dashboard Development and Cloud Storage Integration
8. System Integration, Testing, and Evaluation
9. Documentation and Final Presentation

## 3. Project Phases

### 3.1 Research and Requirements Analysis

This phase focuses on understanding the technical concepts and identifying the project's functional and non-functional requirements.

Activities:

- Study cloud computing and cloud security concepts.
- Research Honeypot technologies and their operating principles.
- Study common attack techniques targeting exposed network services.
- Explore digital forensic investigation techniques.
- Identify system requirements and technical constraints.
- Select appropriate technologies and development tools.

Deliverables:

- Project proposal.
- System requirements specification.
- Initial technology selection.

### 3.2 System Architecture Design

This phase defines the overall system architecture and the interactions between its components.

Activities:

- Design the AWS cloud infrastructure.
- Define the Honeypot deployment architecture.
- Identify the responsibilities of each system component.
- Design the evidence collection and processing workflow.
- Define database and cloud storage requirements.
- Identify security boundaries and access controls.

Deliverables:

- System architecture diagram.
- Data flow diagram.
- Component interaction documentation.

### 3.3 Cloud Environment Preparation

This phase focuses on preparing the cloud infrastructure required to host the Honeypot.

Activities:

- Configure the AWS environment.
- Deploy an Ubuntu Server instance using Amazon EC2.
- Configure network interfaces and security rules.
- Establish secure administrative access through SSH.
- Apply basic system hardening.
- Verify cloud connectivity and service availability.

Deliverables:

- Operational AWS EC2 environment.
- Configured Ubuntu Server.
- Cloud infrastructure documentation.

### 3.4 Honeypot Deployment and Configuration

This phase consists of installing and configuring Cowrie to capture suspicious SSH and Telnet interactions.

Activities:

- Install Cowrie and its dependencies.
- Configure Cowrie Shell Mode.
- Configure SSH and Telnet interaction monitoring.
- Enable JSON event logging.
- Configure TTY session recording.
- Verify captured commands and session information.
- Validate Honeypot isolation and security restrictions.

Deliverables:

- Operational Cowrie Honeypot.
- Honeypot configuration documentation.
- Initial JSON logs and TTY recordings.

### 3.5 Evidence Collection and Processing

This phase establishes the mechanisms required to collect, preserve, and process Honeypot-generated evidence.

Activities:

- Develop a Python-based evidence Collector.
- Retrieve Cowrie JSON logs and TTY recordings.
- Identify and organize captured files.
- Preserve original evidence files.
- Calculate SHA-256 hashes.
- Develop a JSON Parser.
- Implement an event Normalizer.
- Store structured forensic records in SQLite.

Deliverables:

- Python evidence collection module.
- Event parsing and normalization modules.
- SQLite database.
- Evidence integrity verification mechanism.

### 3.6 Digital Forensic Analysis

This phase focuses on examining collected evidence to identify suspicious activities and reconstruct recorded interactions.

Activities:

- Analyze authentication attempts and recorded commands.
- Examine timestamps and session information.
- Identify suspicious IP addresses.
- Extract relevant Indicators of Compromise (IOCs).
- Reconstruct chronological attack timelines.
- Correlate related events.
- Document forensic observations and findings.

Deliverables:

- Forensic analysis module.
- Attack timeline reconstruction.
- IOC extraction results.
- Structured investigation records.

### 3.7 Dashboard Development and Cloud Storage Integration

This phase focuses on developing the web interface and integrating cloud-based evidence storage.

Activities:

- Develop the Flask application structure.
- Implement investigation dashboard pages.
- Display collected events and session information.
- Visualize reconstructed attack timelines.
- Present extracted IOCs and evidence integrity information.
- Integrate Amazon S3 for evidence storage.
- Implement access to stored evidence.
- Develop PDF investigation report generation.

Deliverables:

- Flask web dashboard.
- Amazon S3 integration.
- Evidence management interface.
- PDF investigation reports.

### 3.8 System Integration, Testing, and Evaluation

This phase verifies that all components operate correctly as an integrated system.

Activities:

- Integrate the Honeypot with the evidence collection pipeline.
- Verify JSON event processing.
- Test SQLite database operations.
- Validate SHA-256 integrity verification.
- Test timeline reconstruction and IOC extraction.
- Verify Amazon S3 upload and retrieval operations.
- Test dashboard functionalities.
- Evaluate system reliability and performance.
- Identify limitations and possible improvements.

Deliverables:

- Integrated system.
- Functional and integration test results.
- System evaluation report.
- Documented limitations.

### 3.9 Documentation and Final Presentation

The final phase consists of consolidating the technical work and preparing the project deliverables.

Activities:

- Document the implementation process.
- Describe the system architecture and technologies.
- Present configuration procedures and test results.
- Include relevant screenshots and technical evidence.
- Document forensic analysis results.
- Prepare the final PFE report.
- Prepare the final presentation and demonstration.

Deliverables:

- Technical documentation.
- Final PFE report.
- GitHub project repository.
- Final project demonstration.

## 4. Security and Evidence Handling Principles

Throughout the project, the following principles must be respected:

- **Isolation:** The Honeypot must operate in a controlled environment separated from sensitive systems.
- **Least Privilege:** Users and system components must receive only the permissions necessary for their operations.
- **Evidence Preservation:** Original logs and collected evidence must be preserved without unnecessary modification.
- **Integrity Verification:** SHA-256 hashes must be calculated and recorded to support subsequent evidence integrity checks.
- **Traceability:** Relevant evidence collection and processing operations must be documented.
- **Time Consistency:** System clocks should be synchronized to facilitate chronological event correlation.
- **Confidentiality:** Sensitive information and stored evidence must be protected against unauthorized access.
- **Controlled Testing:** Security testing must only target authorized systems and environments.

## 5. Tools and Technologies

The project will use the following technologies and tools:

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
| Network Analysis | Wireshark |
| Network Scanning | Nmap |
| Version Control | Git and GitHub |
| Development Environment | Visual Studio Code |

## 6. Testing Strategy

Testing will be performed progressively throughout the development process.

The following testing categories will be considered:

### 6.1 Component Testing

Verify the individual operation of each module, including:

- Evidence Collector.
- JSON Parser.
- Event Normalizer.
- Integrity Verification Module.
- Timeline Reconstruction Module.
- IOC Extraction Module.

### 6.2 Integration Testing

Verify communication and data exchange between:

- Cowrie and the Collector.
- Collector and the Forensics Engine.
- Forensics Engine and SQLite.
- Application and Amazon S3.
- Backend modules and Flask dashboard.

### 6.3 Functional Testing

Verify that the system satisfies the defined functional requirements, including event collection, evidence preservation, forensic analysis, dashboard visualization, and report generation.

### 6.4 Security Testing

Evaluate the security configuration of the cloud infrastructure, Honeypot isolation, access restrictions, and evidence storage permissions.

## 7. Expected Outcomes

At the end of the project, the objective is to deliver a functional cloud-integrated platform capable of:

- Capturing suspicious SSH and Telnet interactions.
- Collecting and organizing Honeypot-generated evidence.
- Preserving original digital evidence.
- Verifying evidence integrity using SHA-256.
- Processing and storing structured security events.
- Reconstructing chronological attack timelines.
- Extracting relevant Indicators of Compromise.
- Presenting forensic information through a web dashboard.
- Storing evidence using Amazon S3.
- Generating structured forensic investigation reports.

## 8. Conclusion

The adopted methodology provides a progressive framework for developing the Cloud-Integrated Honeypot and Digital Forensics System.

By dividing the project into clearly defined phases, the methodology supports structured development, continuous testing, secure evidence handling, and reliable integration of the different system components.

It will serve as the development and implementation reference throughout the project.
