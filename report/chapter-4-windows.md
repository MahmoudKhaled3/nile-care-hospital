# Chapter 4 - Windows Server implementation

Owner: Mahmoud Khaled. Date: 2026-12-12.

State: the directory is built and healthy. Two domain controllers are promoted, replication is clean across five naming contexts, address failover is in normal state, and one clinical client lease has been observed through the firewall relay. File services exist but the share paths do not yet line up, file screening is not enabled, application control runs in audit mode, and several policy and evidence items are still open. Each of those is stated where it belongs rather than at the end.

---

## 4.1 Domain controller build

Both domain controllers run Windows Server 2025 Evaluation, installed from the media recorded in the design package, on the server segment. `dc01` was promoted first and holds the primary domain controller role and the time source; `dc02` was promoted as a replica with DNS.

```powershell
Install-WindowsFeature AD-DomainServices, DNS -IncludeManagementTools
Install-ADDSForest -DomainName nilecare.local -InstallDns:$true
```

Snapshots were taken before promotion and before every structural policy change, which is what makes a failed change recoverable in minutes rather than by rebuilding the machine.

## 4.2 Name resolution

DNS is integrated with the directory on both controllers, with forwarders to public resolvers for external names. The non-domain segments do not use the domain controllers at all: the firewall resolver answers for them, with host overrides for the internal names, which keeps the imaging and guest segments from opening directory ports just to resolve a name.

Verification: `dcdiag /test:dns` and a forward and reverse lookup from a domain client and from a non-domain host. Output is `<PENDING>`.

## 4.3 Address assignment

The firewall's own address service is disabled on every laboratory segment and acts only as a relay to `dc01`, so there is one source of truth for leases and one place to look when a client cannot get an address.

| Scope | Range | Lease | Options |
|---|---|---|---|
| Clinical | 10.10.10.100 to 10.10.10.200 | 8 hours | gateway .1, domain controllers as DNS, domain suffix |
| Administration | 10.10.20.100 to 10.10.20.200 | 8 hours | gateway .1, domain controllers as DNS, domain suffix |
| Guest | 10.10.50.50 to 10.10.50.250 | 2 hours | gateway and resolver on the segment only, no domain options |

A reservation holds 10.10.10.110 for the clinical test workstation. Failover between the two controllers is configured in load-balance mode at 50/50 across all three scopes, and reports state Normal.

Observed so far: one clinical client received 10.10.10.150 from `dc02` through the relay, which proves the relay path and the scope work end to end. The administration and guest leases are not yet captured, and the failover takeover test has not been performed, so the relationship configuration is not evidence of a takeover.

## 4.4 Organisational units and groups

The directory is organised by function rather than by department name, so that a policy links to a purpose.

```
OU=NileCare
  OU=Clinical (Users, Computers)
  OU=Admin    (Users, Computers)
  OU=Medical  (Computers, intentionally empty)
  OU=Servers  (Computers)
  OU=Groups
  OU=ServiceAccounts
```

Authorisation is by role group, never by direct assignment: emergency doctors, nurses, pharmacists, billing, radiology and IT administrators each have a group, and share and application permissions are granted to the group. The radiology group is the one that authorises the imaging share, which is what the design decision on radiology access requires.

## 4.5 Group Policy

Eleven policy objects carry the baseline.

| Policy object | Linked to | What it sets |
|---|---|---|
| Security baseline | Domain | Password length 12 with complexity, history 12, maximum age 90 days, lockout after 5 attempts for 15 minutes, NTLMv2 only, SMB signing required |
| Screen lock | Clinical, Admin | Screen saver at 300 seconds with password on resume |
| Removable media block | Clinical, Admin | Deny read and write for all removable storage classes |
| Drive mapping | Each department | Department share mapped to a drive letter |
| Application control | Clinical, Admin | Allow-list of approved software, currently in audit mode |
| Windows firewall | Domain | Domain profile on, inbound blocked by default, log to file |
| Remote desktop restriction | Servers | Remote desktop logon allowed only to the IT administrators group |
| RPC range restriction | Servers | Dynamic RPC pinned to 49152 to 49252 to match the firewall rule |
| Update deferral | Servers, Clinical | Quality update deferral of 3 days on servers and 7 days on clinical clients |
| Domain controller baseline | Domain | Additional hardening specific to domain controllers |
| Client baseline | Clinical, Admin | Additional client-side restrictions |

