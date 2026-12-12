# Data manifest

Owner: Mahmoud Khaled. Last updated: 2026-12-12.

This manifest records the source, version, licence, parameters and hashes of every dataset the
laboratory environment uses. Both datasets were generated or fetched on 2026-12-12 on a Linux
workstation; the commands are in [`generate-data.sh`](generate-data.sh) and every hash is in
[`hashes-sha256.txt`](hashes-sha256.txt). No value below is estimated: each one was read from the
tool that produced it or from the archive that served it.

## 1. Synthea - synthetic EMR records

| Field | Value |
|---|---|
| Tool | Synthea, synthetic patient generator (`synthetichealth/synthea`) |
| Release | `v4.0.0`, published 2026-03-05, asset `synthea-with-dependencies.jar` |
| Artifact SHA-256 | `ed43c20ad40ba5c3bc724503a5af032715fe3c491620b766148e7c2361e6ecc1` |
| Runtime | Eclipse Temurin JDK `17.0.21.1+2` (Synthea v4.0.0 requires JDK 17 or later) |
| Runtime artifact SHA-256 | `0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4` |
| Generation date | 2026-12-12 |
| Seed | `20261212` |
| Command | `java -jar synthea-with-dependencies.jar -p 10 -s 20261212 --exporter.csv.export=true --exporter.fhir.export=false --exporter.hospital.fhir.export=false --exporter.practitioner.fhir.export=false` |
| Licence | Apache-2.0, read from the repository metadata of `synthetichealth/synthea` on 2026-12-12 |
| Population model | US Census demographics; the default population is US-based and is not representative of Egypt |
| Patients | 10 |
| Output | 18 CSV tables, 2.7 MB, committed under `synthea/csv/` |
| Run log | `synthea/synthea-run.log`, committed |
| Intended use | Load into `emr01` (OpenEMR + MariaDB, VLAN 70) for demonstration only |

Patient identifiers in the export:

| # | Synthea patient UUID |
|---|---|
| 1 | `940a7f0f-05e4-0cfb-31f3-2a286e86d601` |
| 2 | `b3c3a0d8-d868-888a-1e05-53b8bd682ddf` |
| 3 | `f76f07a0-c9e5-de64-671f-c1cf82e2aa25` |
| 4 | `f5f777c5-7076-c873-3c2d-055e42a6e16e` |
| 5 | `5ce6278b-e984-d727-6479-c3d920b7c510` |
| 6 | `424580bb-43a4-65a3-78f7-82070d5074eb` |
| 7 | `344e88d9-fb41-59d8-46b8-96ffa4cd737f` |
| 8 | `5f173ec4-16c7-1e21-7b52-18366cc984ab` |
| 9 | `b49ac07a-ef72-1123-88ff-240ff7e05b4f` |
| 10 | `b6c6ca4f-4821-29fc-a2cd-dd09cf66bfa5` |

Row counts in the export (data rows after the header), read from the files themselves:

| Table | Rows | Table | Rows |
|---|---|---|---|
| `patients.csv` | 10 | `medications.csv` | 89 |
| `encounters.csv` | 320 | `procedures.csv` | 704 |
| `observations.csv` | 4,103 | `conditions.csv` | 263 |
| `immunizations.csv` | 151 | `allergies.csv` | 33 |
| `claims.csv` | 409 | `claims_transactions.csv` | 3,356 |
| `payer_transitions.csv` | 366 | `careplans.csv` | 25 |
| `organizations.csv` | 38 | `providers.csv` | 38 |
| `supplies.csv` | 36 | `imaging_studies.csv` | 15 |
| `payers.csv` | 10 | `devices.csv` | 7 |

`imaging_studies.csv` is Synthea's own metadata about imaging orders; it contains no DICOM and is not
a substitute for the images in section 2.

## 2. LungCT-Diagnosis - public anonymised DICOM for Orthanc

