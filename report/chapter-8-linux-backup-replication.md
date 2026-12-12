# Chapter 8 (Linux half) - replication, backup and restore of the Linux systems

Owner: Mahmoud Khaled. Date: 2026-12-12. This section covers the EMR database, the image archive, the
portal configuration and the automation repository. The Windows backup half of Chapter 8 is documented
separately.

State: the procedures are written and the storage account exists with its immutability policy. No
replication has been started, no backup job has run and no restore has been measured. Every value
below is `<PENDING>` with the command that produces it.

---

## 8.1.1 Two recovery points, deliberately

The EMR is protected twice, and the two protections answer different failures.

**Continuous replication** covers the failure of the host: a MariaDB replica in the cloud site consumes
the binary log from `emr01`, and the target recovery point is **15 minutes**. It does not protect
against a mistake that is replicated, a corrupted table or a deleted record, because those arrive at
the replica within seconds.

**A nightly encrypted dump** covers the failures replication cannot: it is a point-in-time logical copy
taken at 01:00, encrypted before it leaves the host, and uploaded to storage that cannot be altered or
deleted for 365 days. Its recovery point is **24 hours**.

Reporting both is more honest than quoting a single number, and the test plan measures them as separate
scenarios.

## 8.1.2 Replication

The source side is configured in Chapter 5. The replica is `cloud-dr` at 172.16.10.10, reached over the
site-to-site IPsec tunnel, and the only permitted flow is TCP 3306 from that address to `emr01`.

The wire test is deliberately simple, because a replication status of "running" proves the threads are
alive and nothing more:

```sql
-- on emr01
INSERT INTO synthea_raw.patients (line) VALUES (CONCAT('rpo-check-', NOW()));
-- on cloud-dr
SELECT * FROM synthea_raw.patients WHERE line LIKE 'rpo-check-%' ORDER BY 1 DESC LIMIT 1;
```

The same row must appear on the replica. Lag is checked every five minutes and alerted when it exceeds
900 seconds, which is the point at which the 15-minute target is already broken.

| Value | Result |
|---|---|
| Tunnel state | `<PENDING>`: the tunnel is not up, so replication has not started |
| `SHOW REPLICA STATUS` on `cloud-dr` | `<PENDING>` |
| Wire-test row visible on the replica | `<PENDING>` |
| Measured lag under a write load | `<PENDING>` |

This is the one place where a reader should be careful: replication is designed, configured on the
source, and not running. The chapter says so instead of describing the design as an achievement.

## 8.1.3 Nightly encrypted dump

The dump runs from a systemd timer at 01:00 on `emr01`:

```bash
mysqldump --single-transaction --routines --triggers --source-data --databases openemr \
  | gzip \
  | gpg --batch --yes --pinentry-mode loopback --passphrase-file /root/.gpg-pass \
        --encrypt --recipient ops@nilecare.local \
        --output /var/backups/emr/openemr-$(date +%Y%m%d-%H%M).sql.gz.gpg
restic backup /var/backups/emr --tag emr-db
restic forget --keep-daily 30 --prune
```

The encryption is client-side and the private key never sits on the storage account, on the SIEM host
or in the repository; the passphrase lives in the team vault and a copy of the private key is kept
offline. That separation is what makes the immutable copy useful: an attacker who reaches the storage
account finds ciphertext, and an attacker who reaches the host does not gain the key to what is already
stored.

| Value | Result |
|---|---|
| Dump produced and size | `<PENDING>` |
| Upload confirmed by `restic snapshots` | `<PENDING>` |
| Immutability policy on the container | 365 days, configured on the storage account |
| Deletion attempt refused | `<PENDING>`: this is scenario 8 and has not been run |

## 8.1.4 Image archive, portal and automation

`pacs01` backs up `/var/lib/orthanc`, `/etc/orthanc` and `/etc/nginx` at 03:00. The images themselves
are also re-downloadable from the public archive, which is recorded as a deliberate reduction in
retention pressure rather than as a substitute for the backup.

`portal01` needs only its nginx configuration, because the host is rebuildable from the automation
repository. `siem01` backs up `/opt/nilecare` and `/var/ossec/etc` weekly; the Wazuh indices are not
backed up and are rebuilt from the agents, which is stated rather than implied.

| Host | Timer | Paths | State |
|---|---|---|---|
| `emr01` | 01:00 daily | `/var/backups/emr` | `<PENDING>` |
| `pacs01` | 03:00 daily | `/var/lib/orthanc`, `/etc/orthanc`, `/etc/nginx` | `<PENDING>` |
| `portal01` | nightly | `/etc/nginx` | `<PENDING>` |
| `siem01` | weekly | `/opt/nilecare`, `/var/ossec/etc` | `<PENDING>` |

## 8.1.5 Restore

A backup is a hypothesis until it is restored. The drill is the same command sequence the real recovery
would use:

```bash
restic restore latest --target /tmp/emr-restore
gpg --batch --yes --pinentry-mode loopback --passphrase-file /root/.gpg-pass \
    --decrypt /tmp/emr-restore/var/backups/emr/openemr-<stamp>.sql.gz.gpg \
  | gunzip | mariadb openemr
mariadb openemr -e "SELECT COUNT(*) FROM patient_data;"
```

The row count before and after is the integrity check: if the restored database reports the same number
of patients as the source, the dump is complete enough to be used.

| Value | Result |
|---|---|
| Restore duration | `<PENDING>` |
| `patient_data` rows before / after | `<PENDING>` |
| Rows in `synthea_raw` after restore | `<PENDING>` |

The target recovery time for the EMR is **one hour**. It stays a target until this drill produces a
measured number, and Chapter 9 reports it as a target in the meantime.

## 8.1.6 What this section does not claim

Nothing here has been executed: no replication, no scheduled backup, no deletion attempt against the
immutable container and no restore. The procedures and the storage policy exist; the measurements do
not. A reader who needs a recovery time will find it in Chapter 9 once scenarios 7 and 8 have run, and
until then the honest answer is that the laboratory has a tested design and an untested implementation.

## Evidence register (chapter 8, Linux)

| File | Content | State |
|---|---|---|
| `replication-wire-test.png` | Timestamped row on source and replica | `<PENDING>` |
| `replica-status.txt` | `SHOW REPLICA STATUS` output | `<PENDING>` |
| `restic-snapshots.txt` | Snapshot list per host | `<PENDING>` |
| `immutability-delete-attempt.txt` | Refused deletion | `<PENDING>` |
| `restore-drill.txt` | Restore duration and row counts | `<PENDING>` |
| `dr-timeline.log` | Append-only timestamps for scenarios 3, 7 and 8 | `<PENDING>` |
