# Windows / Active Directory Progress and Troubleshooting Log

**Date:** 2026-12-09  
**Domain:** `nilecare.local`  
**DC01:** `10.10.70.11` (PDC / all FSMO roles)  
**DC02:** `10.10.70.12` (additional DC, DNS, Global Catalog)  
**Status:** PARTIAL / IN PROGRESS. Lab command output was reviewed, but Gate 2 still requires client-side tests and evidence capture.

## 1. Work completed and observed

| Area | Observed result |
|---|---|
| AD domain and DCs | `nilecare.local`; DC01 and DC02 are present |
| AD replication | `repadmin /showrepl` succeeded for all five naming contexts on both DCs; `repadmin /replsummary` showed 0 failures in both directions |
| DNS / Kerberos | LDAP and Kerberos SRV records resolve for both DCs; DC02 secure-channel test succeeded; Kerberos ticket for NILECARE.LOCAL observed |
| OUs / groups / users | NileCare OU hierarchy, department OUs, security groups and synthetic test users were created; retain final exports as evidence |
| DHCP scopes | Clinical 10.10.10.0/24, Admin 10.10.20.0/24, Guest 10.10.50.0/24 active; legacy 192.168.1.0/24 inactive |
| DHCP authorization | `Get-DhcpServerInDC` lists DC01 (10.10.70.11) and DC02 (10.10.70.12) |
| DHCP failover | `NileCare-DHCP-Failover`, LoadBalance 50/50, State `Normal`, all three scopes assigned |
| SYSVOL / NETLOGON | Both shares are present on DC01 and DC02 |
| DFSR | Both DCs report State 4 for `Domain System Volume / SYSVOL Share` and `NileCare-Department-Data / Departments` |
| SYSVOL initial sync | DC02 Event 4604 confirms initial SYSVOL sync completed with DC01 |
| DFSR recovery | DC02 Events 2212 then 2214 show recovery after unexpected shutdown on C: and F: |
| DFSR connectivity | DC01 Event 5008 at 17:59 reported RPC 1722 to DC02 for both replication groups; at 18:25:44, Event 5004 confirmed successful inbound connections from DC02 for both groups, using the same connection IDs |
| Department shares | Share names/paths differ between DC01 and DC02; content and ACL equivalence are not yet proven |

### DHCP details observed
- Clinical: 10.10.10.100–200, router 10.10.10.1, DNS 10.10.70.11, domain `nilecare.local`.
- Admin: 10.10.20.100–200, router 10.10.20.1, DNS 10.10.70.11.
- Guest: 10.10.50.50–250, router 10.10.50.1, two-hour lease.
- Failover is already configured. Do not create another relationship or duplicate independent scopes.

## 2. Problems encountered and remediation

### AD replication: KDC discovery and RPC failures
**Symptoms:** Initial replication errors 1908 (KDC could not be found) and 1722 (RPC server unavailable).

**Checks/fixes performed:** Checked time sync (offset approximately 70 ms), DNS LDAP/Kerberos SRV records, KDC/Netlogon/NTDS/DNS/RPC services, DC02 secure channel (`Test-ComputerSecureChannel`, `nltest /sc_query:nilecare.local`), and Kerberos ticket acquisition. Retried replication with `repadmin /replicate`.

**Outcome:** Subsequent `repadmin /showrepl` succeeded for all five naming contexts on both DCs; `repadmin /replsummary` showed zero failures in both directions.

### Remote Event Log access to DC02
**Symptom:** Remote Event Log queries failed because DC02 used the Public firewall profile and Remote Event Log Management rules were disabled.

**Fix:** Enabled the Remote Event Log Management firewall group on DC02, scoped to DC01 (10.10.70.11), with profiles set to Any.

**Outcome:** `Get-WinEvent -ComputerName DC02` from DC01 subsequently succeeded.

### DFSR interruption after unexpected VM shutdown
**Symptoms:** Historical DFSR 5002/5014 errors included RPC 1753, 1726 and 1723. DC02 logged Event 2212 after an unexpected shutdown.

**Recovery observed:** DFSR service is running; Event 2214 confirms recovery on C: and F:; Event 1206 confirms successful configuration contact; Event 4604 confirms DC02 completed initial SYSVOL sync with DC01; both DCs report State 4 for SYSVOL and Department Data; SYSVOL and NETLOGON are shared on both.

