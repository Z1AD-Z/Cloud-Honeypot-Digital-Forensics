
# AWS Cloud Infrastructure Diagram

## 1. Overview

This document describes the planned AWS cloud infrastructure for the Cloud-Integrated Honeypot and Digital Forensics System.

The infrastructure is designed to deploy a Cowrie honeypot in a controlled cloud environment, collect security-related activity, and preserve digital evidence using AWS storage services.

The initial deployment focuses on simplicity, security, and cost control.

## 2. AWS Infrastructure Diagram

```mermaid
flowchart TB
    Internet["Internet"]

    subgraph AWS["Amazon Web Services"]
        subgraph VPC["Amazon VPC"]
            subgraph PublicSubnet["Public Subnet"]
                SG["Security Group"]
                EC2["Amazon EC2 Instance"]
                UBUNTU["Ubuntu Server"]
                COWRIE["Cowrie Honeypot"]

                SG --> EC2
                EC2 --> UBUNTU
                UBUNTU --> COWRIE
            end
        end

        S3["Amazon S3 Private Bucket"]
        IAM["AWS IAM Roles and Policies"]
        CW["Amazon CloudWatch (Optional Monitoring)"]

        EC2 --> S3
        IAM -.-> EC2
        EC2 -.-> CW
    end

    Internet -->|SSH / Telnet Interaction| SG
    COWRIE -->|Logs and Captured Evidence| S3

    subgraph Development["Development Environment"]
        DEV["Developer Workstation"]
        PYTHON["Python Forensics Engine"]
        FLASK["Flask Dashboard"]
        SQLITE["SQLite Database"]

        DEV --> PYTHON
        PYTHON --> SQLITE
        FLASK --> SQLITE
    end

    S3 -.->|Authorized Evidence Access| PYTHON
```

## 3. Infrastructure Components

### 3.1. Amazon EC2

Amazon Elastic Compute Cloud (EC2) provides the virtual server used to host the Cowrie honeypot.

Planned configuration:
- Operating System: Ubuntu Server.
- Instance type: t3.small for initial testing.
- Network: AWS VPC.
- Access: SSH restricted to the administrator's IP address.

The instance size may be adjusted according to resource consumption and project requirements.

### 3.2. Ubuntu Server

Ubuntu Server is the operating system installed on the EC2 instance.

It provides the environment required to:
- Install and configure Cowrie.
- Manage honeypot services.
- Store generated logs temporarily.
- Run evidence collection tasks.
- Manage system updates and security configurations.

### 3.3. Cowrie Honeypot

Cowrie is the main honeypot deployed on the Ubuntu server.

It is configured to monitor interactions through supported services such as:
- SSH.
- Telnet.

Cowrie records observable activity and generates:
- JSON event logs.
- TTY session recordings.
- Captured files, when applicable.

The initial implementation uses Cowrie Shell Mode.

### 3.4. Amazon S3

Amazon Simple Storage Service (S3) provides cloud-based storage for collected digital evidence.

Planned storage contents:
- Original Cowrie JSON logs.
- TTY session recordings.
- Captured files.
- Evidence metadata and integrity manifests.
- Generated investigation reports.

Security configuration:
- Private bucket.
- Public access blocked.
- Restricted IAM permissions.
- Encryption at rest using AWS-managed encryption where appropriate.

### 3.5. AWS IAM

Identity and Access Management (IAM) controls access to AWS resources.

IAM will be configured following the principle of least privilege.

Its responsibilities include:
- Controlling access to the S3 bucket.
- Restricting permissions granted to applications and services.
- Avoiding unnecessary use of root account credentials.
- Managing authorized access to cloud resources.

### 3.6. Security Groups

AWS Security Groups act as virtual firewalls for EC2 instances.

Planned rules:
- SSH: administrator IP address only.
- Honeypot SSH: exposed on the configured monitoring port.
- Telnet: exposed only if required for the project.
- Other unnecessary inbound ports: blocked.

Administrative access must remain separate from services intentionally exposed by the honeypot.

### 3.7. Development Environment

The developer workstation is used for application development and project management.

It includes:
- Python development environment.
- Python Digital Forensics Engine.
- Flask Dashboard.
- SQLite Database.
- Visual Studio Code.
- Git and GitHub.

During the initial development phase, the Forensics Engine and Flask Dashboard may run locally and access authorized evidence stored in S3.

