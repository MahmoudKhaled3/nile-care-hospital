# Chapters 1 and 2 - report body text

Owner: Mahmoud Khaled. Date: 2026-12-12. Text is ready to paste into the template chapters.
Numbers that depend on a gate that has not run are written as targets and labelled as targets; no
measured value appears anywhere in these two chapters.

---

## Chapter 1 - Introduction

### 1.1 Background

A hospital runs on its information systems. Clinicians read records at the point of care, radiology
stores and retrieves images, the pharmacy checks interactions, and administration bills for what was
done. All of it depends on a directory service that decides who may see which record. When those
systems stop, care does not stop with them: it falls back to paper, previous results become
unreachable, and the department that needs an image most urgently is the one that cannot open it.

The threat follows the dependency. Ransomware operators target hospitals because downtime creates
pressure to pay, and because patient records hold value on their own. Verizon's breach reporting and
IBM's cost-of-breach study both place ransomware and credential abuse among the dominant patterns
against large organisations, and ENISA documents the same pattern across the European health sector
[1][2][3]. Regulation has tightened in parallel. Egypt's Personal Data Protection Law No. 151 of 2020
treats health data as sensitive, restricts transfer of personal data abroad, and requires breach
notification to the Personal Data Protection Centre [4].

This project designs, builds and tests a hybrid infrastructure for a modelled 250-bed hospital in New
Cairo with approximately 600 staff: on-premises identity and file services on Windows Server 2025, a
Linux clinical stack for the EMR and PACS, a segmented network enforced by pfSense, centralised
monitoring, and a cloud disaster-recovery site in Azure. The design assumes the network will be
attacked. Segmentation limits how far an intruder moves, monitoring makes the intrusion visible,
backups are stored in a form ransomware cannot delete, and recovery is measured against stated
targets rather than assumed.

### 1.2 Problem statement

The starting point is the one most small hospitals actually have:

- a flat network where clinical workstations, administrative clients, medical devices and servers
  share one broadcast domain, so any compromised endpoint can reach every server;
- no disaster recovery: the EMR and the file shares live on single servers, and the copies have never
  been restored;
- shared administrative accounts with no role-based access and no audit trail of who opened a record;
- no intrusion detection and no central log collection, so brute-force attempts and lateral movement
  are invisible;
- sensitive health data processed without the controls the privacy law expects, and backups that a
  ransomware event would delete along with the data.

The problem is to turn that starting point into a defensible hybrid design and to demonstrate, with
tests that can be inspected, that the design behaves as claimed. The demonstration matters as much as
the design: a segmented network that has never been probed and a backup that has never been restored
are intentions, not controls.

### 1.3 Objectives

1. Provide centralised identity, DNS, DHCP and file services on Windows Server 2025 with two domain
   controllers, Group Policy baselines and file screening.
2. Run the clinical stack on Ubuntu Server 24.04 LTS: OpenEMR with MariaDB on `emr01` in the server
   segment, Orthanc on `pacs01` in the medical segment, and a patient portal in the DMZ.
3. Build a cloud disaster-recovery site in Azure connected by a site-to-site IPsec tunnel, with
   MariaDB replication for the EMR and immutable object storage for backups.
4. Apply layered security: inter-VLAN firewall policy, Suricata intrusion detection, a Wazuh SIEM with
   file-integrity monitoring, host hardening on both operating systems, multi-factor authentication
   for remote access and application control on the clinical client.
5. Validate the design against stated recovery targets using nine documented scenarios with pass and
   fail criteria.
6. Govern the result with eight security policies mapped to ISO/IEC 27001:2022 Annex A and to the
   Egyptian privacy law, so that the technical design has an ownership and enforcement layer.

Targets, not results: the EMR recovery point objective is 15 minutes for replication and 24 hours for
the nightly dump, and the recovery time objective is one hour. Chapter 9 is where those become
measurements, and at the time of writing it reports targets.

### 1.4 Scope and limitations

**In scope.** Nine local virtual machines on VMware Workstation 17 (the firewall `fw01`, the domain
controllers `dc01` and `dc02`, the Ubuntu servers `emr01`, `pacs01`, `portal01` and `siem01`, and two
test clients), one Azure virtual machine for disaster recovery, the network segmentation that
separates them, the Ansible automation layer, eight security policies and nine test scenarios.