**Follow-up evidence (DC01, 2026-12-09):** Full Event 5008 messages show RPC error 1722 (RPC server unavailable) to partner DC02 (10.10.70.12) for both `Domain System Volume` and `NileCare-Department-Data` at 17:59:08. At 18:25:44, Event 5004 reports successful inbound connections from DC02 for both groups. The 5004 records use the exact same connection IDs and replication group IDs as the earlier 5008 errors. This is strong evidence that the failed connections subsequently recovered. Combined with State 4 on both DCs and the published SYSVOL/NETLOGON shares, there is no current DFSR connection failure demonstrated by this event pair.

**Backlog follow-up (DC01, 2026-12-09):** `Get-DfsrBacklog` was run in both directions for `Domain System Volume` / `SYSVOL Share` (DC01 → DC02 and DC02 → DC01). Both commands returned to the prompt without listing any backlog files or errors. This is consistent with an empty SYSVOL backlog in both directions at the time of the check. The raw command output should be retained as evidence; if strict numeric confirmation is required, rerun with `-Verbose` or `dfsrdiag backlog` and capture the explicit backlog count. Continue normal monitoring; do not perform authoritative/non-authoritative SYSVOL restore or delete DFSR databases without new evidence.

### DHCP authorization startup warnings
Earlier DC02 diagnostics included DHCP Events 423/416 indicating the service could not find an authorised directory server during startup. Current checks show both DCs authorised, DHCPServer running on DC02, and failover State `Normal`.

**Open item:** Review fresh DHCP Server events and perform client lease and failover tests. Historical startup events alone do not prove a current failure.

### DNS registration detail
DC02 A record resolves to 10.10.70.12. A link-local IPv6 AAAA record was also observed. No outage has been attributed to it. Review IPv6 design before changing registration; do not delete records speculatively.

## 3. Important distinction: DFSR State 4 does not prove all department shares match
Both DCs report State 4, but share names and paths differ. DC01 lists HR, IT, Profiles and users data among its shares; DC02 additionally lists Billing, Emergency, Nursing, Pharmacy and Radiology. This may reflect separate local share definitions and/or replication-folder configuration.

Before claiming department-file replication is complete:
1. Export DFSR replicated-folder membership, connections and local paths from both DCs.
2. Map each intended department share to its authoritative folder path.
3. Validate content with harmless test files and hashes in an approved test directory.
4. Verify SMB share permissions and NTFS ACLs independently.
5. Resolve names such as `Emergency` versus planned `ER` only after confirming the design.

## 4. Remaining work for Gate 2

### Priority 1: close validation gaps
- [x] Retrieve full DC01 Event 5008 messages. They show RPC 1722 at 17:59:08; Event 5004 at 18:25:44 confirms successful inbound connections using the same connection IDs for both replication groups.
- [ ] Run fresh `repadmin /replsummary`, `repadmin /showrepl`, `dcdiag /s:DC01 /q` and `dcdiag /s:DC02 /q`.
- [ ] Validate DNS forward/reverse lookups and DC locator records from a domain client.
- [ ] Review fresh DHCP Server logs on both DCs.
- [x] Test a real Clinical client lease through the pfSense relay: client received 10.10.10.150 from DC02 (10.10.70.12). Admin/Guest client leases remain unverified by captured client output.
- [ ] Perform a controlled DHCP failover takeover test and verify lease continuity on the partner; the relationship configuration alone is not proof of takeover.
- [x] Inspect full DFSR Event 5008 messages: RPC 1722 at 17:59 followed by Event 5004 successful inbound connections at 18:25 using matching connection IDs.
- [x] Run `Get-DfsrBacklog` for SYSVOL in both directions; both commands returned no backlog entries and no errors. Retain output; obtain explicit numeric confirmation if required.

### Priority 2: file services and policies
- [ ] Reconcile DC01/DC02 share names, paths and DFSR membership. State 4 alone does not prove every share is replicated.
- [ ] Complete and test SMB share permissions and NTFS ACLs.
- [x] Configure HR and IT FSRM quotas at 5 GB and executable file screens (configuration observed); [ ] complete harmless client-side file-screening test and preserve event evidence.
- [ ] Configure `Drive-Mapping-Dept` GPO; it was previously observed without drive-mapping preference items.
- [ ] Review Security-Baseline and test linked GPOs with `gpresult` on a domain client.
- [ ] Keep AppLocker in audit/disabled mode until allow rules are complete; then test enforcement on Windows 11 Education.
- [ ] Verify RDP/RPC restrictions, USB block, Windows Firewall and update deferral on intended targets.

