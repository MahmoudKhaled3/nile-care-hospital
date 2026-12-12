# GATE-2 - Windows and Active Directory

**State:** `PARTIAL`
**Owner:** Mahmoud (lead integration, Windows)
**Runbook:** [`report/B-runbooks/B4-windows.md`](../../report/B-runbooks/B4-windows.md)
**Chapter:** 4
**Tracking issue:** #1
**Depends on:** GATE-1 accepted

## What this gate delivers

A working Active Directory domain on two controllers with DNS, DHCP (scopes, failover, relay from
the firewall), the designed OU and group structure, the GPO baseline applied and proven on a
joined client, least-privilege file services, and a Windows backup that has been restored once.

## Entry criteria

- GATE-1 accepted: firewall, DHCP relay destinations and the address plan are in place.
- dc01, dc02 and win-client builds start from a clean baseline snapshot each.

## Steps

1. Build dc01, rename, patch, snapshot `dc01-pre-promo`, then promote to `nilecare.local` with
   NetBIOS `NILECARE` (B4 §2).
2. Build dc02 as an additional DNS and Global Catalog controller (B4 §3).
3. Create the DNS zones and forwarders, confirm `dcdiag` clean and replication healthy.
4. Create the Clinical, Admin and Guest DHCP scopes, authorise both DCs, configure failover
   LoadBalance 50/50 (B4 §3).
5. Create the OU tree, users, groups and computer objects; eleven GPOs including the security
   baseline, drive mapping, AppLocker collections and lock screen (B4 §5).
6. Configure file services: shares, NTFS ACLs, FSRM quotas and file screens (B4 §6-§7).
7. Configure DFSR for the Departments folder and confirm SYSVOL replication.
8. Join win-client and capture `gpresult`, lock-screen and AppLocker evidence.
9. Restore the approved domain password policy, then re-read it and record the output.
10. Install Windows Server Backup on dc01, run a System State backup and restore it once.

## Evidence required

| File | Content |
|---|---|
| `dcdiag-dc01.txt`, `dcdiag-dc02.txt` | Saved output from both controllers |
| `repadmin-replsummary.txt`, `repadmin-showrepl.txt` | Replication summary and detail |
| `fig-4.1-aduc-ou-structure.png` | OU tree and group inventory |
| `fig-4.2-dhcp-scopes.png` | Scopes, failover state, lease evidence |
| `applocker-block.png` | A blocked execution on win-client, not AuditOnly output |
| `repadmin-replsummary.png` | Console capture of the same summary |
| restore log | System State restore result and `wbadmin get versions` |

## Exit criteria

- `dcdiag` all tests passed on both controllers, fresh output saved.
- Clinical lease through the relay observed, Admin and Guest leases observed, and a controlled
  failover takeover demonstrated with lease continuity.
- Security baseline applied and verified on the joined client; AppLocker enforcing on Windows 11
  Education, not auditing.
- Domain password policy matches the design baseline, with the after-check recorded.
- Share and ACL reconciliation complete: no `Everyone: FullControl`, no legacy-domain SIDs, and
  every share path exists on the volume it claims.
- One System State backup completed and one restore validated.

## Open items recorded today

- Domain password policy was temporarily relaxed (minimum length 1, complexity off, history 0) and
  has not been proven restored.
- `Everyone: FullControl` on the DC01 HR and IT roots, and legacy ACL entries from an old domain
  SID namespace, remain.
- DC02 HR, Profiles and users-data shares still point at E: paths, which is the DVD drive on that
  host; F: is `NileCare-Data`.
- Admin and Guest leases, and DHCP failover takeover, are untested.
- AppLocker is AuditOnly; no enforcement evidence exists.
- System State backup completion and restore are not recorded.

## Do not

- Do not delete or repoint shares before the authoritative paths, inventories and ACL backups are
  agreed.
- Do not mark Gate 2 passed on console activity that was never saved as evidence.
