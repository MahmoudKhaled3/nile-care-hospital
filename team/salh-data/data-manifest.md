# Data manifest — Mahmed Salh (2026-12-12)

Purpose: record source, licence, version, hash and intended use of every dataset before handoff to Youssef. No real patient data is used.

## 1. Synthea (EMR demonstration data)

| Field | Value |
|---|---|
| Tool | Synthea synthetic patient generator, `synthetichealth/synthea` |
| Source commit | `0857400eacbecc5a67c7d05740efa227d22db39` (2026-11-25 09:29:16 -0500) |
| Java used | OpenJDK 25.0.5 (Temurin) |
| Build | `./gradlew build check test` then `./gradlew shadowJar`. Build succeeded. Tests: 686 run, 2 failed (`CustomFHIRPathResourceGeneratorR4Test.testExtensionOnPrimitive`, `RIFExporterLocaleTest.datesAreWrittenTheSameInEveryLocale`), 6 skipped. Failures are date/locale related and were not investigated further. |
| Generation command | `./run_synthea -s 12345 -p 25` |
| Seed | 12345 |
| Generation date | 2026-12-10 (session log) |
| Population setting | 25 (`-p`), location Massachusetts |
| Records generated | 31 total: 25 alive, 6 deceased. The `-p 25` value is the number of living patients, not the total records. |
| Output files | 34 files under `output/` |
| Hash list | `synthea-sha256.txt`, 34 lines. SHA-256 of the list file: `fd8238d222ad3446f149ac5c291d830f32df0054663fd18f405dc8142c51d07f` |
| Licence | Apache License 2.0 (verified from the repository `LICENSE` file, 2026-12-12) |
| Default population | US-based (US Census), not representative of Egypt |
| Intended use | Import into `emr01` (OpenEMR/MariaDB) for demonstration only |

## 2. LungCT-Diagnosis (DICOM images for Orthanc)

| Field | Value |
|---|---|
| Collection | LungCT-Diagnosis, The Cancer Imaging Archive (TCIA) |
| DOI | https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX |
| Licence | CC BY 3.0 |
| Terms | TCIA Data Usage Policy and Restrictions |
| Citation | Grove O, et al. (2015). "Data from: Quantitative computed tomographic descriptors associate tumor shape complexity and intratumor heterogeneity with prognosis in lung adenocarcinoma." The Cancer Imaging Archive. |
| Collection size (TCIA page) | 61 subjects, 61 studies, 61 series, 4,682 images |
| Tool | TCIA Data Retriever 1.23.1-20261119 |
| Manifest used | `TCIA_LungCT-Diagnosis_06-22-2015.tcia` (downloaded from TCIA collection page) |
| Download directory | `LungCT-DICOM` |
| Download result | 61 of 61 series completed, 0 failed |
| Download date and time | 2026-12-12, last file written 07:32 (UTC-10:00). Folder timestamps: `lungct_diagnosis/` 06:11:52, `metadata/` 07:32:40. |
| Download summary discrepancy | The Retriever summary shows 35.3 MB downloaded in 00:20, which does not match 2.4 GB on disk. The cause is not confirmed. The file count and size on disk are verified below. |
| Files on disk | 4,686 total: 4,682 DICOM images + 4 metadata files (`metadata/metadata.csv` and three `references.*` files) |
| Size on disk | 2.4 GB (`du -sh`); TCIA page lists 2.47 GB |
| Hash list | `LungCT-sha256.txt`, 4,686 lines. SHA-256 of the list file: `56fa00b84aaeceb4f785eeec0920c75617954a96d98681278a2629ee3fdd7b52` |
| Head/neck restriction | None stated on the TCIA collection page. `grep -ci "head\|neck"` on `metadata/metadata.csv` returns 0. Image content was not checked individually. |
| Subject IDs | 61 unique `PatientID` values, listed in `LungCT-subject-ids.txt` (matches TCIA's 61 subjects) |
| Intended use | Import into Orthanc on `pacs01`. Not linked to any Synthea patient. |

Note: a copy of the same collection exists in a Google Drive folder owned by mahmoud.khaled.ict (uploaded 10 Dec). That copy was not used as the source for this manifest. The TCIA download above is the source.

## 3. Handoff to Youssef

| Item | Value |
|---|---|
| Expected EMR records | 25 living patients (31 records including deceased), Synthea output above |
| Expected DICOM images | 4,682 |
| Observed import counts (Youssef to report after validation) | `<PENDING>` |
| Transfer method | `<PENDING: safe path or transfer method agreed with Youssef>` |

Note: Synthea produces EMR records only. The DICOM images are not Synthea output and are not linked to Synthea patients.
