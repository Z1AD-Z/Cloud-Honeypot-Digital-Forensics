# Forensic Methodology
 
## 1. Purpose and Scope
 
This document defines how the Cloud-Integrated Honeypot and Digital Forensics System investigates evidence. It maps two references, NIST SP 800-86 and RFC 3227, to the modules of the project, and it describes the evidence-handling procedures that follow from them.
 
It complements [methodology.md](methodology.md), which describes the development lifecycle of the project, and the [architecture](architecture.md).
 
**Evidence in scope.** Cowrie-generated artifacts: JSON audit logs, TTY session recordings, and captured files.
 
**Out of scope.** The memory or disk image of the EC2 instance, and network packet capture. The project does not claim to perform a complete forensic acquisition of the host.
 
## 2. References
 
| Reference | Use in the project |
|---|---|
| NIST SP 800-86, *Guide to Integrating Forensic Techniques into Incident Response* | Four-phase forensic process: collection, examination, analysis, reporting |
| RFC 3227, *Guidelines for Evidence Collection and Archiving* | Principles for collecting and archiving evidence: order of volatility, minimizing changes, documentation, chain of custody |
 
## 3. Evidence Sources
 
| Evidence | Expected location on EC2 | Volatility | Acquisition method | Integrity control |
|---|---|---|---|---|
| `cowrie.json` (current file) | `var/log/cowrie/` | Actively written | Snapshot copy by the Collector | SHA-256 of the snapshot, recorded in the manifest |
| Rotated JSON logs | `var/log/cowrie/` | Closed files, persistent | Read-only copy | SHA-256 in the manifest |
| TTY session recordings | `var/lib/cowrie/tty/` | Persistent on disk | Read-only copy | SHA-256 in the manifest |
| Captured files | `var/lib/cowrie/downloads/` | Persistent on disk | Read-only copy | SHA-256 in the manifest |
 
The paths are the usual Cowrie defaults and must be confirmed during the installation.
 
Captured files are examined as data. They are never executed.
 
## 4. NIST SP 800-86 Mapping
 
NIST SP 800-86 describes a four-phase process. Each phase is mapped to the modules of the project.
 
### 4.1 Collection
 
**Objective.** Identify, acquire, and preserve the relevant data while maintaining its integrity.
 
| Activity | Component | Location in the repository | Environment |
|---|---|---|---|
| Generate evidence | Cowrie | `honeypot/` | AWS EC2 |
| Identify and acquire evidence, record collection metadata | Collector | `src/forensics_engine/collector/` | AWS EC2 |
| Calculate SHA-256 hashes and generate the hash manifest | Collector, using the shared integrity functions | `src/forensics_engine/integrity/` | AWS EC2 |
| Archive original evidence and manifest | Collector to Amazon S3 | `docs/setup/06-s3-configuration.md`, `08-log-shipping-to-s3.md` | AWS |
| Download evidence and verify it against the manifest | Integrity Module | `src/forensics_engine/integrity/` | Local workstation |
 
**Outputs.** Original evidence in S3, the hash manifest, verification results, and chain-of-custody records.
 
Collection is complete only when the downloaded evidence has been verified. Evidence that fails verification is flagged and excluded.
 
### 4.2 Examination
 
**Objective.** Process the collected data and extract the information of interest while preserving integrity.
 
| Activity | Component | Location in the repository |
|---|---|---|
| Prepare working copies from verified evidence | Integrity Module and Parser | `data/working/` (not tracked by Git) |
| Parse Cowrie JSON records, tolerating malformed records | Parser | `src/forensics_engine/parser/` |
| Reference TTY recordings and captured files | Parser | `src/forensics_engine/parser/` |
| Standardize events, normalize timestamps to UTC | Normalizer | `src/forensics_engine/normalizer/` |
 
**Outputs.** Normalized events with references to their source evidence, stored in SQLite.
 
The Parser works only on working copies. The downloaded original evidence and the evidence in S3 are never modified.
 
### 4.3 Analysis
 
**Objective.** Interpret the examination results to derive useful information.
 
| Activity | Component | Location in the repository |
|---|---|---|
| Reconstruct the chronological activity of sessions | Timeline Module | `src/forensics_engine/timeline/` |
| Extract candidate indicators of compromise | IOC Extraction Module | `src/forensics_engine/ioc/` |
 