**Segmentation model.** Seven VLANs carry the lab: clinical (10.10.10.0/24), administration
(10.10.20.0/24), medical and PACS (10.10.30.0/24), DMZ (10.10.40.0/24), guest (10.10.50.0/24),
management (10.10.60.0/24) and servers (10.10.70.0/24), with the OpenVPN pool on 10.10.90.0/24 and
the Azure network on 172.16.0.0/16. Because VMware Workstation cannot tag 802.1Q frames, each VLAN is
a separate host-only virtual network and `fw01` holds one adapter per VLAN. The routing and filtering
model is identical to a tagged switch deployment; what is missing is switch-level capability, and
section 11.3 records that.

**Simulated.** Medical modalities are simulated with DICOM tooling rather than physical scanners,
wireless and switching are represented by virtual networks, and every clinical record is synthetic
(section 1.5).

**Constraints.** The build host has 15.9 GB of usable memory, so the nine virtual machines are
provisioned to 17.75 GB in total and run under a concurrency cap of 10.5 GB with a phased power
policy. Software is deliberately licensing-light: Windows Server 2025 Evaluation, an unactivated
Windows 11 Education client that still enforces application control, and Azure student credit. The
virtual disks sit on a consumer SSD. Each constraint has a compensating control recorded in the
limitations register.

### 1.5 Data used for testing

Two datasets are used, and they come from different places on purpose.

**Synthetic EMR records.** The electronic medical record is populated with Synthea, an open-source
synthetic patient generator published under Apache-2.0. The dataset in this project was generated on
2026-12-12 with release v4.0.0 on a Java 17 runtime, a fixed seed of 20261212 and a population of ten
patients. It produced 320 encounters, 4,103 observations, 263 conditions, 704 procedures, 89
medications and 151 immunisations across 18 CSV tables. Synthea derives its demographics from the US
Census, so the population is American in structure and does not represent an Egyptian patient
population; the report states that limitation rather than working around it. The generator, its
release, its runtime, the seed, the row counts and the SHA-256 of every file are recorded in
`team/data/data-manifest.md`, and the whole export can be regenerated from the committed seed.

**Medical images.** Imaging comes from the public LungCT-Diagnosis collection on The Cancer Imaging
Archive, licensed CC BY 3.0, which publishes de-identified computed tomography of the chest [5]. Two
series were taken, 24 and 34 images, 58 images in total and 30.6 MB uncompressed, fetched on
2026-12-12 through the archive's public programming interface. The archive's own subject identifiers
for the two series are R_172 and R_157, and the birth-date field is empty in all 58 files. The
collection holds 61 series and 4,682 images in total, so the subset is a sample and the report says
so.

**The two datasets are not linked.** Synthea produces records, not images, and the archive produces
images, not records. No synthetic patient in the EMR corresponds to a subject in the imaging
collection, and the report makes no claim that they do. This is the correction to the original
template sentence, which implied a single synthetic source for everything; the declaration in section
14 of the design package is written to match.

**No real patient data is used at any point.** Both datasets are public or generated, both are
hashed, and neither can be traced to a person.

---

## Chapter 2 - Requirements, assets, risks and legal framework

### 2.1 Functional requirements

| ID | Requirement | Implemented by |
|---|---|---|
| FR-1 | Central authentication and authorisation for staff and servers | Active Directory on `dc01` and `dc02`, organisational units per department, role groups rather than per-user rights |
| FR-2 | Name resolution and address assignment for the client VLANs | AD-integrated DNS; DHCP on `dc01` reached through a relay on the firewall |
| FR-3 | Departmental file services with ransomware screening | `dc02` file shares with File Server Resource Manager screening and access-based enumeration |
| FR-4 | Electronic medical record with a database | OpenEMR 7.x with MariaDB on `emr01`, server segment, HTTPS only |
| FR-5 | Medical image archive reachable from the medical segment | Orthanc with DICOMweb on `pacs01`, DICOM on TCP 4242 (`D-01`), AE-title allow-list, TLS |
| FR-6 | Patient portal isolated from the internal network | nginx reverse proxy on `portal01` in the DMZ, published path `/portal/` (`D-02`) |
| FR-7 | Remote clinical access | OpenVPN on `fw01` with per-user TOTP multi-factor authentication |
| FR-8 | Disaster recovery for the EMR | MariaDB replication from `emr01` to `cloud-dr` over the site-to-site tunnel, plus a nightly encrypted dump to immutable storage |
| FR-9 | Detection and central logging | Suricata on six interfaces, Wazuh manager on `siem01` with agents on servers and clients, syslog from the Linux hosts |
| FR-10 | Repeatable builds | Four Ansible playbooks on `siem01` as the control node |
| FR-11 | Controlled administrative access to PACS | Radiology staff authorised through the AD group `GRP-Radiology` (`D-03`) |