Their final deployment location will be determined during implementation.

## 4. Network and Access Design

The planned infrastructure separates administrative access from honeypot exposure.

| Service | Purpose | Access Policy |
|---|---|---|
| SSH Administration | Manage the EC2 server | Restricted to administrator IP |
| Honeypot SSH | Observe SSH interactions | Publicly reachable on configured port |
| Honeypot Telnet | Observe Telnet interactions | Enabled only when required |
| S3 | Store digital evidence | Private, IAM-controlled access |
| Flask Dashboard | Present forensic results | Local or protected access |

The administrative SSH service must not be exposed using the same unrestricted access policy as the honeypot service.

## 5. Planned Deployment Workflow

1. Create and configure an AWS account.
2. Configure IAM permissions.
3. Create an EC2 instance.
4. Install Ubuntu Server.
5. Configure the Security Group.
6. Install and configure Cowrie.
7. Test the honeypot using controlled connections.
8. Verify that logs and session recordings are generated.
9. Create a private S3 bucket.
10. Configure authorized evidence storage access.
11. Integrate the Python Collector with the evidence storage workflow.
12. Test evidence retrieval and integrity verification.

## 6. Cloud Security Considerations

The infrastructure must follow basic cloud security practices.

### Access Control
- Use IAM permissions following least privilege.
- Restrict administrative SSH access.
- Avoid exposing management services unnecessarily.
- Protect AWS credentials.

### Honeypot Isolation
- Deploy Cowrie in a dedicated cloud environment.
- Avoid connecting the honeypot to personal or internal networks.
- Do not execute captured files.
- Monitor resource consumption and unexpected activity.

### Evidence Protection
- Keep the S3 bucket private.
- Block public access.
- Preserve original evidence.
- Record SHA-256 hashes and collection metadata.
- Restrict evidence access to authorized components.

### Cost Management
- Monitor EC2 instance usage.
- Monitor S3 storage consumption.
- Configure AWS billing alerts.
- Stop or terminate resources when they are no longer required.

Billing alerts notify the account owner but do not automatically stop running resources.

## 7. Planned AWS Resources

| AWS Service | Planned Usage |
|---|---|
| Amazon EC2 | Host the Ubuntu Cowrie honeypot |
| Amazon VPC | Provide network isolation and configuration |
| Security Groups | Control inbound and outbound traffic |
| AWS IAM | Manage access permissions |
| Amazon S3 | Store original digital evidence |
| Amazon CloudWatch | Optional infrastructure monitoring |

## 8. Deployment Limitations

The infrastructure described in this document represents the planned deployment architecture.

The exact allocation of the Python Forensics Engine, Flask Dashboard, and SQLite Database between the local development environment and AWS will be finalized during implementation.

Instance sizing, network configuration, storage requirements, and AWS costs will be evaluated through practical testing.

## 9. Conclusion

The proposed AWS infrastructure provides a cloud-based environment for deploying the Cowrie honeypot and securely storing collected digital evidence.

By combining EC2, Ubuntu, IAM, Security Groups, and S3, the project establishes a foundation for a controlled honeypot deployment and an integrated digital forensics workflow.
```

## Enregistrer et publier

Dans CMD, exécute :

```cmd
git add docs/diagrams/aws-infrastructure.md
git commit -m "docs: add AWS infrastructure diagram"
git push origin main
```

## État de la documentation

<box border radius="lg" padding={3} gap={3}>
  **Les quatre diagrammes prévus**
  <row align="center" justify="between">
    <text color="success" weight="medium">01. system-architecture.md</text>
    <badge color="success">Contenu fourni</badge>
  </row>
  <divider color="subtle"/>
  <row align="center" justify="between">
    <text color="success" weight="medium">02. data-flow.md</text>
    <badge color="success">Contenu fourni</badge>
  </row>
  <divider color="subtle"/>
  <row align="center" justify="between">
    <text color="success" weight="medium">03. forensic-workflow.md</text>
    <badge color="success">Contenu fourni</badge>
  </row>
  <divider color="subtle"/>
  <row align="center" justify="between">
    <text color="success" weight="medium">04. aws-infrastructure.md</text>
    <badge color="success">Contenu fourni</badge>
  </row>
  <caption color="secondary">Contenu fourni ne signifie pas encore commit ou push confirmé.</caption>
</box>

