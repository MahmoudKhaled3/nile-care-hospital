# Nile Care project status

Last reviewed: 2026-12-09

This is the supervisor-facing summary. Package states are `PENDING`, `IN PROGRESS`, `READY FOR REVIEW`, `ACCEPTED`, `PARTIAL`, or `BLOCKED`; evidence maturity is `NOT RUN`, `STAGED`, `REPRODUCED`, or `MEASURED`. `ACCEPTED` means the owner's Pull Request was independently reviewed and merged into `main`. Checklist items use `DONE`, `PARTIAL`, `BLOCKED`, or `PENDING`. No state is a gate pass without the required evidence.

| Owner | Package | Package state | Evidence maturity | Tracking issue | Latest PR | Current result / next action |
|---|---|---|---|---|---|---|
| Mahmoud | fw01, VMware networks, Windows, final integration | `PARTIAL` | `STAGED` | [Issue #1](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/1) | `<PENDING>` | Gate 1: VMnet10 and VMnet16 have screenshots from the earlier host; VMnet12/13/14/15/17 remain unverified. Recheck all networks read-only on the final laptop before sign-off. |
| Youssef Al-Sayed | emr01, pacs01, portal01, lin-client, Ansible | `IN PROGRESS` | `NOT RUN` | [Issue #2](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/2) | `<PENDING>` | Handoff skeleton, build-notes template and Ansible drafts submitted (`team/HANDOFF-Youssef-Al-Sayed.md`, `team/linux-build-notes.md`, `team/youssef-linux/ansible/`). Only YAML parsing was checked; no VM built and no playbook run yet. Next: ISO hash, build emr01, then run Ansible syntax-check/ping once Shaker hands over siem01. |
| Iprahim Said | cloud-dr, Azure networking, VPN, Blob, Monitor | `PARTIAL` | `MEASURED` | [Issue #3](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/3) | `<PENDING>` | Azure resources provisioned in `spaincentral` (`Standard_D2s_v4`, `vnet-dr` `172.16.0.0/16`, `nsg-dr`, `cloud-dr` Public IP `158.158.106.107` / Private `172.16.10.10`, `nilecarebkup561983` 365-day immutability + versioning, Monitor alerts `cloud-dr-cpu` & `blob-capacity`, `VM deallocated`) per `team/azure-resources.txt`. Region/SKU switched from `swedencentral`/`Standard_B2ats_v2` due to subscription `sys.regionrestriction` policy; awaiting Mahmoud sign-off on deviation and Gate 3 for Gate 4 VPN/replica live peering. |
| Mahmed Salh | Synthea/DICOM provenance, Chapters 1-2, references, compliance | `PENDING` | `NOT RUN` | [Issue #4](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/4) | `<PENDING>` | Submit source/licence/hash manifest and reviewed references. |
| Mahmed Shaker | siem01, Wazuh, diagrams, evidence, report QA | `PENDING` | `NOT RUN` | [Issue #5](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/5) | `<PENDING>` | Submit base siem01 handoff, evidence register, and report QA notes. |

## Gate state

| Gate | State | Evidence / next action |
|---|---|---|
| Gate 1 - VMware networks and fw01 | `PARTIAL` | VMnet10 and VMnet16 screenshots exist outside this repository; verify VMnet12/13/14/15/17 read-only before sign-off. |
| Gate 2 - Windows and AD | `<PENDING>` | Requires accepted Mahmoud Windows handoff and actual dcdiag/DNS/DHCP evidence. |
| Gate 3 - Linux base and Ansible | `<PENDING>` | Requires Youssef handoff and Shaker's base siem01 handoff. |
| Gate 4 - Azure and IPsec | `<PENDING>` | Requires Iprahim cloud evidence and Youssef replication prerequisites. |
| Gate 5 - Wazuh and integrated monitoring | `<PENDING>` | Requires Shaker's Wazuh evidence with Mahmoud's Suricata/pfSense inputs. |
| Gate 6 - Backup, restore, and release | `<PENDING>` | Requires measured restore evidence, report QA, and Mahmoud final sign-off. |

## Update rule

Every work PR updates the relevant row with package state, evidence maturity, tracking issue, active PR, exact files, sanitised evidence summary, measured values or `<PENDING>`, errors/fixes, deviation from A, and next dependency. After the work PR is merged, Mahmoud opens a status-only PR to change the package state to `ACCEPTED`, link the merged PR, and close the tracking issue. The independent reviewer and review date are recorded in that status-only PR.


## 2026-12-09 Windows / AD progress addendum

Mahmoud's Windows/AD work has advanced and is now documented in [WINDOWS-AD-PROGRESS-2026-12-09.md](WINDOWS-AD-PROGRESS-2026-12-09.md).

- **Gate 2 remains `PARTIAL`, not accepted.** DC01/DC02 AD replication was observed successful for all five naming contexts, with zero failures in the latest `repadmin /replsummary` checks.
- Both DCs are authorised in AD for DHCP. The existing `NileCare-DHCP-Failover` relationship is LoadBalance 50/50 and reports `Normal`; real client lease and failover tests remain pending.
- Both DCs publish SYSVOL and NETLOGON. Both report DFSR State 4 for SYSVOL and Department Data. DC02 Event 4604 confirms initial SYSVOL sync with DC01; Events 2212/2214 show successful recovery after an unexpected shutdown.
- DC01 Event 5008 errors at 17:59 still require full-message review. Department share names/paths differ between DCs, so share-content replication and ACL parity are not yet accepted.
- Remaining Gate 2 work: full 5008 review, fresh dcdiag/repadmin evidence, client DNS/DHCP and DHCP failover tests, share/NTFS/SMB permission validation, FSRM, drive mapping and GPO client tests, AppLocker enforcement evidence, and System State backup/restore validation.


**User-confirmed completion (2026-12-09):** DHCP Relay setup is considered complete for the user's assigned scope. Configuration has CLINICAL, ADMIN, and GUEST downstream interfaces and DC01/DC02 upstream servers. Clinical client lease was directly verified (`10.10.10.150`, DHCP Server `10.10.70.12`). Admin/Guest lease acquisition and failover takeover were not independently tested in this session; recorded as user-confirmed complete rather than independently verified.


**Share/NTFS inspection (2026-12-09):** Read-only ACL review identified `Everyone: FullControl` on DC01 HR/IT NTFS roots; DC02 department folders currently show BUILTIN\Users read/execute and create/append rights with department groups present only in SMB share ACLs; DC02 share-path existence needs verification for several E: paths. No ACL changes were made. Resolve DC01 SIDs and verify DC02 volumes/paths before preparing least-privilege ACL changes. SYSVOL permissions remain untouched.


**File Services follow-up (2026-12-09):** DC02 `Test-Path` reports the HR, Profiles, and users data share paths on E: are missing; department paths for Billing/Emergency/IT/Nursing/Pharmacy/Radiology on F: exist. E: reports Healthy with zero free space; F: reports Healthy with ~10.1 GB free. No share or ACL changes have been made. Verify E: volume identity/capacity and resolve DC01 HR/IT share SIDs before correcting paths or permissions.


**Additional File Services findings (2026-12-09):** DC02 E: is the optical DVD drive, while F: is the healthy NileCare-Data volume (~9.41 GB free). HR/Profiles/users data shares point to unavailable E: paths, so their intended replacement locations on F: must be identified. DC01 SIDs ending `-1121`, `-1116`, `-500` remain unresolved by `SecurityIdentifier.Translate`; compare their SID namespace with the current domain and query AD objects before modifying ACLs. No storage, share, or ACL changes made.


**DC02 storage clarification (2026-12-09):** Screenshot confirms E: is the optical DVD drive and F: is the healthy `NileCare-Data` volume (~9.41 GB free). Previous zero-size E: output was not a failed data disk. HR, Profiles, and users data SMB shares still reference non-existent E: paths; inspect F: directory layout and choose intended paths before repointing shares.


**DFSR Department Data membership verified (2026-12-09):** Both DCs report the configured replicated-folder membership Enabled: DC01 `E:\NileCare\Departments`, DC02 `F:\NileCare\Departments`. This does not establish SMB share-path alignment or content/ACL parity; actual directory inventories and share mappings remain to be reconciled.


**DFSR/share path detail (2026-12-09):** DC01 has `E:\NileCare\Departments\IT` and `E:\Departments\HR` / `E:\Departments\IT`; it lacks `E:\NileCare\Departments\HR`. DC02 has `F:\NileCare\Departments\IT` but no `F:\NileCare\Departments\HR`. The DC01 IT share points outside the DFSR root; HR on DC01 is also outside the DFSR root and not present under the DC02 replicated root. No data or share changes made pending content comparison and path design confirmation.


**IT content comparison status (2026-12-09):** Manifest comparison is inconclusive. DC01 legacy IT path contains one file but hashing fails with Access Denied; the script emitted a digest despite the error, so its digest is invalid for comparison. The two DFSR-root IT folders and DC01 HR path enumerate zero files. Inspect ACL/owner on the denied file and parent folders, then rerun a fail-closed manifest. No file or ACL changes made.


**IT test-folder ACL recovery (2026-12-09):** On DC01, ownership and BUILTIN\Administrators FullControl were restored only on `E:\Departments\IT\New folder` and its child file. Hashing now succeeds; the file is empty (SHA256 `E3B0...`). This validates access to the test file only; no department-wide ACL changes made.


**Legacy ACL SID finding (2026-12-09):** Current domain SID is `S-1-5-21-444392738-327717261-363463681`, while old HR/IT ACL entries use `S-1-5-21-35511398-2390285471-4228557215`. The old `...-500` object is not found in the current domain. Check for any trust to the old SID namespace before removing those ACEs; then replace only with current intended department groups.
