#!/usr/bin/env bash
# Regenerates every dataset used by this project, with the exact versions, seed and
# commands that produced the committed files. Run from an empty working directory.
#
#   bash generate-data.sh /tmp/nile-data
#
# Requirements: bash, curl, sha256sum, unzip, and a JDK 17 (Synthea v4.0.0 needs 17+).
# The two DICOM series are fetched from the public TCIA REST API; no account is needed.

set -euo pipefail
OUT="${1:-./nile-data}"
mkdir -p "$OUT/synthea" "$OUT/dicom"

SYNTHEA_VERSION="v4.0.0"
SYNTHEA_JAR_SHA256="ed43c20ad40ba5c3bc724503a5af032715fe3c491620b766148e7c2361e6ecc1"
SEED="20261212"
PATIENTS="10"

TCIA_API="https://services.cancerimagingarchive.net/nbia-api/services/v1"
SERIES_1="1.3.6.1.4.1.14519.5.2.1.4320.5030.152764849009261863696583153323"
SERIES_2="1.3.6.1.4.1.14519.5.2.1.4320.5030.290915713367311700984841434979"
SERIES_1_SHA256="7223cbb4d7a004ef0065828140c31e99125abf32d0fec5a435c20a7cafdccb9b"
SERIES_2_SHA256="712a4d555b9ea0f626d5791a9d94ff99b6e4408829f23ff7765fa9e57ec9fb82"

echo "== Synthea $SYNTHEA_VERSION, seed $SEED, $PATIENTS patients =="
curl -fsSL -o "$OUT/synthea/synthea-with-dependencies.jar" \
  "https://github.com/synthetichealth/synthea/releases/download/${SYNTHEA_VERSION}/synthea-with-dependencies.jar"
echo "${SYNTHEA_JAR_SHA256}  $OUT/synthea/synthea-with-dependencies.jar" | sha256sum -c -

java -version
java -jar "$OUT/synthea/synthea-with-dependencies.jar" \
  -p "$PATIENTS" -s "$SEED" \
  --exporter.csv.export=true \
  --exporter.fhir.export=false \
  --exporter.hospital.fhir.export=false \
  --exporter.practitioner.fhir.export=false \
  > "$OUT/synthea/synthea-run.log" 2>&1

mkdir -p "$OUT/synthea/csv"
cp "$OUT"/output/csv/*.csv "$OUT/synthea/csv/"
echo "patients: $(( $(wc -l < "$OUT/synthea/csv/patients.csv") - 1 ))"

echo "== TCIA LungCT-Diagnosis, two series =="
curl -fsS -o "$OUT/dicom/series-1.zip" "${TCIA_API}/getImage?SeriesInstanceUID=${SERIES_1}&format=zip"
curl -fsS -o "$OUT/dicom/series-2.zip" "${TCIA_API}/getImage?SeriesInstanceUID=${SERIES_2}&format=zip"
echo "${SERIES_1_SHA256}  $OUT/dicom/series-1.zip" | sha256sum -c -
echo "${SERIES_2_SHA256}  $OUT/dicom/series-2.zip" | sha256sum -c -
curl -fsS -o "$OUT/dicom/series-metadata.json" "${TCIA_API}/getSeries?Collection=LungCT-Diagnosis&format=json"

echo "== hashes =="
( cd "$OUT" && sha256sum synthea/csv/*.csv synthea/synthea-run.log dicom/series-1.zip dicom/series-2.zip ) \
  | sed "s|  |  |" | sort -k2 > "$OUT/hashes-sha256.txt"
cat "$OUT/hashes-sha256.txt"
echo "Done. Compare hashes-sha256.txt with team/data/hashes-sha256.txt."
