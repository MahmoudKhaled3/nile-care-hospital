# HANDOFF-Mahmoud — Progress Update

**Date:** 2026-12-09  
**Branch:** `work/mahmoud-windows-ad-progress-2026-12-09`  
**Project:** Nile Care Hospital  
**Owner:** Mahmoud  
**State:** PARTIAL / IN PROGRESS  
**Evidence convention:** This handoff separates configured/reported work, directly observed command results, and acceptance evidence. Console output in the conversation is not treated as a committed evidence artifact until saved under the controlled evidence folder and reviewed.

## 1. Completed or configured work

| Area | Work completed / observed | Current evidence level |
|---|---|---|
| VMware networks | VMnets for WAN and VLANs 10/20/30/40/50/60/70 reported configured. VMnet10 and VMnet16 screenshots existed from the earlier reference host; remaining network screenshots/read-only checks on the final laptop still pending. | PARTIAL / STAGED |
| fw01 / pfSense | pfSense CE installed; version reported as 2.9.2-RELEASE. Eight interfaces assigned with approved gateway addresses. MGMT WebGUI reachability reported. | Configured / evidence capture pending |
| pfSense services | DNS Resolver enabled; forwarders 1.1.1.1/9.9.9.9; domain override for nilecare.local to DC01; host overrides reported for emr01, pacs01 and portal01. DHCP Relay configured for CLINICAL, ADMIN and GUEST with DC01/DC02 destinations. | Configured; only Clinical lease independently observed |
| pfSense policy | Initial aliases and interface firewall rules created. DC01-to-pfSense ICMP Echo test now succeeds (4/4, 0% loss) after a scoped rule; DC01 TCP 443 to `1.1.1.1` and `google.com` succeeds. TCP 443/53 to pfSense itself failed before the ICMP rule. | Partial: Guest isolation, default-deny/logging, WAN NAT/443 and IDS/syslog still need tests |
| DC01 | Windows Server 2025, name DC01, static 10.10.70.11/24, gateway 10.10.70.1. AD DS, DNS and DHCP installed. Domain nilecare.local / NILECARE. DC01 is PDC and holds FSMO roles. DNS forwarders 1.1.1.1/9.9.9.9. | Configured / command output observed |
| DC02 | Additional DC at 10.10.70.12/24, DNS and Global Catalog. Both DCs participate in AD replication and DHCP authorization/failover. | Configured / command output observed |
| AD objects and GPOs | NileCare OU structure, department OUs, users, groups and computer objects created. Final inventory recorded 16 users, 63 groups, 3 computers. Eleven GPOs exist. Security-Baseline was linked to Domain Controllers OU and appeared in DC01 gpresult. | Configured; client policy tests pending |
| AD replication | Latest repadmin summary showed 0 failures across five naming contexts. SYSVOL/NETLOGON present on both DCs. | Observed |
| DHCP | Clinical/Admin/Guest scopes active; legacy 192.168.1.0/24 scope inactive. Both DCs authorised. NileCare-DHCP-Failover LoadBalance 50/50, State Normal. Clinical client received 10.10.10.150/24, DNS .11/.12, gateway .1, DHCP Server 10.10.70.12. | Clinical lease observed; failover takeover/Admin/Guest client checks pending |
| DFSR | Department Data group / Departments membership configured DC01 E:\NileCare\Departments and DC02 F:\NileCare\Departments. Both DCs report State 4 for SYSVOL and Department Data. DC02 initial SYSVOL sync Event 4604; recovery Events 2212/2214. DC01 5008 RPC 1722 events at 17:59 were followed by matching successful Event 5004 connections at 18:25. | Observed; share-to-root/content/ACL alignment not accepted |
| FSRM | HR and IT quotas set to 5 GB; executable file screens configured. | Configuration observed; functional test pending |
| AppLocker | GPO policy collections EXE/MSI/Script/Appx set AuditOnly; AppIDSvc Running/Automatic. | Audit configuration only; enforcement not proven |
| Backup preparation | Windows Server Backup feature installed. New 30 GB DC01 VMDK prepared as GPT/NTFS F: label NileCare-Backup. VMware shared folder to host D:\NileCare-Backups tested writable from DC01. System State backup started at 21:59 on 2026-12-09. | In progress; completion/version and restore pending |

## 2. Known issues and risks

1. **Password policy:** A command was issued setting MinPasswordLength=1, ComplexityEnabled=False and PasswordHistoryCount=0. This relaxes security and conflicts with the design baseline. Re-read current policy and restore approved settings before acceptance.
2. **SMB/NTFS permissions:** DC01 HR/IT NTFS roots showed Everyone: FullControl. Legacy ACL SIDs use a different domain SID namespace; no AD trust was reported. Export ACLs and define current replacement groups before narrow cleanup. HR group was not present in the observed group inventory.
3. **Share paths / DFSR:** DC02 HR, Profiles and users-data shares refer to old E: locations that do not exist on DC02 (E: is the DVD drive; F: is NileCare-Data). DC02 F:\NileCare\Departments contains Billing, Emergency, IT, Nursing, Pharmacy and Radiology, but not HR. DC01 HR/IT shares are not consistently under its DFSR root. Do not repoint shares or move data until authoritative paths and content manifests are agreed.
4. **DFSR evidence:** State 4 and empty/no-output backlog checks are encouraging, but are not proof that each SMB share's contents and permissions match.
5. **AppLocker:** AuditOnly is not enforcement. Complete the allow rules and test on Windows 11 Education before recording enforcement.
6. **Backup:** Last visible wbadmin output stopped during file enumeration. No successful version listing or restore test has been captured. Local F: is an interim destination; B8 expects DC01 -> `\DC02\Backups`, then DC02 Restic -> Azure Blob.