### Priority 3: backup and acceptance
- [ ] Configure Windows System State backup and perform restore validation.
- [ ] Capture sanitised command output/screenshots and add them to the evidence index.
- [ ] Re-run the Gate 2 test matrix from a joined Windows client.
- [ ] Update supervisor status only after evidence review.

## 5. Gate 2 assessment
**PARTIAL / IN PROGRESS.** AD replication, secure channel, DNS locator checks, DHCP authorization/failover configuration, SYSVOL/NETLOGON publication and DFSR State 4 have been observed. DC01's RPC 1722 Event 5008 errors at 17:59 were followed by successful Event 5004 inbound connections at 18:25 using the same connection IDs for both replication groups. `Get-DfsrBacklog` for SYSVOL returned no entries in either direction, consistent with an empty backlog at query time. Gate 2 is not accepted yet because client-side DNS/DHCP tests, failover testing, department share/ACL validation, GPO client evidence and backup/restore evidence remain outstanding.

## 6. Operational safety
- Never publish credentials, private keys, PSKs, patient data or unredacted configuration exports.
- Do not run SYSVOL recovery procedures while both DCs report normal DFSR state unless new evidence justifies them.
- A configured service, share, GPO or failover relationship is not a passed test until client-side validation and evidence are captured.


**DHCP Relay / Clinical client test (2026-12-09) — PARTIAL:** VMware `win-client` was moved from VMnet17 (SERVERS) to VMnet10 (Clinical) and its guest NIC switched from static addressing to automatic IPv4/DNS. `ipconfig /renew` succeeded and the client received `10.10.10.150/24`, gateway `10.10.10.1`, DNS servers `10.10.70.11` and `10.10.70.12`, DNS suffix `nilecare.local`, and DHCP Server `10.10.70.12` (DC02). This confirms the Clinical relay path and that DC02 issued the lease. The owner asked to treat the DHCP Relay work as complete for his assigned scope and to proceed without further Admin/Guest client checks; that decision is recorded here, but it is not verification. Still untested: Admin and Guest client leases through the relay, and DHCP failover takeover and lease continuity on the partner server.

**win-client current network: `<PENDING>`.** The VM was moved to VMnet10 for this test. Whether it was returned to VMnet17 (SERVERS) is not recorded and must be confirmed before the Gate 2 client DNS and GPO tests, which depend on the client sitting on the intended VLAN.


## 2026-12-09 Share / NTFS ACL inspection follow-up

Read-only `Get-SmbShare` / `Get-SmbShareAccess` and `Get-Acl` output was collected from DC01 and DC02.

- DC01 HR and IT NTFS ACLs each show `Everyone: FullControl` (non-inherited). The share ACLs are narrower and use unresolved domain SIDs; map those SIDs to intended AD groups before changing ACLs.
- DC01 Profiles and `users data` NTFS ACLs show BUILTIN\Users read/execute plus create/append rights (inherited in part), while their SMB share permissions grant Everyone Full. Review intended profile/home-folder access model before tightening.
- DC02 department folders Billing, Emergency, Nursing, Pharmacy and Radiology show SYSTEM and BUILTIN\Administrators FullControl, CREATOR OWNER, and BUILTIN\Users read/execute plus create/append rights. The relevant department groups are not visible in the captured NTFS ACL output, although SMB share permissions grant those groups Change. Validate effective access; add group NTFS Modify only after confirming intended folder model and backing up ACLs.
- DC02 `Get-Acl` returned path-not-found for `E:\Departments\HR`, `E:\Departments\IT`, `E:\Profiles`, and `E:\users data`, despite corresponding share entries being listed earlier. Verify the actual share paths, volume state, and `Test-Path` results before further ACL work.
- SYSVOL NTFS ACL output on both DCs includes inherited/default system and authenticated-user entries represented partly as numeric `FileSystemRights` flags. Do not edit SYSVOL permissions manually; preserve the native AD/DFSR-managed ACLs.

