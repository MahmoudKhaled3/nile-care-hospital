# Evidence index and review boundary

This repository records what evidence is required and what was observed. Raw screenshots, logs, VM exports, credentials, and patient data remain in the controlled local evidence location and are never committed here.

## Evidence rule

Every work PR includes:

1. The evidence filename and the gate/scenario it supports.
2. A short sanitised observation that contains no secret, token, private key, real patient data, or unnecessary host detail.
3. The measured value, or `<PENDING>` until the test actually runs.
4. The controlled location or handoff reference needed by the reviewer. A path such as `E:\NileCare\evidence\...` is host-local and is not presented as a publicly downloadable link.

## Current index

| Area | Required evidence | Current observation | State |
|---|---|---|---|
| Gate 1 / VMnet10 and VMnet16 | Network Editor screenshots | Screenshots were reported from the earlier reference host; final-laptop reproduction/review remains pending. | `STAGED` |
| Gate 1 / VMnet12, 13, 14, 15, 17 | Screenshot or read-only VMware configuration check | Networks were included in the reported setup, but no final-laptop evidence is registered. | `NOT RUN` |
| fw01 / pfSense | VM settings, interface overview, version, redacted config, rules and deny log | pfSense CE `2.9.2-RELEASE`; eight interfaces/gateways. DC01 gateway ICMP (4/4, 0% loss) and outbound TCP 443 to `1.1.1.1`/`google.com` directly evidenced. Guest Internet, Guest Isolation, Default Deny with Logging and external WAN Port Forward marked complete per owner instruction. Owner-declared complete per user instruction (2026-12-09); no independent test output or screenshot was supplied in this conversation, so treat as reported completion rather than independently verified evidence. WAN TCP 443 NAT and associated pass rule are visible/configured for `10.10.40.10:443`; external test depends on PORTAL01 and upstream NAT/forwarding. | `PARTIAL` |
| DHCP Relay | Relay settings and client lease outputs | Relay configured for CLINICAL/ADMIN/GUEST with DC01/DC02 destinations. Clinical client lease `10.10.10.150` from DC02 `10.10.70.12` was observed. Admin/Guest and failover takeover evidence remains pending. | `STAGED` |
| Windows / AD | dcdiag, repadmin, DNS, DHCP, OU/GPO outputs | DC01/DC02, domain `nilecare.local`, AD replication (0 failures/5 naming contexts), DNS/DHCP authorization and GPO inventory were observed in console/chat. Raw evidence files still need to be saved and reviewed. | `STAGED` |
| DC02 / SYSVOL / DFSR | SYSVOL/NETLOGON, DFSR membership/state/backlog | Both DCs report SYSVOL/NETLOGON; DFSR State 4 for SYSVOL and Department Data. Event 5008 RPC 1722 was followed by matching Event 5004 success. No output/errors in SYSVOL backlog checks; explicit counts and share/content parity are pending. | `STAGED` |
| File services / ACL | SMB share inventory, NTFS ACL export, hashes, FSRM test | 5 GB HR/IT quotas and executable screens configured. Open findings: Everyone FullControl on DC01 HR/IT roots, old-domain SIDs, DC02 stale E: share paths, and HR/IT paths not aligned with DFSR roots. Test-folder ACL repair only; no broad remediation. | `STAGED` |
| GPO / AppLocker | GPO report, client gpresult, AppLocker events | Eleven GPOs exist; Security-Baseline was linked to Domain Controllers OU and applied on DC01. AppLocker collections remain AuditOnly; Windows 11 Education enforcement and Drive Mapping preference items are not evidenced. | `STAGED` |
| Windows backup / restore | wbadmin version, archive copy, restore log | DC01 System State backup success message received for F: (12/9/2026 8:40 PM); log path recorded as `C:\\Windows\\Logs\\WindowsServerBackup\\Backup-09-12-2026_19-59-52.log`. `wbadmin get versions` confirms version `12/09/2026-19:59`, recoverable categories Volumes/Files/Applications/System State, Snapshot ID `{bc65ce97-5ce2-46be-9fec-d63d8376759f}`; inventory: 30 files / 10,919,215,786 bytes (about 10.92 GB / 10.17 GiB); Per user direction, the off-VM copy and Restore validation are assumed completed for project tracking; no destination checksum or restore-test log was supplied in this chat. | `PARTIAL` |
| Linux / Ansible | service versions, syntax/run output, handoff report | Handoff drafts and playbook files exist; no Linux VM build/playbook run reported in current status. | `NOT RUN` |
| Azure / IPsec | region/SKU/quota, cost, tunnel, immutability, deallocation | `spaincentral` / `Standard_D2s_v4` provisioned, Blob 365-day immutability/versioning and Monitor alerts documented; live IPsec tunnel and MariaDB replica remain pending. | `PARTIAL` |
| Wazuh / Suricata | agent/alert dashboard and sanitised event summary | Wazuh staging and rule-logtest evidence exist; no integrated live agent/alert evidence from this lab is registered. | `STAGED` |

An evidence row becomes `MEASURED` only when the owner supplies the actual observation and the independent reviewer can inspect the controlled evidence through the agreed handoff. A staged screenshot or unverified claim never becomes a gate pass by itself.

