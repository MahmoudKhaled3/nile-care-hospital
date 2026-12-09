# Nile Care project status

Last reviewed: 2026-11-19

This is the supervisor-facing summary. Package states are `PENDING`, `IN PROGRESS`, `READY FOR REVIEW`, `ACCEPTED`, `PARTIAL`, or `BLOCKED`; evidence maturity is `NOT RUN`, `STAGED`, `REPRODUCED`, or `MEASURED`. `ACCEPTED` means the owner's Pull Request was independently reviewed and merged into `main`. Checklist items use `DONE`, `PARTIAL`, `BLOCKED`, or `PENDING`. No state is a gate pass without the required evidence.

| Owner | Package | Package state | Evidence maturity | Tracking issue | Latest PR | Current result / next action |
|---|---|---|---|---|---|---|
| Mahmoud | fw01, VMware networks, Windows, final integration | `PARTIAL` | `STAGED` | [Issue #1](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/1) | `<PENDING>` | Gate 1: VMnet10 and VMnet16 have screenshots from the earlier host; VMnet12/13/14/15/17 remain unverified. Recheck all networks read-only on the final laptop before sign-off. |
| Youssef Al-Sayed | emr01, pacs01, portal01, lin-client, Ansible | `IN PROGRESS` | `NOT RUN` | [Issue #2](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/2) | `<PENDING>` | Handoff skeleton, build-notes template and Ansible drafts submitted (`team/HANDOFF-Youssef-Al-Sayed.md`, `team/linux-build-notes.md`, `team/youssef-linux/ansible/`). Only YAML parsing was checked; no VM built and no playbook run yet. Next: ISO hash, build emr01, then run Ansible syntax-check/ping once Shaker hands over siem01. |
| Iprahim Said | cloud-dr, Azure networking, VPN, Blob, Monitor | `PARTIAL` | `MEASURED` | [Issue #3](https://github.com/MahmoudKhaled3/nile-care-hospital/issues/3) | [PR #7](https://github.com/MahmoudKhaled3/nile-care-hospital/pull/7) | PR #6 and PR #7 merged/approved by Mahmoud. All cloud infrastructure provisioned in `spaincentral` (`Standard_D2s_v4`, `vnet-dr` `172.16.0.0/16`, `nsg-dr`, `cloud-dr` Public IP `158.158.106.107` / Private `172.16.10.10`, `nilecarebkup561983` 365-day immutability + versioning, Monitor alerts `cloud-dr-cpu` & `blob-capacity`), `$10/mo` `nilecare-budget` active (`$2.59` MTD spend on 2026-12-09), and `cloud-dr` kept `VM deallocated`. See `team/HANDOFF-Iprahim-Progress-2026-12-09.md`. Remaining (Gate 4/5/6): awaiting `fw01` WAN IP/IPsec from Mahmoud, `emr01` MariaDB binary log source from Youssef, and `siem01` Wazuh manager from Shaker. |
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
