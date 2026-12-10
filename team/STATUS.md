# Nile Care project status

Last reviewed: 2026-12-10

This is the supervisor-facing summary. Package states are `PENDING`, `IN PROGRESS`, `READY FOR REVIEW`, `ACCEPTED`, `PARTIAL`, or `BLOCKED`; evidence maturity is `NOT RUN`, `STAGED`, `REPRODUCED`, or `MEASURED`. `ACCEPTED` means the owner's Pull Request was independently reviewed and merged into `main`. Checklist items use `DONE`, `PARTIAL`, `BLOCKED`, or `PENDING`. No state is a gate pass without the required evidence.

| Owner | Package | Package state | Evidence maturity | Tracking issue | Latest PR | Current result / next action |
|---|---|---|---|---|---|---|
| Mahmoud | fw01, VMware networks, Windows, final integration | `PARTIAL` | `STAGED` | [Issue #1](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/1) | `<PENDING>` | Gate 1: VMnet10 and VMnet16 have screenshots from the earlier host; VMnet12/13/14/15/17 remain unverified. Recheck all networks read-only on the final laptop before sign-off. |
| Youssef Al-Sayed | emr01, pacs01, portal01, lin-client, Ansible | `IN PROGRESS` | `NOT RUN` | [Issue #2](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/2) | [#9](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/9) | Handoff skeleton, build-notes template and Ansible drafts submitted (`team/HANDOFF-Youssef-Al-Sayed.md`, `team/linux-build-notes.md`, `team/youssef-linux/ansible/`). Only YAML parsing was checked; no VM built and no playbook run yet. Next: ISO hash, build emr01, then run Ansible syntax-check/ping once Shaker hands over siem01. |
| Iprahim Said | cloud-dr, Azure networking, VPN, Blob, Monitor | `PARTIAL` | `MEASURED` | [Issue #3](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/3) | `<PENDING>` | Azure resources provisioned in `spaincentral` (`Standard_D2s_v4`, `vnet-dr` `172.16.0.0/16`, `nsg-dr`, `cloud-dr` Public IP `158.158.106.107` / Private `172.16.10.10`, `nilecarebkup561983` 365-day immutability + versioning, Monitor alerts `cloud-dr-cpu` & `blob-capacity`, `VM deallocated`) per `team/azure-resources.txt`. Region/SKU switched from `swedencentral`/`Standard_B2ats_v2` due to subscription `sys.regionrestriction` policy; awaiting Mahmoud sign-off on deviation and Gate 3 for Gate 4 VPN/replica live peering. |
| Mahmed Salh | Synthea/DICOM provenance, Chapters 1-2, references, compliance | `IN PROGRESS` | `NOT RUN` | [Issue #4](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/4) | this PR (`<PENDING>` number) | Drafts submitted: `team/salh-report/Chapters-1-2-DRAFT-EN.md`, `team/salh-report/Source-Compliance-Review-Log.md`, `team/salh-data/data-manifest.md`, `team/HANDOFF-Mahmed-Salh.md`. LungCT-Diagnosis licence and citation verified from TCIA page (CC BY 3.0, 61 subjects, 4,682 images, no head/neck restriction stated). Not done: Synthea generation and version/seed/hashes, DICOM download and hashes, Law 151/2020 official-text check, cross-border decision for Azure DR and backups (BLOCKED for Gate 4). Next: Youssef needs the manifest and file counts before emr01/pacs01 import. |
| Mahmed Shaker | siem01, Wazuh, diagrams, evidence, report QA | `READY FOR REVIEW` | `STAGED` | [Issue #5](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/5) | [#11](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/11), [#16](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/16), this PR (`<PENDING>` number) | Staging submitted in `team/Shaker-siem/`: siem01 base VM (Ubuntu 24.04.3, 2 vCPU / 4 GB / 24 GB, Lynis index 64 before hardening), standalone Wazuh v4.9.2 with sanitized configs in `wazuh-config/` (`local_decoder.xml`, `local_rules.xml`, `agent.conf`), and editable `.drawio` + `.png` diagrams (`fig-3.1-network-architecture`, `fig-6.1-cloud-dr-architecture`, `fig-7.1-siem-architecture`, `defence-in-depth`) updated for Syslog UDP/TCP 514, `backups/scratch` lifecycle, and layout fixes; rule 100100 verified in `wazuh-logtest` only. Handoff, Appendix C register, Chapter 9 tables, `report-qa.md` and Gate 5/6 runbook committed. Next: transfer/rebuild `siem01` on VMnet16 at `10.10.60.21`, then Gate 5 agent enrollment and live VIP alert. |

## Gate state

| Gate | State | Evidence / next action |
|---|---|---|
| Gate 1 - VMware networks and fw01 | `PARTIAL` | VMnet10 and VMnet16 screenshots exist outside this repository; verify VMnet12/13/14/15/17 read-only before sign-off. |
| Gate 2 - Windows and AD | `PARTIAL` | See the 2026-12-09 Windows / AD addendum below: AD replication, DHCP authorization and failover, SYSVOL/NETLOGON and DFSR state were observed. Client DNS/DHCP and failover tests, share/ACL parity, GPO client evidence and System State backup/restore remain `<PENDING>`. |
| Gate 3 - Linux base and Ansible | `<PENDING>` | Requires Youssef handoff and Shaker's base siem01 handoff. |
| Gate 4 - Azure and IPsec | `<PENDING>` | Requires Iprahim cloud evidence and Youssef replication prerequisites. |
| Gate 5 - Wazuh and integrated monitoring | `<PENDING>` | siem01 staging and the Gate 5/6 runbook are ready (`team/Shaker-siem/docs/Gate5-Gate6-Runbook.md`). Live enrollment and the VIP alert wait on Gate 3 and Gate 4. |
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