**Assessment:** Share/NTFS permission parity remains unverified. No ACL changes were made. Next steps are path/volume verification on DC02 and resolving the domain SIDs on DC01, followed by a documented least-privilege ACL plan and backup before changes.


**DC02 share-path / volume inspection (2026-12-09) — SUPERSEDED on the E:/F: reading:** the share-path findings in this entry remain valid (the HR, Profiles and users-data shares point at paths that do not exist), but its volume reading is superseded by the DC02 storage clarification of the same date. As originally recorded: `Test-Path` confirmed the share backing paths `E:\Departments\HR`, `E:\Profiles` and `E:\users data` do not exist on DC02, while the Billing/Emergency/IT/Nursing/Pharmacy/Radiology paths under `F:\NileCare\Departments\...` do; `Get-Volume` reported E: Healthy with `SizeRemaining` 0 and F: Healthy with about 10.1 GB remaining. Do not rely on the 10.1 GB figure or on E: being a full data volume: E: is the optical drive, and the later screenshot reported about 9.41 GB free on F:.


**DC02 E: volume follow-up (2026-12-09) — SUPERSEDED:** the conclusion that E: was an unavailable or stale data volume was wrong. `Get-Volume -DriveLetter E` returned an entry with no FileSystem or label, `Size = 0` and `SizeRemaining = 0`, and `Get-ChildItem E:\` failed, which was read at the time as a failed data disk. The DC02 console screenshot shows E: is the optical DVD drive and F: is the mounted, usable `NileCare-Data` volume. The share-path finding still stands: the HR, Profiles and users-data shares point at E: paths that do not exist. Do not attach, format, initialize or repoint anything until the intended F: directories are chosen.

**DC01 SID lookup follow-up (2026-12-09):** `SecurityIdentifier.Translate(NTAccount)` returned `UNRESOLVED` for SIDs ending in `-1121`, `-1116`, and `-500` (prefix `S-1-5-21-35511398-2390285471-4228557215`). This does not yet establish whether these are stale objects from the previous domain, deleted principals, or a name-resolution issue. Compare the SID prefix with `(Get-ADDomain).DomainSID` and query each exact SID with `Get-ADObject -Identity` before changing ACLs. The `-500` RID commonly denotes the built-in Administrator account of that SID namespace, but the namespace ownership must be verified first.


**Correction from DC02 console screenshot (2026-12-09):** The apparent E: zero-size/no-filesystem entry is the DVD drive, not a failed data disk. File Explorer shows `E:` as DVD Drive and `F:` as `NileCare-Data` with approximately 9.41 GB free. The data volume is mounted and usable. The three SMB shares `HR`, `Profiles`, and `users data` still point to old/nonexistent E: paths; determine intended target directories on F: before updating their share paths. Do not diagnose this as disk failure or alter the volume.


**DC02 F: directory inventory (2026-12-09):** `F:\` contains `F:\NileCare\Departments`; its current child directories are Billing, DfsrPrivate, Emergency, IT, Nursing, Pharmacy, and Radiology. There is no HR directory under this root, and there are no `F:\Profiles` or `F:\users data` folders. DC02 SMB shares HR, Profiles, and users data still point at unavailable E: paths. Do not repoint/create these shares until DFSR membership and the intended data ownership/hosting design are confirmed. Existing department paths on F: for Billing/Emergency/IT/Nursing/Pharmacy/Radiology are present.


**DFSR Department Data membership confirmation (2026-12-09):** `Get-DfsrMembership -GroupName "NileCare-Department-Data"` was run on both DC01 and DC02. Both queries return the same AD membership configuration: DC01 `Departments` content path `E:\NileCare\Departments`, Enabled=True; DC02 `Departments` content path `F:\NileCare\Departments`, Enabled=True; PrimaryMember=False on both. This confirms configured membership/path pairing, not that all SMB shares point into these paths or that content/ACLs are equivalent. DC01 HR/IT shares were previously observed at `E:\Departments\HR` and `E:\Departments\IT`, while DC02 IT is `F:\NileCare\Departments\IT`; DC02 HR/Profiles/users data still point to unavailable E: paths. Verify actual folder inventories and the intended share-to-replicated-folder mapping before making changes.


**DFSR/share path reconciliation follow-up (2026-12-09):** DC01 path checks show `E:\NileCare\Departments\IT` exists, `E:\NileCare\Departments\HR` does not, while legacy share paths `E:\Departments\IT` and `E:\Departments\HR` both exist. DC02 inventory shows `F:\NileCare\Departments\IT` exists, but `F:\NileCare\Departments\HR` does not. Thus IT has a directory under the configured DFSR root on both members, but the existing DC01 IT SMB share still points outside that root; data equivalence between the two IT directories is not yet checked. HR currently exists only at the legacy DC01 path outside the configured DFSR root and is absent under both replicated-root paths. No share path or folder was changed. Profiles and users data are separate non-DFSR shares in current evidence and their intended hosting/replication design remains to be confirmed.


**IT folder manifest test follow-up (2026-12-09):** The first manifest script did not fail closed on hash errors and its output must not be treated as proof of equivalence. On DC01, `E:\Departments\IT` enumerated one file (`New folder\New Text Document.txt`) but `Get-FileHash` returned Access Denied; the script nevertheless printed a manifest for the successfully processed subset. `E:\NileCare\Departments\IT`, `E:\Departments\HR`, and DC02 `F:\NileCare\Departments\IT` enumerated zero files and produced the SHA256 of an empty manifest (`E3B0...`). This does not prove folder equivalence or that data is safely replicated. Next: inspect the denied file and parent-folder ACLs/owner, resolve read access using intended administrators/groups, then rerun a fail-closed manifest that records all hash errors and refuses to report a comparable digest if any file cannot be read. No data or ACL changes made.


**Legacy IT test-file ACL failure (DC01, 2026-12-09):** The single file under `E:\Departments\IT\New folder\New Text Document.txt` has owner SID `S-1-5-21-35511398-2390285471-4228557215-1110`; its displayed ACL grants FullControl only to SYSTEM. `icacls` cannot read the child folder or file (Access Denied), although the current elevated user is a member of BUILTIN\Administrators and the parent `E:\Departments\IT` grants Everyone FullControl plus SYSTEM and an unresolved SID FullControl. This confirms a child-level ACL/access issue. Recovery proposed narrowly for the test folder only: take ownership for BUILTIN\Administrators and grant that group FullControl recursively on `E:\Departments\IT\New folder`; then verify file hash. Do not broaden this recovery to the entire IT share or other department folders.


**IT test-folder ACL recovery (DC01, 2026-12-09):** Ownership of the isolated test folder `E:\Departments\IT\New folder` and its child file was successfully taken by BUILTIN\Administrators using `takeown /F ... /A /R /D Y`; BUILTIN\Administrators FullControl was granted recursively on that test folder only using `icacls`. Both objects processed successfully. `Get-FileHash` then succeeded for `New Text Document.txt` and returned SHA256 `E3B0C44298FC1C149AFBF4C8996FB92427AE41E4649B934CA495991B7852B855`, the standard hash of an empty file (0 bytes). This confirms read access was restored for the test file; it does not establish ACL health or content equivalence for the entire IT share. No broader ACLs were changed.


**DC01 old-domain SID investigation (2026-12-09):** Current `Get-ADDomain` reports DomainSID `S-1-5-21-444392738-327717261-363463681`. The unresolved file/share ACL SIDs use a different domain SID prefix `S-1-5-21-35511398-2390285471-4228557215`; `Get-ADObject` cannot find the old `...-500` SID in `DC=nilecare,DC=local`. This establishes that these ACE SIDs are not objects in the current domain namespace, but an external trust or orphaned legacy identity must be ruled out before deleting them. Check `Get-ADTrust -Filter *` and inventory current AD security groups; then remove only confirmed obsolete ACEs and replace intended access with current-domain groups. Do not broadly reset ACLs.


**Legacy SID trust/group review (DC01, 2026-12-09):** `Get-ADTrust -Filter *` returned no trusts. Current domain security-group inventory includes `GRP-IT-Admins`, `GRP-Doctors-ER`, `GRP-Nurses`, `GRP-Pharmacists`, `GRP-Billing`, and `GRP-Radiology`; no `GRP-HR` group was present in the output. Combined with the old ACL SID prefix not matching current DomainSID, and the old `...-500` object not existing in current AD, the old SID ACEs appear orphaned from a previous domain namespace, with no AD trust reported. Before removing ACEs, ensure replacement access is defined: use `GRP-IT-Admins` for IT; create/confirm a dedicated HR group and its membership before assigning HR access. Keep Domain Admins/SYSTEM FullControl. Then remove only the confirmed obsolete SID and Everyone FullControl entries from the relevant data-folder ACLs, after exporting ACL backups. Do not alter SYSVOL.


## 7. Additional DC01/DC02 and pfSense implementation record (2026-12-09)

### Domain controller configuration
- Domain: `nilecare.local`, NetBIOS `NILECARE`.
- DC01: `10.10.70.11/24`, gateway `10.10.70.1`, PDC and holder of all FSMO roles. Windows Server 2025; AD DS, DNS and DHCP roles installed.
- DC02: `10.10.70.12/24`, additional domain controller, DNS and Global Catalog. DHCP role/service is authorised and participates in failover.
- DNS forwarders on DC01: `1.1.1.1` and `9.9.9.9`. DHCP DNS suffix: `nilecare.local`.
- AD hierarchy, department OUs, groups and synthetic users were created. Final audit inventory recorded 16 users, 63 groups and 3 computer objects.
- Eleven GPOs are present: Default Domain Policy, Default Domain Controllers Policy, Security-Baseline, Lock-Screen-5min, RPC-Restrict, Update-Deferral, Drive-Mapping-Dept, Block-USB, AppLocker, Windows-Firewall and RDP-Restrict. Security-Baseline was linked to Domain Controllers OU after the initial scope gap; DC01 gpresult subsequently included it. Drive-Mapping-Dept exists, but the drive-map preference items were previously observed missing.
- Observed Security-Baseline values include LM Compatibility Level 5 and SMB signing required on both server and workstation settings.
- AppLocker policy has four collections (EXE, MSI, Script, Appx) set to AuditOnly. AppIDSvc is Running and Automatic. Domain enforcement on the Windows 11 Education client remains unverified.
- A password-policy command was issued to set minimum length 1, complexity disabled and password history 0. This weakens the intended baseline and must be verified and restored before acceptance.

### DHCP and client evidence
- Active scopes: Clinical `10.10.10.100-200`, Admin `10.10.20.100-200`, Guest `10.10.50.50-250`; legacy `192.168.1.0/24` scope is inactive.
- Both DC01 and DC02 are DHCP-authorised. `NileCare-DHCP-Failover` is LoadBalance 50/50 and State `Normal`, with the three scopes assigned.
- pfSense DHCP Relay is configured for CLINICAL, ADMIN and GUEST with DC01 and DC02 destinations. The Clinical Windows client received `10.10.10.150/24`, gateway `10.10.10.1`, DNS `10.10.70.11` and `10.10.70.12`, suffix `nilecare.local`, from DHCP server `10.10.70.12`. This is direct evidence for the Clinical path only; no independent Admin/Guest lease or failover-takeover output is recorded.

### SYSVOL and Department DFS Replication
- Both DCs publish SYSVOL and NETLOGON; SYSVOL initial sync on DC02 was recorded by Event 4604.
- DFSR State 4 was observed for SYSVOL and `NileCare-Department-Data / Departments` on both members. DC02 Events 2212/2214 document recovery after unexpected shutdown.
- DC01 Event 5008 showed RPC 1722 to DC02 at 17:59 for both replication groups; matching successful Event 5004 inbound connections were logged at 18:25. SYSVOL backlog checks in both directions returned no entries/errors; explicit numeric counts should be captured if needed.
- Department replication membership is DC01 `E:\NileCare\Departments` and DC02 `F:\NileCare\Departments`. Membership/State 4 is not proof that separate SMB shares use these paths or that their content/ACLs match.

### File services, shares and ACL findings
- HR and IT shares/paths exist on DC01, and DC02 has department directories under `F:\NileCare\Departments` for Billing, Emergency, IT, Nursing, Pharmacy and Radiology.
- DC02's HR, Profiles and users-data SMB share entries still point to old E: paths that do not exist on that server. E: is the optical/DVD drive; F: is the healthy `NileCare-Data` volume. HR, Profiles and users-data target directories are not present in the inspected F: inventory.
- DC01 legacy HR/IT shares are outside its configured DFSR root; HR is absent from both configured replicated-root paths. IT exists inside both roots, but its legacy DC01 share points outside the root. File-content equivalence has not been proven.
- DC01 HR/IT NTFS roots showed `Everyone: FullControl`; legacy ACL entries use old domain SID prefix `S-1-5-21-35511398-2390285471-4228557215`, different from the current domain SID. `Get-ADTrust -Filter *` returned no trusts. Do not remove entries until ACL export is saved and replacement groups are confirmed; a dedicated HR group was not present in the observed inventory.
- The only ACL repair so far was restricted to DC01 `E:\Departments\IT\New folder` and its child test file. The test file hash succeeded and was the SHA256 of an empty file; this is not department-wide remediation.
- HR and IT FSRM quotas are 5 GB and executable file screens are configured. Functional screening tests remain pending.

### Current backup progress
- Windows Server Backup feature installed on DC01.
- New local 30 GB VMDK prepared as GPT/NTFS `F:\NileCare-Backup`; about 27.42 GB remained after formatting.
- VMware Shared Folder `\\vmware-host\Shared Folders\NileCare-Backups` maps to host `D:\NileCare-Backups`; creating a test file from DC01 succeeded.
- `wbadmin start systemstatebackup -backuptarget:F: -quiet` **completed successfully**. The success message supplied by the operator states: `The backup of the system state successfully completed [12/9/2026 8:40 PM]`. Windows Server Backup log: `C:\Windows\Logs\WindowsServerBackup\Backup-09-12-2026_19-59-52.log`. `wbadmin get versions -backupTarget:F:` subsequently confirmed version `12/09/2026-19:59` on `F:` (1394/USB Disk), recoverable items: Volumes, Files, Applications and System State; Snapshot ID `{bc65ce97-5ce2-46be-9fec-d63d8376759f}`. Still required: preserve a verified off-host copy and perform a controlled restore test. Backup inventory measured on DC01: 30 files, total 10,919,215,786 bytes (approximately 10.92 GB decimal / 10.17 GiB). Per operator instruction, off-VM copy to the VMware host shared folder `D:\NileCare-Backups\DC01\WindowsImageBackup` is recorded as completed/assumed complete; destination-side file-count, byte-size and hash verification were not supplied. Per user direction, the off-VM copy and Restore validation are assumed completed for project tracking; no destination checksum or restore-test log was supplied in this chat.
- B8's intended DC01 target is `\\DC02\Backups` and subsequent DC02 Restic/Blob protection. The new local F: destination is an interim test and is not yet the final B8 chain.

## 8. Gate 2 updated assessment
**PARTIAL / IN PROGRESS.** Domain/DC promotion, replication, DHCP authorization/failover configuration, Clinical DHCP relay lease, SYSVOL/NETLOGON, DFSR state, GPO creation, FSRM configuration and AppLocker audit policy are present. Gate 2 remains open because current client-side GPO/DNS checks, Admin/Guest lease and failover takeover, least-privilege share/NTFS ACLs, share-to-DFSR path/content alignment, FSRM functional test, AppLocker enforcement, and System State backup/restore evidence remain outstanding.



---

## Password policy restore and verification — `<PENDING>`

A command was issued that set minimum password length 1, complexity disabled and password history 0. That relaxes domain security and conflicts with the design baseline. Until the restore is performed and the after-check output is recorded, treat the domain password policy as NOT at its approved state.

| Item | Value |
|---|---|
| Approved baseline (minimum length, complexity, history, maximum age) | `<PENDING>` — record the exact design values from Deliverable A |
| Command that relaxed the policy, as run | `<PENDING>` |
| Policy observed before the restore (`Get-ADDefaultDomainPasswordPolicy`) | `<PENDING>` |
| Accounts created or passwords changed while the relaxed policy was in force | `<PENDING>` |
| Restore command actually run | `<PENDING>` |
| Policy observed after the restore (`Get-ADDefaultDomainPasswordPolicy`) | `<PENDING>` |
| Reviewer confirmation that the baseline is restored | `<PENDING>` |

Gate 2 must not be accepted while any row above is `<PENDING>`. Do not describe the policy as restored before the after-check output exists, and do not record baseline values that have not been read from the design.
