#!/usr/bin/env bash
# Gate 3 import: load the synthetic EMR records into MariaDB on emr01 and the DICOM series
# into Orthanc on pacs01, then print the counts that go into the manifest and Chapter 9.
#
# Run it on the lab, not on a workstation that cannot reach the VMs.
#
#   emr  : on emr01, with the CSV folder copied there
#          scp -r team/data/synthea/csv opsadmin@10.10.70.21:/tmp/synthea-csv
#          sudo bash import-gate3.sh emr /tmp/synthea-csv
#
#   pacs : anywhere that can reach pacs01 on 443, with the extracted .dcm files available
#          ORTHANC_USER=radiology ORTHANC_PASS='<from the vault>' \
#            bash import-gate3.sh pacs /path/to/extracted-dicom
#
#   patients : print the OpenEMR registration list built from patients.csv
#          bash import-gate3.sh patients /tmp/synthea-csv
#
# Nothing here contains a secret. The Orthanc password is read from the environment.
# Every count printed is a measured count from the database or the archive, not an estimate.

set -euo pipefail
MODE="${1:-}"
ARG="${2:-}"
DB="${EMR_DB:-synthea_raw}"
MYSQL="${MYSQL:-mariadb}"
ORTHANC_HOST="${ORTHANC_HOST:-10.10.30.21}"
ORTHANC_USER="${ORTHANC_USER:-radiology}"
RESULTS="${RESULTS:-gate3-import-results.txt}"

stamp() { date -u '+%Y-%m-%dT%H:%M:%SZ'; }

case "$MODE" in
emr)
  [ -d "$ARG" ] || { echo "usage: $0 emr <csv-dir>" >&2; exit 2; }
  echo "# Gate 3 EMR import, run $(stamp) on $(hostname)" | tee "$RESULTS"
  "$MYSQL" -e "CREATE DATABASE IF NOT EXISTS \`$DB\` CHARACTER SET utf8mb4;"
  total=0
  for f in "$ARG"/*.csv; do
    t="$(basename "$f" .csv)"
    cols="$(head -1 "$f" | tr -d '\r')"
    n=$(( $(printf '%s' "$cols" | awk -F',' '{print NF}') ))
    defs="$(seq 1 "$n" | awk '{printf "c%d TEXT,", $1}' | sed 's/,$//')"
    "$MYSQL" -e "DROP TABLE IF EXISTS \`$DB\`.\`$t\`; CREATE TABLE \`$DB\`.\`$t\` ($defs);"
    "$MYSQL" --local-infile=1 -e "LOAD DATA LOCAL INFILE '$f' INTO TABLE \`$DB\`.\`$t\`
      FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' ESCAPED BY '\"'
      LINES TERMINATED BY '\n' IGNORE 1 LINES;"
    rows="$("$MYSQL" -N -B -e "SELECT COUNT(*) FROM \`$DB\`.\`$t\`;")"
    printf '%-28s %s\n' "$t" "$rows" | tee -a "$RESULTS"
    total=$(( total + rows ))
  done
  printf '%-28s %s\n' TOTAL_ROWS "$total" | tee -a "$RESULTS"
  echo "finished $(stamp)" | tee -a "$RESULTS"
  echo
  echo "Next, and not covered by this script: register the patients in OpenEMR (B5 section 2.4)."
  echo "Run '$0 patients $ARG' for the registration list."
  ;;

patients)
  [ -d "$ARG" ] || { echo "usage: $0 patients <csv-dir>" >&2; exit 2; }
  python3 - "$ARG/patients.csv" <<'PY'
import csv, sys
rows = list(csv.DictReader(open(sys.argv[1], newline='', encoding='utf-8')))
print("OpenEMR registration list, one line per Synthea patient")
print("openemr_id,synthea_uuid,first,last,gender,birthdate")
for i, r in enumerate(rows, start=1):
    oid = "PAT-VIP-001" if i == 1 else "PAT-%04d" % i
    print(f"{oid},{r['Id']},{r['FIRST']},{r['LAST']},{r['GENDER']},{r['BIRTHDATE']}")
print(f"\n{len(rows)} patients. PAT-VIP-001 is the VIP record used by scenario 6.")
PY
  ;;

pacs)
  [ -n "${ORTHANC_PASS:-}" ] || { echo "set ORTHANC_PASS (from the vault) before importing to pacs01" >&2; exit 2; }
  [ -d "$ARG" ] || { echo "usage: $0 pacs <dir-with-.dcm>" >&2; exit 2; }
  echo "# Gate 3 PACS import, run $(stamp) on $(hostname)" | tee "$RESULTS"
  ok=0; fail=0
  while IFS= read -r f; do
    if curl -fsS -u "$ORTHANC_USER:$ORTHANC_PASS" \
         -H 'Content-Type: application/dicom' \
         -X POST "https://$ORTHANC_HOST/dicom-web/studies" --data-binary "@$f" >/dev/null; then
      ok=$(( ok + 1 ))
    else
      fail=$(( fail + 1 )); echo "FAILED: $f" | tee -a "$RESULTS"
    fi
  done < <(find "$ARG" -name '*.dcm' | sort)
  printf '%-28s %s\n' uploaded_images "$ok" | tee -a "$RESULTS"
  printf '%-28s %s\n' failed_images "$fail" | tee -a "$RESULTS"
  echo "Orthanc statistics as reported by the archive:" | tee -a "$RESULTS"
  curl -fsS -u "$ORTHANC_USER:$ORTHANC_PASS" "https://$ORTHANC_HOST/statistics" | tee -a "$RESULTS"
  echo
  echo "finished $(stamp)" | tee -a "$RESULTS"
  ;;

*)
  sed -n '2,20p' "$0"
  exit 2
  ;;
esac
