# GATE-6 - Backup, restore and release

**State:** `PENDING`
**Owner:** Mahmoud (release and sign-off) with Linux build workstream (Linux and database), cloud DR workstream (Blob),
the SIEM workstream (report QA and evidence), Mahmoud (sources and compliance)
**Runbook:** [`report/B-runbooks/B8-backup-dr.md`](../../report/B-runbooks/B8-backup-dr.md)
**Chapters:** 8 and 9
**Tracking issue:** #1, with the other owners' issues closed as their parts are accepted
**Depends on:** GATE-5 accepted

## What this gate delivers

Backups that exist, a restore that was actually performed and measured, a disaster-recovery
exercise with recorded timings, a report whose tables carry measured values instead of
placeholders, and a release the supervisor can read without finding claims the lab does not
support.

## Entry criteria

- GATE-5 accepted: monitoring is live, so a backup failure would be visible.
- Backup secrets exist only in the vault and in `/etc/nilecare/backup.env` on emr01 with
  `chmod 600`.
- The Blob container policy is in force, so the immutability test has meaning.

## Steps

1. Configure the restic repository to `azure:backups:` and schedule the emr01 database dump plus
   the `/opt/nilecare` and `/var/ossec/etc` sets with systemd timers (B8 §2-§3).
2. Confirm a snapshot exists and is listed, with the retention policy applied.
3. Run the DC01 System State backup to completion and copy it off-host; record the version output.
4. Perform the database restore drill: restore the dump into a scratch instance, compare row counts
   and a hash, and record start and end timestamps (scenario 8).
5. Perform the DR exercise: bring the service up through `cloud-dr` and record T0/T1 in the
   append-only timeline (scenario 7).
6. Export the pfSense configuration and store it in the controlled archive, then confirm the
   weekly restic snapshot includes the configuration set.
7. Run report QA: close every item in `team/siem/docs/report-qa.md`, replace every
   `<PENDING>` in the Chapter 9 tables with a measured value or a recorded failure, and check that
   every figure referenced in the chapters exists with its exact filename.
8. Walk the release checklist in `team/00-TEAM-PLAN.md` §8 and record the sign-off.

## Evidence required

| File | Content |
|---|---|
| `systemctl list-timers` output | Backup timers scheduled |
| `restic snapshots` output | Snapshot present in `azure:backups:` |
| restore log | Restored row counts, hashes, start and end times |
| `dr-timeline.log` | Append-only T0/T1 for scenarios 3, 7 and 8 |
| `wazuh-config-backup.png` | Configuration set archived and included in a snapshot |
| `scan-before.csv`, `scan-after.csv` | Same Nessus policy both sides, for scenario 9 |
| Chapter 9 tables | Measured values, no leftover placeholders |
| release checklist | Completed and signed |

## Exit criteria

- A scheduled backup runs without manual intervention and a snapshot is verifiable.
- One restore performed, timed and hash-identical, with the numbers in the report.
- DR exercise timings recorded against the target RTO/RPO, pass or fail stated honestly.
- Every Chapter 9 table cell either measured or explicitly marked as not achieved, with the reason.
- Report QA closed, evidence register complete, release checklist signed.

## Open items recorded today

- No backup timer has ever been scheduled; the only Windows backup attempt was a partial System
  State run with no completion recorded.
- No restore of any kind has been performed.
- Chapter 9 tables are still templates; scenarios 3, 5, 7, 8 and 9 have no measured results.
- `report-qa.md` has open items, including the check that no local host path or credential appears
  in report figures.

## Do not

- Do not report an RTO or RPO that was not measured.
- Do not delete scenario snapshots or evidence until the release checklist is signed.