The Timeline Module and the IOC Extraction Module are two independent, parallel branches that both consume the normalized events.
 
**Outputs.** Timelines and IOCs stored in SQLite with references to their supporting events.
 
Extracted indicators are candidates for investigation. They are not confirmed malicious activity.
 
### 4.4 Reporting
 
**Objective.** Document the findings, the methods used, and the results.
 
| Activity | Component | Location in the repository |
|---|---|---|
| Present events, timelines, IOCs, and verification status | Flask dashboard | `dashboard/` |
| Generate PDF investigation reports | ReportLab | `reports/` |
| Archive generated reports | Amazon S3 | `docs/setup/06-s3-configuration.md` |
 
Reports include the evidence identifiers, their hashes, and their verification results, so that a reader can trace each finding back to its source evidence.
 
### 4.5 Phase Summary
 
| NIST phase | Project components | Main records produced |
|---|---|---|
| Collection | Honeypot, Collector, hashing and manifest, S3, Integrity Module (verification) | Manifest, verification results, custody log |
| Examination | Parser, Normalizer | Normalized events |
| Analysis | Timeline, IOC Extraction | Timelines, IOCs |
| Reporting | Flask dashboard, ReportLab | Dashboard views, PDF reports |
 
Infrastructure configuration, security controls, and tool preparation are project preparation activities. They are not an additional NIST phase.
 
## 5. RFC 3227 Mapping
 
| RFC 3227 principle | How the project applies it | Status |
|---|---|---|
| Collect evidence from the most volatile to the least volatile | The Collector takes a snapshot of the actively written `cowrie.json` first, then the persistent artifacts. See section 6. | Planned |
| Minimize changes to the data while collecting it | The Collector opens evidence read-only and copies before hashing. It does not run processing on the original files. | Planned |
| Capture an accurate picture, with detailed notes, dates, and times | Collection metadata (file, path, size, UTC timestamp, hash) is recorded in the manifest and in SQLite. | Planned |
| Note the difference between the system clock and UTC | The EC2 clock is synchronized, and the observed clock offset is recorded at collection time. The Normalizer converts all timestamps to UTC. | Planned |
| Collect first, analyze later | Analysis runs only on verified working copies on the workstation, after collection is complete. | Designed |
| Do not trust the programs on the compromised system | The honeypot host is treated as untrusted. Examination and analysis run on the local workstation. | Designed |
| Remove external avenues for change | The S3 bucket is private with restricted IAM permissions and Versioning. Object Lock is planned and not yet decided. | Planned |
| Maintain a chain of custody | The `custody_log` table records who or what handled each evidence item, what was done, and when. See section 7. | Planned |
| Restrict access to archived evidence | Private bucket, least-privilege IAM, access recorded. | Planned |
| Do not run programs that modify the evidence | Captured files are never executed. | Designed |
 
Status values: Designed means that the architecture already provides the property. Planned means that it must be implemented and tested.
 
## 6. Order of Volatility Applied to the Project
 
RFC 3227 lists volatility from registers and memory to disk and archival media. In this project the scope is the set of Cowrie artifacts, so the relevant ordering is:
 
1. **Active data.** The current `cowrie.json` is written while the Collector reads it. A snapshot copy is taken and hashed. The snapshot boundary (time and size) is recorded so that the dataset is reproducible.
2. **Persistent artifacts.** TTY recordings and captured files on disk, including rotated logs.
3. **Archived evidence.** Evidence already stored in S3 and the manifests.
 
Live in-memory state of the Cowrie process and of the EC2 instance is outside the initial scope. This is a documented limitation.
 
Evidence should leave the EC2 instance as soon as it has been hashed and uploaded. The frequency of collection is defined in `docs/setup/08-log-shipping-to-s3.md`.
 
## 7. Chain of Custody and Evidence Handling
 
Each handling operation is recorded in the `custody_log` table of SQLite, and the collection operations are also recorded in the manifest.
 
