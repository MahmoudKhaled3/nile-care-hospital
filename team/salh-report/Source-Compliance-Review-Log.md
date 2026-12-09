# Source and Compliance Review Log — Salh (draft, 2026-12-09)

| # | Item | What was checked | Result | Status |
|---|---|---|---|---|
| 1 | LungCT-Diagnosis (TCIA) — DOI `10.7937/K9/TCIA.2015.A6V7JIWX` | Collection page (cancerimagingarchive.net, reached via DOI redirect) | Title, licence CC BY 3.0, citation text (Grove et al., 2015), 61 subjects / 4,682 images, CT modality. No head/neck or re-identification restriction stated on the page. | VERIFIED from page. Download date, tool, delivered IDs and hashes still `<PENDING>`. |
| 2 | Synthea — GitHub `synthetichealth/synthea` | Releases page (mirror via search) | Latest versioned release v4.0.0 (requires JDK 17+). Licence not shown on the fetched page. No paper citation given on the MITRE overview. | PARTIAL. Licence and citation `<VERIFY>`. Version and seed used `<PENDING>`. |
| 3 | MITRE "Synthea Synthetic Data Overview" | Overview page | Synthea produces EMR records (FHIR, C-CDA, CSV). Default population is US-based (US Census). | VERIFIED. Supports the statement that data does not represent Egyptian population. |
| 4 | Egypt PDPL — Law No. 151 of 2020 | Secondary summary (Andersen PDF) | Arts. 14–16 on cross-border transfer; Art. 42 penalties; executive regulations via Decree 816/2025. Full text and publication date not confirmed. | NOT FULLY VERIFIED. Must be checked against Official Gazette text before use. Penalty figures are excluded from the draft. |
| 5 | Cross-border exposure of Azure DR replica and offsite backups | Architecture described in plans | Replica and backup copies of personal data may count as transfer abroad. | OPEN ISSUE. Needs legal counsel decision before Gate 4 and backup gates. |
| 6 | Mahmoud / Youssef / Shaker / Ibrahim plan references | Plans | Not checked in this pass. | `<PENDING>` |

## Open items for Salh

1. Confirm the Synthea licence and paper citation from the repository itself.
2. Confirm the LungCT series list contains no head/neck series.
3. Obtain the official text of Law 151/2020 and mark the exact articles used.
4. Record download date, tool, IDs and SHA-256 for every delivered file.
5. Escalate item 5 to Mahmoud and project leadership.
