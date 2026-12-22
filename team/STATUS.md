# Nile Care project status

Last reviewed: 2026-12-10

This is the supervisor-facing summary. Package states are `PENDING`, `IN PROGRESS`, `READY FOR REVIEW`, `ACCEPTED`, `PARTIAL`, or `BLOCKED`; evidence maturity is `NOT RUN`, `STAGED`, `REPRODUCED`, or `MEASURED`. `ACCEPTED` means the owner's Pull Request was independently reviewed and merged into `main`. Checklist items use `DONE`, `PARTIAL`, `BLOCKED`, or `PENDING`. No state is a gate pass without the required evidence.

| Owner | Package | Package state | Evidence maturity | Tracking issue | Latest PR | Current result / next action |
|---|---|---|---|---|---|---|
| Mahmoud | fw01, VMware networks, Windows, final integration | `PARTIAL` | `STAGED` | [Issue #1](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/1) | [#18](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/18) | pfSense CE 2.9.2-RELEASE: eight interfaces/gateways, DNS Resolver, DHCP Relay and firewall policy configured. Suricata 7.0.10 is running in IDS-only mode on WAN, CLINICAL, DMZ, SERVERS, MEDICAL and GUEST; ET Open downloaded successfully, EVE JSON/alert logging enabled, and WAN alerts observed. SIEM01/Wazuh delivery remains unverified because SIEM01 is not yet available from Shaker. DC01/DC02, AD/DNS/DHCP, DHCP failover, GPOs, FSRM and DFSR configured/observed. Gate 1/2 remain PARTIAL pending final VMnet evidence, remaining firewall/client tests, share/ACL reconciliation, GPO/failover validation and backup/restore acceptance. See Mahmoud handoff and Windows progress log. |
| Youssef Al-Sayed | emr01, pacs01, portal01, lin-client, Ansible | `READY FOR REVIEW` | `STAGED` | [Issue #2](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/2) | [#9](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/9) | Linux staging reported complete by owner: emr01, pacs01, portal01, lin-client built on a staging network; DICOM C-ECHO/C-FIND/C-STORE and study read-back passed on port 4242. Raw command outputs and versions are `<PENDING>` in the evidence index; nothing is `REPRODUCED` until Mahmoud re-runs it. Ansible playbooks are written and corrected but NOT RUN (Gate 3 stays open until ping, syntax-check and a real run on siem01). Not done: SSSD/AD join (waits for Gate 2), MariaDB replication (Gate 4), Linux backup/restore (Gate 6), Wazuh agent and syslog receipt (Gate 5), Samba (waits for Gate 2 and group decision). |
| Iprahim Said | cloud-dr, Azure networking, VPN, Blob, Monitor | `PARTIAL` | `MEASURED` | [Issue #3](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/3) | `<PENDING>` | Azure resources provisioned in `spaincentral` (`Standard_D2s_v4`, `vnet-dr` `172.16.0.0/16`, `nsg-dr`, `cloud-dr` Public IP `158.158.106.107` / Private `172.16.10.10`, `nilecarebkup561983` 365-day immutability + versioning, Monitor alerts `cloud-dr-cpu` & `blob-capacity`, `VM deallocated`) per `team/azure-resources.txt`. Region/SKU switched from `swedencentral`/`Standard_B2ats_v2` due to subscription `sys.regionrestriction` policy; awaiting Mahmoud sign-off on deviation and Gate 3 for Gate 4 VPN/replica live peering. |
| Mahmed Salh | Synthea/DICOM provenance, Chapters 1-2, references, compliance | `IN PROGRESS` | `NOT RUN` | [Issue #4](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/4) | this PR (`<PENDING>` number) | Drafts submitted: `team/salh-report/Chapters-1-2-DRAFT-EN.md`, `team/salh-report/Source-Compliance-Review-Log.md`, `team/salh-data/data-manifest.md`, `team/HANDOFF-Mahmed-Salh.md`. LungCT-Diagnosis licence and citation verified from TCIA page (CC BY 3.0, 61 subjects, 4,682 images, no head/neck restriction stated). Not done: Synthea generation and version/seed/hashes, DICOM download and hashes, Law 151/2020 official-text check, cross-border decision for Azure DR and backups (BLOCKED for Gate 4). Next: Youssef needs the manifest and file counts before emr01/pacs01 import. |
| Mahmed Shaker | siem01, Wazuh, diagrams, evidence, report QA | `READY FOR REVIEW` | `STAGED` | [Issue #5](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/5) | [#11](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/11), [#16](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/16), [#19](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/19) | Staging submitted in `team/Shaker-siem/`: siem01 base VM (Ubuntu 24.04.3, 2 vCPU / 4 GB / 24 GB, Lynis index 64 before hardening), standalone Wazuh v4.9.2 with sanitized configs in `wazuh-config/` (`local_decoder.xml`, `local_rules.xml`, `agent.conf`), and editable `.drawio` + `.png` diagrams (`fig-3.1-network-architecture`, `fig-6.1-cloud-dr-architecture`, `fig-7.1-siem-architecture`, `defence-in-depth`) updated for Syslog UDP/TCP 514, `backups/scratch` lifecycle, and layout fixes; rule 100100 verified in `wazuh-logtest` only. Handoff, Appendix C register, Chapter 9 tables, `report-qa.md` and Gate 5/6 runbook committed. Next: transfer/rebuild `siem01` on VMnet16 at `10.10.60.21`, then Gate 5 agent enrollment and live VIP alert. |

## 2026-12-10 Suricata / pfSense progress addendum

Mahmoud reports and supplied UI screenshots showing Suricata package version `7.0.10` installed on pfSense CE `2.9.2-RELEASE`. Hardware Checksum Offloading, TSO and LRO were disabled after the package warning. ET Open rules downloaded successfully (MD5 `4f7a5f93353a52d878a2f727bec09657`; update result `success`). Suricata is running with Blocking Mode `DISABLED` on WAN, CLINICAL, DMZ, SERVERS, MEDICAL and GUEST. ADMIN and MGMT are not configured as Suricata inspection interfaces. EVE JSON output is enabled to FILE; EVE alert output and Send Alerts to System Log are enabled. `Block Offenders` is disabled, Run Mode is AutoFP, Detect Engine Profile is Medium, and Promiscuous Mode is enabled. ET Open categories were selected for attack-response, botcc.portgrouped, compromised, DNS, exploit, exploit-kit, malware, scan and web-server detection. The Alerts page showed HTTP response excessive-header-repetition and TCP stream excessive-retransmissions alerts (Priority 3); these are detections, not proof of compromise. Raw screenshots/log files have not yet been saved to the controlled evidence folder, so evidence maturity remains `STAGED`. Remote syslog is configured for `10.10.60.21:514/UDP` with LANMGMT source address, and an MGMT UDP/514 pass rule to SIEM01 is documented; delivery could not be tested because SIEM01 is not yet provisioned/available. pfSense ping to `10.10.60.21` received 0/4 replies. Gate 1 remains `PARTIAL`; Wazuh integration and event receipt are pending Shaker's SIEM01 handoff.

## Gate state

| Gate | State | Evidence / next action |
|---|---|---|
| Gate 1 - VMware networks and fw01 | `PARTIAL` | Suricata IDS is running on six interfaces and generated WAN alerts; ET Open update succeeded. Raw evidence still needs controlled-folder capture/review. Verify remaining VMnets and firewall acceptance checks. Syslog/Wazuh delivery awaits Shaker's SIEM01. |
| Gate 2 - Windows and AD | `PARTIAL` | DC01/DC02 promotion and AD replication were observed; DHCP failover is configured and Clinical lease observed; SYSVOL/NETLOGON and DFSR State 4 observed. Client DNS/GPO, Admin/Guest lease and failover takeover, share/ACL reconciliation, AppLocker enforcement and backup/restore evidence remain open. |
| Gate 3 - Linux base and Ansible | `<PENDING>` | Requires Youssef handoff and Shaker's base siem01 handoff. |
| Gate 4 - Azure and IPsec | `<PENDING>` | Requires Iprahim cloud evidence and Youssef replication prerequisites. |
| Gate 5 - Wazuh and integrated monitoring | `<PENDING>` | siem01 staging and the Gate 5/6 runbook are ready (`team/Shaker-siem/docs/Gate5-Gate6-Runbook.md`). Live enrollment and the VIP alert wait on Gate 3 and Gate 4. |
| Gate 6 - Backup, restore, and release | `<PENDING>` | Requires measured restore evidence, report QA, and Mahmoud final sign-off. |

## Update rule

Every work PR updates the relevant row with package state, evidence maturity, tracking issue, active PR, exact files, sanitised evidence summary, measured values or `<PENDING>`, errors/fixes, deviation from A, and next dependency. After the work PR is merged, Mahmoud opens a status-only PR to change the package state to `ACCEPTED`, link the merged PR, and close the tracking issue. The independent reviewer and review date are recorded in that status-only PR.


## 2026-12-09 Windows / AD progress addendum

Mahmoud's Windows/AD work has advanced and is now documented in [WINDOWS-AD-PROGRESS-2026-12-09.md](WINDOWS-AD-PROGRESS-2026-12-09.md).

- **Gate 2 remains `PARTIAL`, not accepted.** DC01/DC02 AD replication was observed successful for all five naming contexts, with zero failures in the latest `repadmin /replsummary` checks.
- Both DCs are authorised in AD for DHCP. `NileCare-DHCP-Failover` is LoadBalance 50/50 and reports `Normal`. Clinical relay lease was directly observed (`10.10.10.150`, DHCP Server `10.10.70.12`); Admin/Guest lease acquisition and failover takeover remain unverified.
- Both DCs publish SYSVOL and NETLOGON. Both report DFSR State 4 for SYSVOL and Department Data. DC02 Event 4604 confirms initial SYSVOL sync with DC01; Events 2212/2214 show successful recovery after an unexpected shutdown.
- Full DC01 Event 5008 review found RPC 1722 at 17:59, followed by matching successful Event 5004 inbound connections at 18:25. Department share paths and ACLs still do not align; share-content replication and ACL parity are not accepted.
- Remaining Gate 2 work: fresh dcdiag/repadmin evidence, client-side DNS and GPO tests, Admin/Guest lease and failover takeover tests, share/NTFS/SMB path and ACL remediation, FSRM functional test, Drive Mapping GPO configuration, AppLocker enforcement on Windows 11 Education, and System State backup/restore validation.


**DHCP Relay status (2026-12-09) — PARTIAL, user-declared complete for his scope:** Configuration has CLINICAL, ADMIN and GUEST downstream interfaces and DC01/DC02 upstream servers. The Clinical client lease was directly observed (`10.10.10.150`, DHCP Server `10.10.70.12`). The owner asked to treat the relay work as complete for his assigned scope and to proceed without the remaining client checks; that is recorded as his decision, not as verification. Still untested and therefore still `PENDING`: Admin and Guest client leases through the relay, and controlled DHCP failover takeover and lease continuity on the partner server.


**Share/NTFS inspection (2026-12-09):** Read-only ACL review identified `Everyone: FullControl` on DC01 HR/IT NTFS roots; DC02 department folders currently show BUILTIN\Users read/execute and create/append rights with department groups present only in SMB share ACLs; DC02 share-path existence needs verification for several E: paths. No ACL changes were made. Resolve DC01 SIDs and verify DC02 volumes/paths before preparing least-privilege ACL changes. SYSVOL permissions remain untouched.


**File Services follow-up (2026-12-09) — superseded on the volume reading, kept for the record:** DC02 `Test-Path` reports the HR, Profiles and users data share paths on E: are missing, while the Billing/Emergency/IT/Nursing/Pharmacy/Radiology paths on F: exist. The earlier reading of E: as a full data volume and of F: as ~10.1 GB free is superseded by the DC02 storage clarification below: E: is the optical DVD drive and F: is the `NileCare-Data` volume (~9.41 GB free at the time of the screenshot). No share or ACL changes have been made. Resolve the DC01 HR/IT share SIDs before correcting paths or permissions.


**Additional File Services findings (2026-12-09):** DC02 E: is the optical DVD drive, while F: is the healthy NileCare-Data volume (~9.41 GB free). HR/Profiles/users data shares point to unavailable E: paths, so their intended replacement locations on F: must be identified. DC01 SIDs ending `-1121`, `-1116`, `-500` remain unresolved by `SecurityIdentifier.Translate`; compare their SID namespace with the current domain and query AD objects before modifying ACLs. No storage, share, or ACL changes made.


**DC02 storage clarification (2026-12-09):** Screenshot confirms E: is the optical DVD drive and F: is the healthy `NileCare-Data` volume (~9.41 GB free). Previous zero-size E: output was not a failed data disk. HR, Profiles, and users data SMB shares still reference non-existent E: paths; inspect F: directory layout and choose intended paths before repointing shares.


**DFSR Department Data membership verified (2026-12-09):** Both DCs report the configured replicated-folder membership Enabled: DC01 `E:\NileCare\Departments`, DC02 `F:\NileCare\Departments`. This does not establish SMB share-path alignment or content/ACL parity; actual directory inventories and share mappings remain to be reconciled.


**DFSR/share path detail (2026-12-09):** DC01 has `E:\NileCare\Departments\IT` and `E:\Departments\HR` / `E:\Departments\IT`; it lacks `E:\NileCare\Departments\HR`. DC02 has `F:\NileCare\Departments\IT` but no `F:\NileCare\Departments\HR`. The DC01 IT share points outside the DFSR root; HR on DC01 is also outside the DFSR root and not present under the DC02 replicated root. No data or share changes made pending content comparison and path design confirmation.


**IT content comparison status (2026-12-09):** Manifest comparison is inconclusive. DC01 legacy IT path contains one file but hashing fails with Access Denied; the script emitted a digest despite the error, so its digest is invalid for comparison. The two DFSR-root IT folders and DC01 HR path enumerate zero files. Inspect ACL/owner on the denied file and parent folders, then rerun a fail-closed manifest. No file or ACL changes made.


**IT test-folder ACL recovery (2026-12-09):** On DC01, ownership and BUILTIN\Administrators FullControl were restored only on `E:\Departments\IT\New folder` and its child file. Hashing now succeeds; the file is empty (SHA256 `E3B0...`). This validates access to the test file only; no department-wide ACL changes made.


**Legacy ACL SID finding (2026-12-09):** Current domain SID is `S-1-5-21-444392738-327717261-363463681`, while old HR/IT ACL entries use `S-1-5-21-35511398-2390285471-4228557215`. The old `...-500` object is not found in the current domain. Check for any trust to the old SID namespace before removing those ACEs; then replace only with current intended department groups.


## 2026-12-09 Mahmoud implementation update: pfSense, DC01/DC02 and backup

### fw01 / pfSense (reported configured)
- pfSense CE version reported as `2.9.2-RELEASE`.
- Eight adapters/interfaces assigned: WAN on VMnet8; CLINICAL `10.10.10.1/24`; ADMIN `10.10.20.1/24`; MEDICAL `10.10.30.1/24`; DMZ `10.10.40.1/24`; GUEST `10.10.50.1/24`; MGMT `10.10.60.1/24`; SERVERS `10.10.70.1/24`. WebGUI access from MGMT was reported working.
- DNS Resolver enabled; upstream forwarders `1.1.1.1` and `9.9.9.9`; domain override `nilecare.local` to DC01; host overrides reported for emr01, pacs01 and portal01.
- DHCP Relay configured for CLINICAL, ADMIN and GUEST with DC01/DC02 as destinations. The Clinical lease is directly observed; Admin/Guest client leases and takeover behaviour are not yet independently evidenced.
- Initial firewall aliases/interface rules were created. Exact rule ordering, default-deny behaviour, logging, Guest isolation, WAN NAT/443 and IDS forwarding still require review and functional evidence. Do not mark Gate 1 PASS yet.

### DC01 / DC02 (configured and observed)
- Domain `nilecare.local` / NetBIOS `NILECARE`. DC01 `10.10.70.11` is PDC and holds FSMO roles; DC02 `10.10.70.12` is an additional DNS/Global Catalog domain controller.
- AD replication was observed successful across all five naming contexts with zero failures in the latest `repadmin /replsummary`. SYSVOL and NETLOGON are published on both DCs. Both reported DFSR State 4 for SYSVOL and the Department Data replicated folder.
- DHCP scopes Clinical, Admin and Guest are active; legacy `192.168.1.0/24` scope is inactive. Both DCs are authorised. DHCP failover `NileCare-DHCP-Failover` is LoadBalance 50/50, State `Normal`.
- Clinical client obtained `10.10.10.150/24`, gateway `10.10.10.1`, DNS `10.10.70.11` and `10.10.70.12`, suffix `nilecare.local`, DHCP Server `10.10.70.12`.
- OUs, department OUs, users, groups and computers were created; latest inventory recorded 16 users, 63 groups and 3 computer objects. Eleven GPOs exist. Security-Baseline was linked to Domain Controllers OU and was observed in DC01 gpresult; SMB signing and LM compatibility settings were observed.
- AppLocker GPO collections (EXE/MSI/Script/Appx) are currently AuditOnly; AppIDSvc is Running/Automatic. Enforcement on Windows 11 Education is not yet evidenced.
- HR/IT FSRM quotas (5 GB each) and executable file screens are configured; functional client-side screening proof remains pending.
- The DFSR Department Data group and `Departments` folder are configured (DC01 `E:\NileCare\Departments`, DC02 `F:\NileCare\Departments`). This does not prove all SMB shares are aligned or data/ACLs are equivalent.

### Known unresolved Windows items
- DC01 HR/IT NTFS roots were observed with `Everyone: FullControl`; legacy ACL entries use a different domain SID namespace. No AD trust was reported. ACL exports and intended replacement groups must be confirmed before narrowly removing obsolete entries.
- DC02 HR, Profiles and users-data SMB shares still reference old/nonexistent E: paths. On DC02, E: is the DVD drive and F: is `NileCare-Data`. F:\NileCare\Departments currently contains Billing, Emergency, IT, Nursing, Pharmacy and Radiology, but no HR folder. DC01 HR/IT paths also do not consistently sit under the configured DFSR root. Do not recreate/repoint shares or alter data until authoritative paths, file inventories and ACL backups are agreed.
- A domain password-policy command was issued with `MinPasswordLength=1`, `ComplexityEnabled=False` and `PasswordHistoryCount=0`. This is a temporary lab relaxation, conflicts with the design baseline, and must be re-read and restored to the approved policy before security acceptance.
- The previous DFSR RPC 1722 errors were followed by matching successful Event 5004 connections. Keep monitoring; no SYSVOL database reset/recovery is justified by the recorded evidence.

### Backup state
- Windows Server Backup feature installed on DC01.
- A new 30 GB VMware virtual disk was initialized GPT and formatted NTFS as `F:` label `NileCare-Backup`; reported free space after formatting was about 27.42 GB.
- VMware Shared Folder `\\vmware-host\Shared Folders\NileCare-Backups` maps to host folder `D:\NileCare-Backups`; a test file was created successfully from DC01, confirming write access.
- DC01 System State backup was started to `F:` on 2026-12-09 at 21:59. The last visible console output was still enumerating files (18,538 identified); successful completion and `wbadmin get versions -backupTarget:F:` are not yet recorded. No restore test or verified copy to the host archive is recorded.
- This local F: run is an interim backup test, not proof that the B8 target architecture (`\\DC02\Backups` plus DC02/Restic/Blob retention) is complete.

Gate 1 and Gate 2 remain PARTIAL. User-visible console activity is documented, but the raw evidence files and independent review required for acceptance are not yet complete.