### 2.2 Non-functional requirements

| ID | Requirement | Target and how it is judged |
|---|---|---|
| NFR-1 | Segmentation is deny-by-default | Every inter-VLAN flow is listed in the firewall matrix with its port; unlisted flows are blocked and logged. Judged by the deny-and-log test in Gate 1 |
| NFR-2 | EMR recovery point | 15 minutes through replication, 24 hours through the nightly dump. Judged by the timed scenarios 7 and 8 |
| NFR-3 | EMR recovery time | 1 hour to a serving replica. Judged by scenario 7 |
| NFR-4 | Directory recovery | 30 minutes, from the second domain controller or System State |
| NFR-5 | Monitoring coverage | Every server and client reports to the SIEM; a missing agent is a finding, not a gap in coverage |
| NFR-6 | Auditability of record access | Application audit records for EMR access forwarded to the SIEM |
| NFR-7 | Backup immutability | Objects cannot be deleted or altered for 365 days, verified by a deletion attempt |
| NFR-8 | Reproducibility | Any host can be rebuilt from the runbook and the Ansible playbooks without undocumented steps |
| NFR-9 | Operability on the available hardware | The full build runs inside 10.5 GB of concurrent memory with a documented power schedule |
| NFR-10 | Documentation traceability | Every control in Chapter 10 maps to an implementation step and to a test that can be inspected |

### 2.3 Assets

| Asset | Where it lives | Why it matters |
|---|---|---|
| Patient records | OpenEMR and MariaDB on `emr01`; replica on `cloud-dr` | The record of care; sensitive personal data by definition |
| Medical images | Orthanc on `pacs01` | Diagnostic evidence; high volume, long retention |
| Identity data | Active Directory on `dc01` and `dc02` | Compromise here compromises everything that trusts it |
| File shares | `dc02` | Departmental working data and the ransomware target of choice |
| Patient portal | `portal01` in the DMZ | The only internet-facing service |
| Network configuration | `fw01` | Firewall policy, VPN, DHCP relay and intrusion detection in one device |
| Backup copies | Azure Blob, immutable | The last line of defence, and worthless if it can be deleted |
| Monitoring data | `siem01` | The record of what happened, needed for investigation and for the report |
| Credentials and keys | Password vault, GPG keys held on premises | Compromise bypasses every technical control above |
| Runbooks and configuration | This repository | The ability to rebuild rather than improvise |

### 2.4 Risk register

| ID | Risk | Likelihood | Impact | Mitigation | Chapter |
|---|---|---|---|---|---|
| R1 | Ransomware encrypts clinical data | High | Critical | Segmentation, immutable backups, file screening | 3, 4, 7, 8 |
| R2 | Staff member reads records they have no reason to read | High | High | Role-based access, audit records, SIEM alerts | 5, 7 |
| R3 | Unpatched medical device is compromised | High | High | Dedicated medical VLAN, restricted egress | 3, 7 |
| R4 | Power or hardware failure takes the site down | Medium | Critical | Second domain controller, cloud DR | 4, 6 |
| R5 | Credentials are stolen and reused | Medium | High | Multi-factor authentication, lockout policy, monitoring | 4, 7 |
| R6 | Cloud or VPN outage during recovery | Low | Medium | Local backups stay primary | 6, 8 |
| R7 | Lateral movement from user VLANs to servers | High | High | Dedicated server VLAN, inter-VLAN policy, host firewalls | 3, 7 |
| R8 | Segmentation blinds the monitoring | Medium | High | Restricted agent telemetry ports from every VLAN, daily agent check | 3, 7 |
| R9 | EMR data loss beyond the 15-minute point | Medium | Critical | Replication to `cloud-dr` plus encrypted dump to immutable storage | 5, 6, 8 |
| R10 | Dual-role `dc02` widens the blast radius | Medium | High | File screening, hardened policy, no interactive logon on the domain controller role | 4, 11 |
| R11 | Wrong Windows edition blocks application control | Medium | Medium | Edition check before the build, Enterprise evaluation as fallback | 4, 9 |
| R12 | Cloud credit expires or egress costs grow | Low | Medium | Local backups primary, lifecycle rules and cost alerts | 6, 8 |
| R13 | PACS is reached without authorisation | High | High | Orthanc authentication, AE-title allow-list, VLAN isolation, file-integrity monitoring | 3, 5, 7 |

### 2.5 Legal and regulatory framework

