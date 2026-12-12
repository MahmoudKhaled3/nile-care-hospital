# Nile Care project status

Last reviewed: 2026-12-12. Rebuilt from the merged Pull Request history (PRs #1-#20); the dated
implementation notes now live in [`PROGRESS-LOG.md`](PROGRESS-LOG.md).

Package states are `PENDING`, `IN PROGRESS`, `READY FOR REVIEW`, `ACCEPTED`, `PARTIAL`, or `BLOCKED`; evidence maturity is `NOT RUN`, `STAGED`, `REPRODUCED`, or `MEASURED`. `ACCEPTED` means the owner's Pull Request was reviewed and merged into `main`. Checklist items use `DONE`, `PARTIAL`, `BLOCKED`, or `PENDING`. No state is a gate pass without the required evidence.

Registers this page depends on:

- [`report/DECISIONS.md`](../report/DECISIONS.md) - every phase-zero decision, settled or taken, with its reason.
- [`team/work-packages/`](work-packages/README.md) - one work package per gate, with owner, entry criteria, steps, evidence and exit criteria.
- [`team/EVIDENCE-INDEX.md`](EVIDENCE-INDEX.md) - evidence required per area and its maturity.
- [`team/ASSEMBLY-GUIDE.md`](ASSEMBLY-GUIDE.md) - the order to rebuild the whole estate on the laptop, with a checkpoint after every stage (PDF beside it).
- [`team/PROGRESS-LOG.md`](PROGRESS-LOG.md) - dated implementation notes and open technical findings.

| Owner | Package | Package state | Evidence maturity | Tracking issue | Latest merged PR | Current result / next action |
|---|---|---|---|---|---|---|
| Mahmoud | fw01, VMware networks, Windows, final integration | `PARTIAL` | `STAGED` | [Issue #1](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/1) | [#18](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/18) (2026-12-09) | pfSense CE `2.9.2-RELEASE` with eight interface gateways, DNS Resolver and host overrides, DHCP relay and initial rules; Suricata `7.0.10` IDS-only on WAN, CLINICAL, DMZ, SERVERS, MEDICAL and GUEST with ET Open loaded and WAN alerts observed (2026-12-10). DC01/DC02 on `nilecare.local`, replication 0 failures across five naming contexts, DHCP failover `Normal`, Clinical lease `10.10.10.150`, SYSVOL/NETLOGON and DFSR State 4 on both. Eleven GPOs exist; AppLocker is still AuditOnly. Open: VMnet12/13/14/15/17 evidence, firewall functional tests, share/ACL reconciliation, Admin/Guest leases and failover takeover, AppLocker enforcement on Windows 11 Education, System State backup and restore, and restoring the approved password policy after the temporary relaxation. Syslog delivery to siem01 is unverified because SIEM01 is not reachable yet. |
| Youssef Al-Sayed | emr01, pacs01, portal01, lin-client, Ansible | `READY FOR REVIEW` | `STAGED` | [Issue #2](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/2) | [#20](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/20) (2026-12-10) | Linux staging reported complete by owner: emr01, pacs01, portal01 and lin-client built on a staging network; DICOM C-ECHO/C-FIND/C-STORE and study read-back passed on TCP 4242 (`D-01`). Ansible playbooks are written and corrected but `NOT RUN`. Open: raw command outputs and versions are `<PENDING>`, nothing is `REPRODUCED` until Mahmoud re-runs it on the final lab; SSSD/AD join waits on Gate 2; MariaDB replication waits on Gate 4; Samba waits for `GRP-Radiology` and the domain join (`D-03`). |
| Iprahim Said | cloud-dr, Azure networking, VPN, Blob, Monitor | `PARTIAL` | `MEASURED` | [Issue #3](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/3) | [#13](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/13) (2026-12-09) | Azure resources provisioned in `spaincentral` with `Standard_D2s_v4` (approved deviation, `S-05` in the decision register): `vnet-dr` `172.16.0.0/16`, `nsg-dr`, `cloud-dr` public `158.158.106.107` / private `172.16.10.10`, Blob `nilecarebkup561983` with 365-day immutability and versioning, Monitor alerts `cloud-dr-cpu` and `blob-capacity`, VM deallocated. Open: IPsec tunnel not up, MariaDB replica not running, and Chapter 6 residency wording now follows `D-04`. |
| Mahmoud | Data provenance, Chapters 1-2, references, compliance | `READY FOR REVIEW` | `REPRODUCED` | No issue of its own: tracked by [PR #22](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/22). [Issue #4](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/4) was opened for a different workstream and is not this row's tracker | [PR #22](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/22) | Both datasets were produced on 2026-12-12 and are recorded in [`team/data/data-manifest.md`](data/data-manifest.md): Synthea v4.0.0 with seed `20261212` on JDK 17, 10 patients and 18 CSV tables, and two LungCT-Diagnosis series from TCIA, 58 images, every file hashed. Chapters 1-2 are rewritten in [`report/chapters-1-2.md`](../report/chapters-1-2.md), the source checks are in [`report/source-compliance-review-log.md`](../report/source-compliance-review-log.md) and the policy-to-control-to-evidence review in [`report/policy-control-evidence-review.md`](../report/policy-control-evidence-review.md). Open: the Gate 3 import into emr01 and pacs01 has not run, so observed counts stay empty, and the Official Gazette text of Law 151/2020 is still to be obtained. The assembled report is committed at [`report/Nile-Care-report.pdf`](../report/Nile-Care-report.pdf) (56 pages, all eleven chapters). |
| Mahmed Shaker | siem01, Wazuh, diagrams, evidence, report QA | `IN PROGRESS` | `STAGED` | [Issue #5](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/5) | [#16](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/16) (2026-12-09); [#19](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/19) open | Staging merged in `team/Shaker-siem/`: siem01 base VM (Ubuntu 24.04.3, 2 vCPU / 4 GB / 24 GB, Lynis index 64 before hardening), Wazuh v4.9.2 with local decoder and rules 100100/100110/100120/100130/100140, editable `.drawio` plus exported diagrams, Appendix C register, Chapter 9 tables, `report-qa.md` and the Gate 5/6 runbook. Open: rebuild on VMnet16 at `10.10.60.21`, Gate 5 agent enrollment and the live VIP alert, and reconciling the committed decoder/rule files with the staging `wazuh-logtest` evidence, which currently disagree on field names and rule descriptions. |

## Gate state

| Gate | State | Work package | Evidence / next action |
|---|---|---|---|
| Gate 1 - VMware networks and fw01 | `PARTIAL` | [GATE-1](work-packages/GATE-1-vmware-pfsense.md) | Suricata IDS running on six interfaces with WAN alerts; ET Open update succeeded. Open: VMnet12/13/14/15/17 evidence, firewall functional checks, Guest isolation and logged-deny tests, and syslog delivery once SIEM01 exists. |
| Gate 2 - Windows and AD | `PARTIAL` | [GATE-2](work-packages/GATE-2-windows-ad.md) | DC01/DC02 promoted, replication clean, DHCP failover Normal, SYSVOL/DFSR State 4. Open: client DNS and GPO tests, Admin/Guest leases and failover takeover, share/ACL reconciliation, AppLocker enforcement, System State backup and restore, password-policy restore. |
| Gate 3 - Linux base and Ansible | `PENDING` | [GATE-3](work-packages/GATE-3-linux-ansible.md) | Linux staging is built but not accepted; Ansible has not run. Entry criteria: Gate 2 accepted and Shaker's base siem01 handoff. |
| Gate 4 - Azure and IPsec | `PENDING` | [GATE-4](work-packages/GATE-4-azure-ipsec.md) | Azure resources exist; the tunnel and the MariaDB replica do not. Entry criteria: Gate 3 accepted; `D-04` recorded. |
| Gate 5 - Wazuh and integrated monitoring | `PENDING` | [GATE-5](work-packages/GATE-5-wazuh-monitoring.md) | siem01 staging and the Gate 5/6 runbook are ready; no agent is enrolled and no alert has been raised from a live host. Entry criteria: Gates 3 and 4 accepted. |
| Gate 6 - Backup, restore, and release | `PENDING` | [GATE-6](work-packages/GATE-6-backup-release.md) | Requires measured restore evidence, report QA, and Mahmoud's final sign-off. |

## Decisions

All four phase-zero decisions were taken on 2026-12-11 and are recorded with their reasons in
[`report/DECISIONS.md`](../report/DECISIONS.md): `D-01` DICOM on TCP 4242, `D-02` patient portal at
`/portal/`, `D-03` radiology authorised through the AD group `GRP-Radiology`, and `D-04`
`spaincentral` with `Standard_D2s_v4` where only synthetic data leaves Egypt. Documents, runbooks,
diagrams and firewall notes follow the register.

## Update rule

Every work PR updates the relevant row with package state, evidence maturity, tracking issue, active PR, exact files, sanitised evidence summary, measured values or `<PENDING>`, errors/fixes, deviation from A, and next dependency. After the work PR is merged, Mahmoud opens a status-only PR to change the package state to `ACCEPTED`, link the merged PR, and close the tracking issue. The independent reviewer and review date are recorded in that status-only PR.

Gate states in this file follow the work packages in `team/work-packages/`. A gate moves to
`ACCEPTED` only when its exit criteria are met with evidence a second person can inspect, and no
later gate is started before that.