| Field | Value |
|---|---|
| Collection | LungCT-Diagnosis, The Cancer Imaging Archive (TCIA) |
| DOI / collection page | `https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX` (resolves to `https://www.cancerimagingarchive.net/collection/lungct-diagnosis/`) |
| Licence | CC BY 3.0, with the TCIA Data Usage Policy and Restrictions; licence file kept as `dicom/TCIA-LICENSE.txt` |
| Citation | Grove O, et al. (2015). "Data from: Quantitative computed tomographic descriptors associate tumor shape complexity and intratumor heterogeneity with prognosis in lung adenocarcinoma." The Cancer Imaging Archive. |
| Collection size (per TCIA) | 61 series, 4,682 images, 2,469,159,104 bytes |
| Download date | 2026-12-12 |
| Download method | TCIA public REST API, `getImage?SeriesInstanceUID=<uid>&format=zip`, no account or token; series records from `getSeries?Collection=LungCT-Diagnosis` |
| Series taken | 2 of 61, the two smallest series in the collection |
| Images delivered | 58 |
| Bytes delivered | 30,587,304 uncompressed (17,058,072 as the two archives TCIA served) |
| Intended use | Import into Orthanc on `pacs01` (VLAN 30, TCP 4242 per `D-01`); not linked to any Synthea patient |

Series records as delivered (`dicom/tcia-series-metadata.json`):

| Series Instance UID | Images | Bytes | Modality | Study Instance UID | Study date |
|---|---|---|---|---|---|
| `1.3.6.1.4.1.14519.5.2.1.4320.5030.152764849009261863696583153323` | 24 | 12,655,296 | CT | `1.3.6.1.4.1.14519.5.2.1.4320.5030.488834349971731413942494730899` | 1997-04-28 |
| `1.3.6.1.4.1.14519.5.2.1.4320.5030.290915713367311700984841434979` | 34 | 17,932,008 | CT | `1.3.6.1.4.1.14519.5.2.1.4320.5030.326993896661830458453159861347` | 1997-04-07 |

Archive SHA-256: series 1 `7223cbb4d7a004ef0065828140c31e99125abf32d0fec5a435c20a7cafdccb9b`,
series 2 `712a4d555b9ea0f626d5791a9d94ff99b6e4408829f23ff7765fa9e57ec9fb82`. Per-image SHA-256 for
all 58 files is in `hashes-sha256.txt`.

De-identification, checked with pydicom 3.0.2 against all 58 files: subject identifier `R_172` in
series 1 and `R_157` in series 2, `PatientBirthDate` empty, no personal name present, 512x512
pixels, Siemens scanner, slice thickness 5 mm and 4 mm respectively. The images are CT of the chest;
no head or neck series is included.

The images are not stored in this repository. `generate-data.sh` fetches both series again and
verifies the SHA-256 above, which is what makes the omission harmless.

## 3. Handoff to the EMR and PACS build (Gate 3)

| Item | Value |
|---|---|
| Expected EMR import | 10 patients, 320 encounters, 4,103 observations, 263 conditions, 704 procedures, 89 medications |
| Expected DICOM import | 58 images in 2 series, 30,587,304 bytes |
| Files for the EMR | `synthea/csv/*.csv` in this repository |
| Files for the PACS | `dicom/series-1.zip` and `dicom/series-2.zip`, re-fetched with `generate-data.sh` |
| Observed import counts | Not recorded yet. Gate 3 (EMR and PACS import on the final lab) has not run, so the observed counts stay empty until it does; the expected counts above come from the files themselves and are not a measurement. |
| Import script | [`import-gate3.sh`](import-gate3.sh). `emr` loads every CSV into a `synthea_raw` schema and prints the row count per table; `patients` prints the OpenEMR registration list with `PAT-VIP-001` first; `pacs` uploads the images to Orthanc over DICOMweb and prints the archive's own statistics. The Orthanc password is read from `ORTHANC_PASS`, so no secret is stored here. |

## 4. What this manifest does not claim

- It does not claim that either dataset has been imported anywhere. The import is Gate 3 and it has
  not run.
- It does not claim that the Synthea population resembles an Egyptian patient population; it does
  not, by construction.
- It does not claim the DICOM images belong to the same patients as the EMR records. They do not:
  Synthea produces records, TCIA supplies images, and the two are deliberately unlinked.