Three frameworks shape the design, and one question is deliberately left open.

**Egypt Personal Data Protection Law No. 151 of 2020.** The Law treats health data as sensitive,
requires a lawful basis and explicit consent for sensitive processing, imposes security obligations on
the controller, requires notification of a breach to the Personal Data Protection Centre within 72
hours under Article 7, and restricts transferring personal data outside Egypt except under the
conditions and permits the Law and its Executive Regulations set out in Articles 14 to 16 [4]. The
English translations used here are secondary sources; the official Arabic text is authoritative and
has not been obtained, so the report cites the Law and its secondary translations rather than quoting
article wording as settled.

**ISO/IEC 27001:2022 Annex A.** The eight security policies in Chapter 10 are structured against the
2022 Annex A control set, so that each policy statement names the control it implements.

**HIPAA Security Rule.** The administrative, physical and technical safeguard categories are used as
an alignment reference for the clinical policies, not as an applicable jurisdiction.

**What this project actually does about cross-border flow.** The design places a MariaDB replica and
immutable backups in Azure in the `spaincentral` region, with client-side encryption for exports and
keys held on premises (`D-04`). The only data in the lab is synthetic or public, so nothing personal
crosses a border in this build. Whether the same architecture would require a permit for real patient
data is a legal question; a legal opinion on cross-border data flow is outside the scope of this
report and would need review before any real patient data were placed in the cloud site.

### 2.6 Data licensing and attribution

**LungCT-Diagnosis, The Cancer Imaging Archive.** Licensed CC BY 3.0 and subject to the TCIA Data
Usage Policy and Restrictions. Attribution is required, and the citation is Grove et al. (2015) as
published by the archive [5]. The two series used are recorded with their identifiers, their image
counts and the SHA-256 of every file, so the exact material can be identified and re-fetched. No head
or neck series is included.

**Synthea.** Apache-2.0, with the release, runtime and seed recorded so the dataset can be
regenerated rather than merely cited [6].

**Attribution in the report.** Both datasets are named in the declaration, in section 1.5 and in the
reference list. Neither is presented as the other: the EMR records are synthetic and generated, the
images are public and de-identified, and the report never describes the images as Synthea output.

---

## References

[1] IBM, *Cost of a Data Breach Report 2026*. [Online]. Available: https://www.ibm.com/reports/data-breach. Accessed: 2026-12-12.

[2] Verizon, *2026 Data Breach Investigations Report*. [Online]. Available: https://www.verizon.com/business/resources/reports/dbir/. Accessed: 2026-12-12.

[3] ENISA, *Health Threat Landscape*, 2023. [Online]. Available: https://www.enisa.europa.eu/publications/health-threat-landscape. Accessed: 2026-12-12.

[4] Arab Republic of Egypt, *Personal Data Protection Law No. 151 of 2020*. English translations consulted: Association of Corporate Counsel, https://www.acc.com/sites/default/files/program-materials/upload/Data%20Protection%20Law%20-%20Egypt%20-%20EN%20-%20MBH.PDF, and Andersen Egypt, https://eg.andersen.com/wp-content/uploads/2025/06/Law-No.-151-OF-2020.pdf. Accessed: 2026-12-12. The official Arabic text in the Official Gazette is authoritative and remains to be obtained.

[5] O. Grove et al., "Data from: Quantitative computed tomographic descriptors associate tumor shape complexity and intratumor heterogeneity with prognosis in lung adenocarcinoma," The Cancer Imaging Archive, 2015. [Online]. Available: https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX. Licence: CC BY 3.0. Accessed: 2026-12-12.

[6] Synthea project, *synthetichealth/synthea*, release v4.0.0, Apache-2.0. [Online]. Available: https://github.com/synthetichealth/synthea. Accessed: 2026-12-12.

[7] MITRE Corporation, "Synthea Synthetic Data Overview." [Online]. Available: https://mitre.github.io/fhir-for-research/modules/synthea-overview. Accessed: 2026-12-12.

[8] ISO/IEC 27001:2022, *Information security, cybersecurity and privacy protection - Information security management systems - Requirements*.

[9] CIS Benchmarks, Windows Server 2025 and Ubuntu 24.04 LTS. [Online]. Available: https://www.cisecurity.org/cis-benchmarks. Accessed: 2026-12-12.

[10] Project documents: design package (`report/A-design-package.md`), test plan (`report/C-test-plan.md`), security policies (`report/D-policies.md`), decision register (`report/DECISIONS.md`) and data manifest (`team/data/data-manifest.md`).
