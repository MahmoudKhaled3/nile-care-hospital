# NileCare — Chapters 1–2 (DRAFT v0.1, English)

**Status:** Draft prepared from the action plans only. Project-specific facts not present in the plans are marked `[PENDING: ...]`. Nothing in this draft is a test result. Do not present any figure as measured until the owning team supplies the evidence.

---

## Chapter 1 — Introduction

### 1.1 Background

NileCare is a clinical information-systems project that combines an electronic medical record (EMR), a picture archiving and communication system (PACS) for medical imaging, a patient-facing portal, and a security monitoring stack on a segmented network. The target environment is built on on-premises virtual machines and a cloud disaster-recovery (DR) site. The current design includes:

- **EMR:** OpenEMR with MariaDB on `emr01` (VLAN 70).
- **PACS:** Orthanc DICOM server on `pacs01` (VLAN 30).
- **Patient portal:** `portal01` (VLAN 40).
- **Directory services:** Windows Active Directory domain controllers `dc01` and `dc02`, with the domain-join of Linux hosts through SSSD.
- **Network security:** pfSense firewall with Suricata intrusion detection.
- **Security monitoring:** Wazuh manager and agents on `siem01` (management address `10.10.60.21`).
- **Cloud DR:** an Azure virtual network hosting a DR replica, with an IPsec tunnel to the on-premises firewall `[PENDING: Azure region and tunnel endpoint]`.

`[PENDING: one or two sentences on the health facility or organisation the system serves, and the reason the project exists.]`

### 1.2 Problem Statement

Healthcare information systems hold sensitive personal and clinical data, and they must remain available for care delivery. A single design must therefore address three concerns at once: confidentiality of records, integrity of clinical and imaging data, and availability through backup, replication and tested restoration.

The project addresses this by:

1. Separating EMR records and PACS images into distinct network zones.
2. Monitoring hosts and network traffic centrally.
3. Replicating EMR data to a DR site and taking encrypted backups.

`[PENDING: state the specific gap the project closes, using the organisation's own requirements document.]`

### 1.3 Objectives

- O1: Deploy the EMR and PACS services on segregated VLANs with documented firewall rules.
- O2: Integrate the hosts with Active Directory and centrally collect logs and alerts in Wazuh.
- O3: Establish MariaDB replication from `emr01` to a cloud DR replica, with a stated recovery point objective (replication target: 15 minutes; nightly dump: 24 hours).
- O4: Demonstrate restoration from backup, with measured recovery time.

`[PENDING: confirm objectives against the signed project brief. Do not add recovery-time values until Gate 6 measurements exist.]`

### 1.4 Scope

**In scope:** the on-premises lab network, the EMR, PACS and portal services, the Linux and Windows hosts listed above, the Wazuh monitoring stack, and the Azure DR replica.

**Out of scope:** `[PENDING: list explicitly, e.g. production patient data, real clinical workflows, third-party integrations.]`

### 1.5 Data Used for Testing

