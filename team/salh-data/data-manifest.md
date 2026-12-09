# Data manifest — Mahmed Salh (draft, 2026-12-09)

Purpose: record the source, licence, version, hash and intended use of every dataset before it is handed to Youssef. No real patient data is used. Nothing below is a measured result until the value is filled from the actual files.

## 1. Synthea (EMR demonstration data)

| Field | Value |
|---|---|
| Tool | Synthea, synthetic patient generator (`synthetichealth/synthea`) |
| Version / tag used | `<PENDING>` (latest versioned release seen: v4.0.0, requires JDK 17+) |
| Commit or release hash | `<PENDING>` |
| Java version used | `<PENDING>` |
| Generation date | `<PENDING>` |
| Seed | `<PENDING>` |
| Generation command | `<PENDING>` |
| Licence | `<VERIFY>` (not confirmed from the repository in this draft) |
| Default population | US-based (US Census), not representative of Egypt (MITRE Synthea overview) |
| Patients in package | `<PENDING>` |
| Files in package and SHA-256 | `<PENDING>` |
| Intended use | Load into `emr01` (OpenEMR/MariaDB) for demonstration only |

## 2. LungCT-Diagnosis (DICOM imaging data for Orthanc)

| Field | Value |
|---|---|
| Collection | LungCT-Diagnosis, The Cancer Imaging Archive (TCIA) |
| DOI / URL | https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX (redirects to cancerimagingarchive.net collection page) |
| Licence | CC BY 3.0 (https://creativecommons.org/licenses/by/3.0/) |
| Terms | TCIA Data Usage Policy and Restrictions |
| Citation | Grove O, et al. (2015). "Data from: Quantitative computed tomographic descriptors associate tumor shape complexity and intratumor heterogeneity with prognosis in lung adenocarcinoma." The Cancer Imaging Archive. |
| Collection size (per TCIA page) | 61 subjects, 61 studies, 61 series, 4,682 images; CT modality |
| Head/neck restriction | None stated on the collection page |
| Download date | `<PENDING>` |
| Download tool | `<PENDING>` |
| Subject / study IDs delivered | `<PENDING>` |
| Files / images delivered | `<PENDING>` |
| Archive SHA-256 | `<PENDING>` |
| Intended use | Import into Orthanc on `pacs01`; not linked to any Synthea patient |

## 3. Handoff to Youssef

| Item | Value |
|---|---|
| Expected EMR import count (from files actually handed over) | `<PENDING>` |
| Expected DICOM import count (from files actually handed over) | `<PENDING>` |
| Observed import count (reported by Youssef after validation) | `<PENDING>` |
| Safe file path or transfer method | `<PENDING>` |

Note: Synthea produces EMR records only. The DICOM images are not Synthea output and must not be described as such.
