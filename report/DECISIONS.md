# Phase-zero decision register

One place that records what the project has decided. Documents A (design), B (runbooks), C (test
plan), the team briefs, the diagrams and the work packages all read from here.

**Rule:** where a document disagrees with a decision below, this register wins until a recorded
decision changes it. Changing a decision means editing this file with the decision, who made it,
and the date, then updating every document that depends on it in the same Pull Request.

## Settled decisions

| ID | Decision | Where it is implemented | State |
|---|---|---|---|
| `S-01` | On-host lab is nine VMs (fw01, dc01, dc02, win-client, emr01, pacs01, portal01, siem01, lin-client) with a 10.5 GB concurrent power cap and per-phase power states; `cloud-dr` is outside the cap. | `report/A-design-package.md` §5 and §3.3, `report/C-test-plan.md` §0.1, `team/00-TEAM-PLAN.md` §3 | SETTLED |
| `S-02` | Address plan: VLAN 10 Clinical `10.10.10.0/24`, 20 Admin `10.10.20.0/24`, 30 Medical `10.10.30.0/24`, 40 DMZ `10.10.40.0/24`, 50 Guest `10.10.50.0/24`, 60 MGMT `10.10.60.0/24`, 70 Servers `10.10.70.0/24`, 90 OpenVPN `10.10.90.0/24`. Hosts: dc01 `10.10.70.11`, dc02 `10.10.70.12`, emr01 `10.10.70.21`, pacs01 `10.10.30.21`, portal01 `10.10.40.10`, siem01 `10.10.60.21`. | `report/A-design-package.md` §3.3, `team/youssef-linux/ansible/inventory.ini`, `team/Shaker-siem/docs/fig-3.1-network-architecture.drawio` | SETTLED |
| `S-03` | emr01 runs OpenEMR + MariaDB on VLAN 70; pacs01 runs Orthanc on VLAN 30. DICOM stays inside VLAN 30 on TCP 4242 (`D-01`); DICOMweb and HTTPS 443 are available to Clinical and Admin plus the MGMT administration path. | `report/A-design-package.md` decision 3, `report/B-runbooks/B5-linux.md` §2-§3 | SETTLED |
| `S-04` | Platform versions: Windows Server 2025 Evaluation, Windows 11 Education (Index 4, unactivated, consumer 25H2 ISO), Ubuntu Server 24.04.3 everywhere on Linux, pfSense CE installed through the Netgate Installer v1.2 with the version recorded at install. | `report/B-runbooks/B-README.md` standing rules, `report/A-design-package.md` §11 | SETTLED |
| `S-05` | Azure region and size are `spaincentral` with `Standard_D2s_v4`, kept deallocated outside active labs. Approved deviation from the earlier `uaenorth`/`swedencentral` + B-series plan, forced by the `sys.regionrestriction` policy on the student subscription. | PR #7 (provisioning, 2026-11-28), PR #13 (sign-off, 2026-12-09), `team/azure-resources.txt`, `report/B-runbooks/B6-cloud.md`, `team/Shaker-siem/docs/fig-6.1-cloud-dr-architecture.drawio` | APPROVED 2026-12-09 (sign-off); deployed 2026-11-28 |

