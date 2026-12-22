# Data used by the project

This folder holds the two datasets the laboratory environment runs on, the manifest that records
where they came from, and the script that regenerates them.

| Path | What it is | Committed |
|---|---|---|
| `data-manifest.md` | Source, version, licence, seed, counts and hashes for every dataset | yes |
| `hashes-sha256.txt` | SHA-256 of every artifact, including the files that are not committed | yes |
| `generate-data.sh` | The exact commands that reproduce both datasets | yes |
| `import-gate3.sh` | Loads the datasets into `emr01` and `pacs01` and prints the counts Gate 3 needs | yes |
| `synthea/csv/` | Synthea CSV export, 10 synthetic patients, seed `20261212` | yes (2.7 MB) |
| `synthea/synthea-run.log` | The generator's own run log for that seed | yes |
| `dicom/tcia-series-metadata.json` | TCIA series records for the two imaging series used | yes |
| `dicom/TCIA-LICENSE.txt` | The licence file TCIA ships inside the series archive | yes |
| `dicom/series-1.zip`, `dicom/series-2.zip` | The two DICOM series as TCIA served them, 58 images, 30.5 MB | no, re-fetch |

## Why the images are not in the repository

30.5 MB of DICOM inside a git repository makes every clone and every patch file carry it forever,
and the bytes are public and re-fetchable by reference. The manifest records the collection, the DOI,
both series identifiers and the SHA-256 of each archive and of each image, so the exact bytes can be
fetched again and verified. Nothing is lost by leaving them out.

## Re-fetching and verifying

```bash
bash generate-data.sh /tmp/nile-data          # needs curl, unzip and a JDK 17
sha256sum -c hashes-sha256.txt                # from this directory, for the files you have
```

The script pins the Synthea release (`v4.0.0`), the seed (`20261212`), the patient count (10) and both
TCIA series identifiers, and it checks each download against the recorded SHA-256 before using it.
Synthea with a fixed seed reproduces the same CSV files, so the committed CSVs can be regenerated and
compared rather than trusted.

## Provenance in one paragraph

Every clinical record in this project is synthetic and was produced by Synthea `v4.0.0` on
2026-12-12 with seed `20261212`. Every medical image comes from the public LungCT-Diagnosis
collection on The Cancer Imaging Archive, licensed CC BY 3.0, and is de-identified by the archive
before publication: the two series used carry the archive's subject identifiers `R_172` and `R_157`,
and the birth-date field is empty in all 58 files. No real patient data, and no data derived from a
real patient, is present anywhere in this repository.
