# Source and compliance review log

Owner: Mahmoud Khaled. Last updated: 2026-12-12.

Every factual and legal claim the report makes about data sources, licensing and privacy law is
checked here, one row per claim, with the source it was checked against and what is still open. A row
marked `PENDING` is a claim the report must not present as settled.

| # | Claim in the report | Checked against | Result | Status |
|---|---|---|---|---|
| 1 | LungCT-Diagnosis is published by The Cancer Imaging Archive under CC BY 3.0 | TCIA collection page, reached through the DOI | Title, licence (CC BY 3.0), TCIA Data Usage Policy and Restrictions, and the citation (Grove et al., 2015) all present. The DOI `10.7937/K9/TCIA.2015.A6V7JIWX` resolves to `cancerimagingarchive.net/collection/lungct-diagnosis/` | Verified 2026-12-12 |
| 2 | The collection holds 61 series, 4,682 images | TCIA REST API `getSeries?Collection=LungCT-Diagnosis` | 61 series, 4,682 images, 2,469,159,104 bytes | Verified 2026-12-12 |
| 3 | No head or neck series is included in the images used | The 58 delivered images, read with pydicom | All 58 are chest CT, 512x512, Siemens; the two series carry TCIA subject identifiers `R_172` and `R_157` and an empty birth-date field | Verified 2026-12-12 |
| 4 | Synthea is open-source and its output is synthetic | `synthetichealth/synthea` repository metadata and release list | Licence Apache-2.0; release `v4.0.0` published 2026-03-05 with the `synthea-with-dependencies.jar` asset; generation run on 2026-12-12 with seed `20261212` | Verified 2026-12-12 |
| 5 | Synthea's default population is US-based and does not represent Egypt | MITRE Synthea synthetic-data overview | The generator draws on US Census demographics; the report states the limitation explicitly in Chapter 1 and section 11.3 | Verified |
| 6 | Synthea produces EMR records, not DICOM, so the two datasets are not linked | Synthea output (`imaging_studies.csv` holds orders, not images) and the TCIA files | Confirmed: the EMR records and the images come from unrelated sources and are described as unlinked | Verified |
| 7 | Egypt PDPL No. 151 of 2020 restricts transfer of personal data abroad (Arts. 14-16), with penalties | English translations of the Law (Association of Corporate Counsel; Andersen) and the DLA Piper country summary | The prohibition and the PDPC permit route are described consistently across the secondary sources. The official Arabic text in the Official Gazette has not been obtained, so article numbers and wording are not confirmed against it | `PENDING` official text. The report cites the Law, names the secondary sources, and does not quote article text as authoritative |
| 8 | The design's Azure DR replica and offsite backups may constitute a transfer abroad if they hold personal data | The design (section 6.6) and the technical controls actually built | Technically true as a question: the replica sits in `spaincentral` and backups go to Blob storage in the same region. Whether that is a transfer requiring a PDPC permit is a legal question | Open. Chapter 2 states the technical facts and says a legal opinion on cross-border flow is outside the report's scope and needs review |
| 9 | Only synthetic and public anonymised data exists in the lab | `team/data/data-manifest.md`, the CSV export and the 58 DICOM files | 10 Synthea patients with seed `20261212`; 58 public de-identified CT images. No real patient data in the repository | Verified 2026-12-12 |
| 10 | The declaration in section 14 of the design package is accurate | Deliverable A section 14, the manifest and this log | The declaration says all clinical records are Synthea and all images are public anonymised DICOM, which is what the manifest shows | Verified |
| 11 | Every reference in the Chapters 1-2 list resolves | The URLs in `chapters-1-2.md` | DOI, TCIA collection page, MITRE overview, Synthea repository and the two Law translations resolve. The Official Gazette reference cannot be given until the official text is obtained | Partly `PENDING`, marked as such in the reference list |
| 12 | No measured value appears in the report without a run behind it | `team/STATUS.md`, the gate states and the runbooks | Gate 3 to Gate 6 have not run, so every RTO, RPO, restore time and vulnerability count stays a target, not a result, and the text says so | Verified by inspection of the gate table |

## What this log does not do

It does not offer a legal opinion. Rows 7 and 8 record what the sources say and what the design does;
they do not conclude that the design is compliant. That conclusion needs a lawyer and, if the hospital
were real, the Personal Data Protection Centre.

## Open items

1. Obtain the Official Gazette text of Law No. 151 of 2020 and confirm the article numbers used in
   Chapter 2 and in the Data Protection Policy (section 10.4).
2. Obtain a legal review of the cross-border question before any real patient data is placed in the
   Azure DR site. Until then the lab carries synthetic data only, which is what makes the question
   moot for the report.
3. Record the observed import counts from Gate 3 in `team/data/data-manifest.md` once the EMR and PACS
   import has run.
