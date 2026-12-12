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
| fw01 / pfSense | VM settings, interface overview, version, redacted config, rules and deny log | pfSense CE `2.9.2-RELEASE`; eight interfaces/gateways assigned; resolver, host overrides, DHCP relay and firewall rules configured. Suricata `7.0.10` running IDS-only on WAN/CLINICAL/DMZ/SERVERS/MEDICAL/GUEST; ET Open update success; EVE JSON and system-log alerts enabled; WAN alerts observed. Raw evidence files and remaining firewall functional tests still need controlled capture/review. | `STAGED` |
| DHCP Relay | Relay settings and client lease outputs | Relay configured for CLINICAL/ADMIN/GUEST with DC01/DC02 destinations. Clinical client lease `10.10.10.150` from DC02 `10.10.70.12` was observed. Admin/Guest and failover takeover evidence remains pending. | `STAGED` |
| Windows / AD | dcdiag, repadmin, DNS, DHCP, OU/GPO outputs | DC01/DC02, domain `nilecare.local`, AD replication (0 failures/5 naming contexts), DNS/DHCP authorization and GPO inventory were observed in console/chat. Raw evidence files still need to be saved and reviewed. | `STAGED` |
| DC02 / SYSVOL / DFSR | SYSVOL/NETLOGON, DFSR membership/state/backlog | Both DCs report SYSVOL/NETLOGON; DFSR State 4 for SYSVOL and Department Data. Event 5008 RPC 1722 was followed by matching Event 5004 success. No output/errors in SYSVOL backlog checks; explicit counts and share/content parity are pending. | `STAGED` |
| File services / ACL | SMB share inventory, NTFS ACL export, hashes, FSRM test | 5 GB HR/IT quotas and executable screens configured. Open findings: Everyone FullControl on DC01 HR/IT roots, old-domain SIDs, DC02 stale E: share paths, and HR/IT paths not aligned with DFSR roots. Test-folder ACL repair only; no broad remediation. | `STAGED` |
| GPO / AppLocker | GPO report, client gpresult, AppLocker events | Eleven GPOs exist; Security-Baseline was linked to Domain Controllers OU and applied on DC01. AppLocker collections remain AuditOnly; Windows 11 Education enforcement and Drive Mapping preference items are not evidenced. | `STAGED` |
| Windows backup / restore | wbadmin version, archive copy, restore log | Windows Server Backup installed; new DC01 F: backup volume prepared; VMware host shared folder tested writable. System State run started but success/version output and restore test are pending. | `STAGED` |
| Linux / Ansible | service versions, syntax/run output, handoff report | Linux staging reported complete by owner (emr01, pacs01, portal01, lin-client; DICOM C-ECHO/C-FIND/C-STORE passed). Sanitised outputs and version list `<PENDING>`. Ansible playbooks written, not run. | `STAGED` (Ansible: `NOT RUN`) |
| Azure / IPsec | region/SKU/quota, cost, tunnel, immutability, deallocation | `spaincentral` / `Standard_D2s_v4` provisioned, Blob 365-day immutability/versioning and Monitor alerts documented; live IPsec tunnel and MariaDB replica remain pending. | `PARTIAL` |
| Suricata IDS | package/version, interface status, ET Open update result, EVE settings, alert sample | UI screenshots show Suricata `7.0.10` running IDS-only on six interfaces; ET Open update succeeded (MD5 `4f7a5f93353a52d878a2f727bec09657`); EVE JSON/alert logging enabled; WAN alert samples include HTTP excessive-header-repetition and TCP stream excessive-retransmissions (Priority 3). Raw screenshots/log files still need saving to controlled evidence storage. | `STAGED` |
| Wazuh / Suricata integration | SIEM01 reachability, UDP 514 packet/receive log, Wazuh alert dashboard | pfSense remote syslog target configured as `10.10.60.21:514/UDP`; MGMT UDP/514 pass rule added/documented. Ping to `10.10.60.21` returned 0/4; user confirms SIEM01 is not yet available on their lab. No syslog delivery or Wazuh event receipt is claimed; awaiting the SIEM's SIEM01 handoff. | `NOT RUN` |

An evidence row becomes `MEASURED` only when the owner supplies the actual observation and the independent reviewer can inspect the controlled evidence through the agreed handoff. A staged screenshot or unverified claim never becomes a gate pass by itself.

