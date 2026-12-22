# Patient and imaging dataset manifest — Mahmoud Khaled

**Project dataset documentation attribution:** Mahmoud Khaled

**Source folder:** [Google Drive dataset folder](https://drive.google.com/drive/folders/1ph-r5UQI6AcjxtiWX7ONa8EcFJGpLInh)

The `MANIFEST.md` in the source folder is the authoritative file-level record. It contains the per-file SHA-256 hashes, licence and provenance wording, and the intended repository destination for each file. Keep that file with the source package; do not invent or reconstruct hashes or file paths from this summary.

## Synthea synthetic EMR dataset

| Field | Value |
|---|---|
| Generator | Synthea |
| Version | v4.0.0 |
| Seed | 20261212 |
| Patients | 10 synthetic patients |
| Encounters | 320 |
| Observations | 4,103 |
| Conditions | 263 |
| Procedures | 704 |
| Medications | 89 |
| CSV tables | 18 |
| Licence | Apache-2.0 |

## TCIA CT image dataset

| Field | Value |
|---|---|
| Collection | LungCT-Diagnosis, The Cancer Imaging Archive (TCIA) |
| DOI | https://doi.org/10.7937/K9/TCIA.2015.A6V7JIWX |
| Licence | CC BY 3.0 |
| Subject R_172 | 24 CT images |
| Subject R_157 | 34 CT images |
| Total | 58 CT images |
| De-identification and provenance | These are TCIA's images, de-identified by TCIA and not by us. |
| Relationship to Synthea | They belong to no Synthea patient. |

## Repository handling and outstanding verification

- Do not commit DICOM bytes to Git. Keep the image files in the referenced source folder and use the folder reference for their location.
- Keep the per-image SHA-256 hashes in the source folder's `MANIFEST.md`; this Git file intentionally does not duplicate or invent them.
- The source folder contains 18 CSV tables. Their exact filenames and repository destinations are specified in the source `MANIFEST.md`. **CSV file placement in this repository is not completed by this documentation-only update**, because the Drive folder could not be read in this session.
- Java runtime version: **MISSING** from the dataset details available for this update.
- Generation timestamp: **MISSING** from the dataset details available for this update.
- Observed EMR and PACS import counts: **MISSING** until confirmed from the target systems' import logs.
- The full licence and provenance wording must be taken verbatim from the source folder's `MANIFEST.md`; the licence identifiers and provenance statements above reflect the dataset details supplied for this update.