## 3. Gate status and next actions

### Gate 1 — VMware / pfSense (PARTIAL)
- Verify VMnet8 and VMnet10/12/13/14/15/16/17 read-only on the final laptop; capture screenshots.
- Capture fw01 VM settings, interface overview, exact version and redacted config export.
- Review aliases, interface rule order, source/destination, logging and anti-lockout.
- Test MGMT access, Guest DNS/HTTPS, logged Guest-to-Servers deny, and only then mark the relevant acceptance items.
- Verify required WAN NAT/443 behaviour and Suricata/syslog path; do not assume from configured rules.

### Gate 2 — Windows / AD (PARTIAL)
- Capture fresh repadmin, dcdiag, DNS and DHCP outputs from both DCs and a joined client.
- Test Admin and Guest DHCP leases plus controlled DHCP failover takeover; Clinical lease is already observed.
- Reconcile DC01/DC02 HR/IT/department share paths with the Department DFSR roots; create a fail-closed file manifest and compare hashes.
- Export current SMB/NTFS ACLs, resolve old SID entries, define GRP-HR (or approved replacement) and least-privilege ACLs; back up ACLs before making changes.
- Verify Drive-Mapping-Dept preference items; test Lock Screen, USB, RDP/RPC, firewall and update deferral from the target client.
- Keep AppLocker AuditOnly until default/allow rules are complete and enforcement test succeeds on Windows 11 Education.
- Run harmless FSRM screening test and capture event/log evidence.
- Reconcile the weak password policy override with the approved design baseline.

### Windows backup / Gate 6 (IN PROGRESS)
- Check System State backup completion with `wbadmin get versions -backupTarget:F:`.
- Preserve the complete successful backup set and copy it to the host archive only after completion.
- Implement the final B8 DC02/Restic/Blob path; the local F: test does not replace it.
- Perform and document a controlled restore validation before Gate 6 acceptance.

### Later integration
- Gate 4: pfSense IPsec side with Iprahim; only approved cloud-dr -> emr01 TCP 3306 direction. Never place PSKs/private keys in GitHub.
- Gate 5: integrate Shaker's siem01/Wazuh agents and pfSense/Suricata/Windows event flow.
- Gate 6: coordinate Windows/pfSense, Linux/database, Blob and Wazuh configuration recovery with the owners.

## 4. Evidence to save under controlled local storage

- `vmnet-network-editor.png`, `fw01-interface-assignments.png`, `fw01-version.png`, redacted pfSense export, interface rule screenshots and `fw-default-deny-log.png`.
- `repadmin-replsummary.txt`, `repadmin-showrepl.txt`, `dcdiag-dc01.txt`, `dcdiag-dc02.txt`, domain-client DNS and DHCP output.
- DHCP Relay screenshot plus Clinical lease output; later Admin/Guest leases and failover test output.
- OU/group/user export; `gpresult` from the joined client; GPO report; AppLocker audit/enforcement event proof.
- DFSR group membership, explicit backlog counts, share-path inventory, fail-closed hash manifests and ACL exports.
- FSRM quota/file-screen settings and harmless test event.
- `wbadmin` success/version output, archive-copy inventory and restore validation log.

**Acceptance statement:** Gate 1 and Gate 2 remain PARTIAL. Configured services and observed command results are documented, but final-laptop evidence capture, client functional tests, share/ACL reconciliation, and backup/restore validation are not complete. No gate is marked PASS by this handoff.


## pfSense / DC01 connectivity test — 2026-12-09
- DC01 `10.10.70.11/24` has default gateway `10.10.70.1`; ARP resolved gateway MAC `00-0c-29-4f-db-26`.
- After adding a narrowly scoped SERVERS-interface ICMP Echo allow for DC01 (`10.10.70.11`) to the firewall gateway (`10.10.70.1`), ping succeeded 4/4 with 0% loss and sub-millisecond reported RTT.
- `Test-NetConnection 1.1.1.1 -Port 443` and `Test-NetConnection google.com -Port 443` both returned `TcpTestSucceeded: True`; Google resolved to `172.217.23.174`. This confirms outbound HTTPS connectivity and DNS resolution from DC01.
- Earlier tests to pfSense itself on TCP 443 and 53 failed; traceroute to `1.1.1.1` did not receive hop replies. Do not interpret those results as internet failure because TCP 443 succeeded. WebGUI/DNS service reachability on the firewall remains unverified from DC01.