Verification: `gpresult /h` per client and `Get-GPOReport` per object. Output is `<PENDING>`, and until it exists the policy table describes configuration rather than effect.

## 4.6 Application control

Application control is the one control in this chapter that must not be overstated. The clinical client runs Windows 11 Education, the edition that can enforce an allow-list, but the policy is currently set to **audit**: it records what would have been blocked and blocks nothing.

The path to enforcement is defined and short: review the audit events for a defined period, correct the rules, switch the enforcement setting, then demonstrate a real block by attempting to run an unapproved executable and capturing both the block and the event. Until that capture exists, this chapter says the control is configured, not that it operates.

Evidence: `applocker-audit-events.txt` (audit), `applocker-block.png` (enforcement). Both `<PENDING>`.

## 4.7 File services

`dc02` carries the secondary domain controller role and the file server role together. That consolidation is a deliberate response to the host memory budget, and its cost is stated plainly: a file-server compromise on that host exposes directory services too, which is why the hardening for that host is stricter and interactive logon is restricted.

Shares exist for the emergency department, nursing, pharmacy, billing, radiology, IT and backups, each granted to its role group with modify rights and to administrators with full control, with inheritance removed so that the group grant is the only path.

Two problems are open and recorded rather than hidden. First, several shares on `dc02` point at paths on a drive letter that is the optical drive on that host, so the intended location on the data volume has to be chosen before the shares are repointed. Second, some security identifiers on `dc01` do not resolve against the current domain, which has to be settled before any access control list is edited. No share path and no permission has been changed while those two questions are open.

File screening is not enabled. The screen that will block known ransomware extensions on the department shares is specified in the runbook, but the file group and the screening job have not been created, so there is no screening evidence and this chapter does not claim any.

## 4.8 Replication and directory health

| Check | Result |
|---|---|
| `repadmin /showrepl` across five naming contexts | Succeeded on both controllers |
| `repadmin /replsummary` | 0 failures in both directions |
| SYSVOL and NETLOGON publication | Present on both controllers |
| Distributed file system replication state | State 4 for the system volume and the department data group |
| Recovery after an unexpected shutdown | Events 2212 and 2214 on `dc02` show recovery, event 4604 confirms initial synchronisation |

State 4 means the replication service is healthy; it does not mean the department shares hold the same content on both controllers, and the share inventory shows they do not. That distinction is recorded because a state number is easy to read as a content guarantee.

## 4.9 Patching

Updates are staged through deferral policy rather than a update server, because a second server role does not fit the memory budget. Servers defer quality updates by three days and clinical clients by seven, which gives a short observation window without the infrastructure cost. The trade-off is stated in the limitations: a deferral policy is not a patch-management server, and compliance reporting is manual.

## 4.10 What this chapter does not claim

No client-side policy verification has been captured, no application has been blocked, no screening job exists, no share path has been corrected, and the failover takeover has not been tested. The directory itself is real and healthy: two controllers, clean replication, working relay and a lease observed on a real client. The difference between those two statements is the difference between what was built and what was measured, and it is kept visible here on purpose.

## Evidence register (chapter 4)

| File | Content | State |
|---|---|---|
| `fig-4.1-dc01-promotion.png` | Forest promotion completed | `<PENDING>` |
| `fig-4.2-dhcp-scopes.png` | Three scopes with failover state | `<PENDING>` |
| `dcdiag-dns.txt` | Name resolution test | `<PENDING>` |
| `repadmin-replsummary.png` | Replication summary | `<PENDING>` |
| `gpresult-win-client.html` | Applied policy on the client | `<PENDING>` |
| `applocker-audit-events.txt` | Audit-mode events | `<PENDING>` |
| `applocker-block.png` | Enforcement block | `<PENDING>` |
| `fsrm-screening-config.png` | Screening file group and job | `<PENDING>` |
| `share-inventory.txt` | Shares and paths on both controllers | `<PENDING>` |
