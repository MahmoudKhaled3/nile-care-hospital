# Progress log (dated implementation notes)

Dated notes moved out of `team/STATUS.md` on 2026-12-11 so the status page stays a summary.
The text below is unchanged; only its location moved. Nothing here is a gate pass, and no
state here overrides [`team/STATUS.md`](STATUS.md), [`team/EVIDENCE-INDEX.md`](EVIDENCE-INDEX.md)
or [`report/DECISIONS.md`](../report/DECISIONS.md).

---

## 2026-12-12 Data produced, Chapters 1-2 written, team files consolidated

- **Both datasets now exist.** Synthea v4.0.0 on JDK 17 with seed `20261212` produced 10 patients and
  18 CSV tables (320 encounters, 4,103 observations, 263 conditions, 704 procedures, 89 medications,
  151 immunisations). Two LungCT-Diagnosis series were fetched from the TCIA public API: 58 images,
  30.6 MB uncompressed, subject identifiers `R_172` and `R_157`, birth date empty in every file. Every
  artifact is hashed in [`team/data/hashes-sha256.txt`](data/hashes-sha256.txt) and the manifest in
  [`team/data/data-manifest.md`](data/data-manifest.md) records version, licence, seed, command and
  counts. `team/data/generate-data.sh` reproduces both datasets from scratch.
- **Why the images are not committed.** 30.6 MB of DICOM inside git would travel in every clone and
  every patch. The manifest pins the collection, the DOI, both series identifiers and the SHA-256 of
  each archive and image, so the bytes can be re-fetched and verified instead.
- **Chapters 1-2 rewritten** as `report/chapters-1-2.md`, with the data results folded in and every
  value that depends on an unexecuted gate written as a target rather than a result. The legal section
  states the technical facts of the Azure design and records that a legal opinion on cross-border data
  flow is outside the report's scope.
- **New source and policy reviews.** `report/source-compliance-review-log.md` records each data and
  legal claim with the source it was checked against, and `report/policy-control-evidence-review.md`
  maps every Chapter 10 policy statement to the control that implements it and to the evidence that
  exists today. Both reviews correct Chapter 10 where it described a designed control as an operating
  one: AppLocker is in audit mode, Wazuh rule 100130 is verified in the rule tester only, Windows LAPS
  is not yet configured, and backup immutability is provisioned but never restore-tested.
- **Team files consolidated.** The brief and handoff of a team member who left the project were
  removed, along with the two folders that held that member's drafts; their content is superseded by
  `team/data/` and `report/chapters-1-2.md`. The team plan, Appendix D, the workflow table, the
  integration playbook, the status row and the Linux build workstream handoff were updated so the repository reads as
  one author's work, and the declaration in section 14 of the design package is now in the first
  person singular.
- **Nothing here is a gate pass.** Gate 3 to Gate 6 remain `PENDING`: the import of both datasets into
  `emr01` and `pacs01` has not run, so the observed counts in the manifest stay empty.

---

## 2026-12-10 Suricata / pfSense progress addendum


Mahmoud reports and supplied UI screenshots showing Suricata package version `7.0.10` installed on pfSense CE `2.9.2-RELEASE`. Hardware Checksum Offloading, TSO and LRO were disabled after the package warning. ET Open rules downloaded successfully (MD5 `4f7a5f93353a52d878a2f727bec09657`; update result `success`). Suricata is running with Blocking Mode `DISABLED` on WAN, CLINICAL, DMZ, SERVERS, MEDICAL and GUEST. ADMIN and MGMT are not configured as Suricata inspection interfaces. EVE JSON output is enabled to FILE; EVE alert output and Send Alerts to System Log are enabled. `Block Offenders` is disabled, Run Mode is AutoFP, Detect Engine Profile is Medium, and Promiscuous Mode is enabled. ET Open categories were selected for attack-response, botcc.portgrouped, compromised, DNS, exploit, exploit-kit, malware, scan and web-server detection. The Alerts page showed HTTP response excessive-header-repetition and TCP stream excessive-retransmissions alerts (Priority 3); these are detections, not proof of compromise. Raw screenshots/log files have not yet been saved to the controlled evidence folder, so evidence maturity remains `STAGED`. Remote syslog is configured for `10.10.60.21:514/UDP` with LANMGMT source address, and an MGMT UDP/514 pass rule to SIEM01 is documented; delivery could not be tested because SIEM01 is not yet provisioned/available. pfSense ping to `10.10.60.21` received 0/4 replies. Gate 1 remains `PARTIAL`; Wazuh integration and event receipt are pending the SIEM workstream's SIEM01 handoff.

---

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

---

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