| Operation | Environment | Recorded information |
|---|---|---|
| Collected | EC2 | Evidence identifier, source path, size, UTC time |
| Hashed | EC2 | SHA-256 value, algorithm |
| Uploaded | EC2 | S3 object key, version, UTC time |
| Downloaded | Workstation | Object key, version, user, UTC time |
| Verified | Workstation | Computed hash, result (match, mismatch, missing), UTC time |
| Working copy created | Workstation | Source evidence, copy location, UTC time |
| Parsed, analyzed | Workstation | Component, evidence identifier, UTC time |
| Report generated and archived | Workstation | Report identifier, evidence included, UTC time |
 
Records are append-only. Corrections are added as new records and never overwrite earlier ones.
 
## 8. Integrity Verification Procedure
 
1. **On EC2.** The Collector acquires the evidence, calculates a SHA-256 hash of each file, and writes the manifest with the file name, size, collection time, and hash.
2. **Upload.** The Collector uploads the original evidence and the manifest to private S3 storage.
3. **Download.** The investigator downloads the evidence and the manifest to `data/original/` on the workstation.
4. **Verification.** The Integrity Module recalculates the hash of each downloaded file and compares it with the manifest.
5. **Record.** The result of each comparison is stored in `verification_results` and in `custody_log`.
6. **Decision.**
   - Match: the file is used to prepare a working copy in `data/working/`.
   - Mismatch or missing: the file is flagged, excluded from examination, and reported in the dashboard. The cause is investigated, for example an interrupted transfer, before the evidence is used.
7. **Reporting.** The verification status of every evidence item appears in the investigation report.
 
## 9. Time Handling
 
- The EC2 clock is synchronized with a network time source, and the observed offset to UTC is recorded at collection time.
- The Normalizer converts timestamps to UTC and keeps the original timestamp when it exists.
- Timelines are built from the normalized UTC timestamps. Timestamp inconsistencies are highlighted, not corrected silently.
 
## 10. Safe Handling of Captured Files
 
- Captured files are never executed or opened with applications that could execute them.
- Captured files are examined as data, for example by calculating their hashes and reading their metadata.
- Captured files are not committed to the Git repository. Only their hashes and metadata are kept in the repository documentation when needed.
- The working directory `data/` is excluded from Git.
 
## 11. Assumptions and Limitations
 
- The hash calculated on EC2 is a reference value taken at collection time. It cannot prove that the data was unmodified before the Collector acquired it.
- The honeypot host can be compromised, so evidence is moved off the host promptly.
- The manifest is stored with the evidence, so it needs protection at least as strong as the evidence. Private storage, restricted IAM permissions, and Versioning are planned. Object Lock and manifest signing are possible extensions.
- SHA-256 detects changes. It does not encrypt the evidence, and it does not prove its authenticity.
- The project documents its procedures and records. It does not independently guarantee the legal admissibility of the evidence. Applicable legal and organizational requirements must be considered.
 
## 12. Traceability
 
| Module or component | NIST phase | RFC 3227 principles | Requirements |
|---|---|---|---|
| Cowrie (`honeypot/`) | Collection | Capture an accurate picture | FR-01, FR-02 |
| Collector (`collector/`) | Collection | Volatility order, minimize changes, notes | FR-03, FR-07, FR-11 |
| Integrity (`integrity/`) | Collection | Chain of custody, protect evidence | FR-07, FR-14, FR-16, INT-01 to INT-07 |
| Parser (`parser/`) | Examination | Collect first, analyze later | FR-04, FR-15 |
| Normalizer (`normalizer/`) | Examination | UTC time references | FR-05 |
| Timeline (`timeline/`) | Analysis | Documentation of results | FR-08 |
| IOC (`ioc/`) | Analysis | Documentation of results | FR-09 |
| Dashboard (`dashboard/`) and reports (`reports/`) | Reporting | Documentation and traceability | FR-10, FR-12 |
| SQLite (`database/`) | All phases | Chain of custody, notes | FR-06, FR-16 |
| Tests (`tests/`) | All phases | Verification of procedures | FR-13 |
 
## 13. Open Decisions
 
| Decision | Options | Notes |
|---|---|---|
| S3 Object Lock mode and retention period | Governance, compliance, or not used | A compliance retention cannot be undone before it expires |
| Manifest protection | Versioning and IAM only, or signing | Signing is a possible extension |
| Collection frequency | Scheduled upload interval | Shorter intervals reduce the exposure of evidence on the honeypot host |
| Handling of the active JSON log | Snapshot copy, or collect only rotated files | Depends on Cowrie's log rotation settings |
 