All clinical data used for testing is synthetic or public. The current project dataset package is maintained under **Mahmoud Khaled** in the [project data README](../data/README.md) and [data manifest](../data/data-manifest.md). The source handoff folder is [available on Google Drive](https://drive.google.com/drive/folders/1ph-r5UQI6AcjxtiWX7ONa8EcFJGpLInh).

| Dataset | Contents | Version / source | Licence and provenance |
|---|---|---|---|
| Synthetic EMR records | 10 synthetic patients; 320 encounters; 4,103 observations; 263 conditions; 704 procedures; 89 medications; 151 immunisations across 18 CSV tables. | Synthea v4.0.0; seed 20261212; generated 2026-12-12 with Eclipse Temurin JDK 17.0.21.1+2. | Apache-2.0. Synthea uses US Census demographics; its default population is US-based and is not representative of Egypt. |
| TCIA CT images | 58 CT images from two LungCT-Diagnosis series: subject R_172 (24 images) and subject R_157 (34 images). | The Cancer Imaging Archive (TCIA); DOI 10.7937/K9/TCIA.2015.A6V7JIWX. | CC BY 3.0. The images were de-identified by TCIA before publication, not by this project. The images belong to no Synthea patient and must not be joined to one. |

The Synthea records and TCIA images are separate datasets. Synthea produces EMR records only; it does not produce DICOM images. Synthea's `imaging_studies.csv` contains metadata about Synthea imaging orders, not DICOM images, and is not a substitute for the TCIA images. **Observed import counts** for `emr01` and `pacs01` are **MISSING**: Gate 3 has not run, so the package totals above are not observed import results.

---

## Chapter 2 — Requirements, Assets, Risks and Legal Framework

### 2.1 Functional Requirements

| ID | Requirement | Owner | Evidence |
|---|---|---|---|
| FR-1 | EMR accessible to authorised clinical users from the clinical VLAN | Youssef / Mahmoud | `[PENDING]` |
| FR-2 | PACS stores and serves DICOM objects from the imaging VLAN | Youssef | `[PENDING]` |
| FR-3 | Portal reachable from the portal VLAN only through approved paths | Youssef / Mahmoud | `[PENDING]` |
| FR-4 | Logs and alerts from hosts reach Wazuh | Shaker | `[PENDING]` |
| FR-5 | EMR database replicates to the cloud DR site | Youssef / Ibrahim | `[PENDING]` |
| FR-6 | Backups are encrypted and restorable | Youssef / Shaker | `[PENDING]` |

### 2.2 Non-Functional Requirements

- **Availability:** replication lag target and nightly backup window `[PENDING: confirm from requirements]`.
- **Confidentiality:** no real patient data in the lab; secrets stored in a vault, never in Git.
- **Recovery:** RPO 15 minutes for replication; RPO 24 hours for nightly dump. RTO values are `[PENDING — measured at Gate 6 only]`.

### 2.3 Assets

| Asset | Location | Sensitivity |
|---|---|---|
| EMR database | `emr01` / MariaDB | High (clinical records) |
| DICOM archive | `pacs01` / Orthanc | High (imaging) |
| Directory and credentials | `dc01`, `dc02` | Critical |
| Backups | On-premises and cloud DR storage | High |
| Security logs | `siem01` (Wazuh) | Medium to high |

### 2.4 Risks

| ID | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R-1 | Misconfigured firewall rules expose EMR or PACS | `[PENDING]` | High | Rule review against Deliverable A; tested denials |
| R-2 | Replica or backup copies personal data outside Egypt (see 2.5) | `[PENDING]` | High | Legal review; data-location decision before Gate 4 |
| R-3 | Backup exists but cannot be restored | `[PENDING]` | High | Restoration exercise before PASS (Gate 6) |
| R-4 | Secrets committed to Git | `[PENDING]` | High | Vault placeholders such as `<SET-IN-VAULT>`; pre-commit check |
| R-5 | Synthetic data mistaken for representative of Egyptian patients | Low | Medium | Statement in Chapter 1.5 |

### 2.5 Legal Framework

**Egypt — Personal Data Protection Law No. 151 of 2020.**

Based on a secondary summary of the law (Andersen, *Law No. 151 of 2020*, English translation; checked against the law's text in only part), the following provisions are relevant:

- **Article 14:** transfer of personal data collected or prepared for processing to a foreign country is restricted.
- **Article 15:** certain exceptions apply, including explicit consent of the data subject and specified cases such as medical care.
- **Article 16:** making personal data available to a controller or processor outside Egypt requires a licence from the Personal Data Protection Center, subject to conditions.

`[VERIFY — Article numbers and wording must be checked against the Official Gazette text before this section is final. Penalties and executive regulation references are not included until verified. The executive regulations were issued by Ministerial Decree No. 816 of 2025 according to the same secondary source.]`

**Consequence for this design:** the Azure DR replica and any offsite backup copy may constitute a transfer abroad if they hold personal data. This must be decided with legal counsel before the replication and backup gates are passed. The report must not describe a legal obligation as settled until it is verified.

### 2.6 Data Licensing and Attribution

- **Synthea:** Apache-2.0. The project dataset uses Synthea v4.0.0 with seed 20261212.
- **LungCT-Diagnosis (TCIA):** CC BY 3.0. DOI: https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX. The images were de-identified by TCIA before publication, not by this project. The images belong to no Synthea patient and must not be joined to one.

---

## References (IEEE style, draft)

[1] O. Grove *et al.*, "Data from: Quantitative computed tomographic descriptors associate tumor shape complexity and intratumor heterogeneity with prognosis in lung adenocarcinoma," The Cancer Imaging Archive, 2015. [Online]. Available: https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX. Accessed: `[PENDING: access date]`. Licence: CC BY 3.0.

[2] MITRE Corporation, "Synthea Synthetic Data Overview," *FHIR for Research*. [Online]. Available: https://mitre.github.io/fhir-for-research/modules/synthea-overview. Accessed: `[PENDING]`.

[3] Synthea project, *synthetichealth/synthea*, version v4.0.0, licensed Apache-2.0. [Online]. Available: https://github.com/synthetichealth/synthea. Accessed: `[MISSING: access date]`.

[4] Arab Republic of Egypt, "Law No. 151 of 2020 on the Protection of Personal Data." `[PENDING: Official Gazette reference and link to official text]`

[5] `[PENDING: Shaker's list of Wazuh, OpenEMR, Orthanc and Azure references]`