**Dates on `S-05`, reconciled against the git history.** The deployment landed on 2026-11-28 in
PR #7, whose own text asks for Mahmoud's sign-off on `spaincentral` and `Standard_D2s_v4` rather than
recording it. The sign-off is recorded in the handoff that merged as PR #13 on 2026-12-09, which is the
approval date this register uses; the register entry itself was written on 2026-12-11. The unmerged
PR #21 describes the same decision as "approved for testing" and carries no separate approval date, so
it adds no third date to the record. Nothing here is a second decision: there is one decision, made
after the 2026-11-27 pre-flight recorded the `sys.regionrestriction` blocker.
| `S-06` | Azure storage is `nilecarebkup561983` with versioning and a 365-day immutability policy, containers `backups` and `scratch`, LRS redundancy. All content is synthetic. | `team/azure-resources.txt`, `report/B-runbooks/B6-cloud.md` §5 | SETTLED |
| `S-07` | The site-to-site VPN is strongSwan policy IPsec on `cloud-dr`, not an Azure VPN Gateway. IKEv2, `aes256-sha256-modp2048`, PSK held only in the team vault, NSG inbound UDP 500/4500 only. | `team/strongswan-cloud.conf`, `report/B-runbooks/B6-cloud.md` §3 | SETTLED |
| `S-08` | Wazuh 4.9.2 all-in-one on siem01. Agents reach `10.10.60.21` on TCP 1514/1515 only. Syslog is UDP 514 from pfSense and TCP 514 from Linux servers only; Guest (`10.10.50.0/24`) is never a syslog source, because Guest is denied to every internal destination. | `report/A-design-package.md` §3.4 rows 8-9 and decision 2, `report/B-runbooks/B7-security.md` §4.2, `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` Part 2 | SETTLED |
| `S-09` | Evidence lives in the controlled folder `E:\NileCare\evidence\` and is described in Appendix C with filename, gate, observation and measured value or `<PENDING>`. No secret, key, PSK or real patient data enters the repository. | `report/B-runbooks/B-README.md` secrets section, `team/EVIDENCE-INDEX.md` | SETTLED |
| `S-10` | The repository is public so the supervisor needs no access setup; write access is granted by GitHub username only. Nobody is added by email address. | `README.md`, `team/09-GITHUB-WORKFLOW.md` access section | SETTLED |
| `S-11` | Domain `nilecare.local` (NetBIOS `NILECARE`); DC01 is PDC and FSMO holder, DC02 is an additional DNS/GC controller; DHCP failover is LoadBalance 50/50. | `report/B-runbooks/B4-windows.md`, `team/STATUS.md` | SETTLED |
| `S-12` | The pfSense firewall matrix in `B0 §5` is the authoritative rule set, including per-interface logged deny and the Guest block row. Diagram values follow it, not the other way round. | `report/B-runbooks/B0-prep-pfsense.md` §5, `report/A-design-package.md` §3.4 | SETTLED |

## Decisions taken 2026-12-11

The four phase-zero questions were decided by Mahmoud on 2026-12-11. Each row records the choice,
the reason, and what it changes. These are no longer open: documents that still describe them as
pending are out of date.

| ID | Decision | Reason | Where it is now implemented | State |
|---|---|---|---|---|
| `D-01` | DICOM on pacs01 uses **TCP 4242**. | It is what the reported execution and its evidence already use, it is an unprivileged port, and re-basing the lab on 104 would invalidate existing captures. The IANA-standard DICOM port is 104; this deployment uses 4242 and says so. | `report/A-design-package.md` decision 3, `report/B-runbooks/B5-linux.md` §3 (config and `storescu` example), `team/youssef-linux/ansible/host_vars/pacs01.yml` | DECIDED |
| `D-02` | The patient portal is served at **`/portal/`** on portal01; `/interface` and `/adminer` stay blocked. | The latest handoff passes `/portal/` and blocks the staff paths, which is also the safer posture. `/interface` is never reachable from the internet. | `report/B-runbooks/B5-linux.md` §4 | DECIDED |
| `D-03` | The radiology share is authorised through the AD group **`GRP-Radiology`**, not a local account. | The project is an identity-integration project; a local account contradicts the AD design and would not survive the domain join. Dependency: the share is not enabled until `GRP-Radiology` exists and pacs01 is joined (GATE-2 and GATE-3). | `report/B-runbooks/B5-linux.md` §6 | DECIDED |
| `D-04` | Azure stays in **`spaincentral` with `Standard_D2s_v4`**, and only synthetic lab data leaves Egypt. | It is the approved region and size (PR #7). No real patient data is stored or transferred, so the PDPL cross-border question stays a documented production consideration rather than a live exposure; the ranked production recommendation and the Art. 14-15 analysis remain in Deliverable D, with the secondary-source caveat on the law text recorded in `report/source-compliance-review-log.md`. | `report/B-runbooks/B6-cloud.md` §1 and §7, `team/azure-preflight.md`, Chapter 6 §6.6 | DECIDED |
