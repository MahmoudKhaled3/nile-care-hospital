# Policy to control to evidence review

Owner: Mahmoud Khaled. Date: 2026-12-12. Reviewed against: `report/D-policies.md` (version 1.0,
2026-11-19), `report/A-design-package.md`, `report/C-test-plan.md`, `team/STATUS.md` and the
implementation runbooks.

## Why this exists

Chapter 10 states eight security policies. A policy that names a control which does not exist, or
which exists but has no evidence behind it, weakens the report rather than strengthening it. This
review walks each policy statement that names a technical control, records what actually implements
it in this project, and states whether any evidence exists today. Where the answer is "designed but
not built" or "built but not evidenced", the policy text is corrected in the same pass so the report
claims only what the lab can show.

## Method

For each policy in `D-policies.md`: extract every statement that names a control (a GPO, a firewall
rule, a Wazuh rule, a runbook step), find where that control is specified or built, and record the
strongest evidence available on 2026-12-12. Evidence maturity uses the same scale as
`team/STATUS.md`: `NOT RUN`, `STAGED`, `REPRODUCED`, `MEASURED`.

## Findings by policy

### 10.1 Access control

| Statement | Control named | Where it is specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.1.1 role-based groups | GRP-Doctors-ER, GRP-Nurses, GRP-Pharmacists, GRP-Billing, GRP-Radiology, GRP-IT-Admins | A section 4, B4 section 4 | Groups created with 11 GPOs on the domain; `GRP-Radiology` is the authorised group for PACS access (`D-03`) | `STAGED` |
| 10.1.2 least privilege, cross-department denied and logged | Inter-VLAN matrix | A section 6 (Tables 3.4/3.5), B0 | Matrix specified; firewall functional tests (deny-and-log cases) are still open in Gate 1 | `NOT RUN` |
| 10.1.5 Linux join limited to administrative hosts | SSSD access filter | B5 section 3 | SSSD configuration written; the join itself waits on Gate 2 | `NOT RUN` |
| 10.1.7 break-glass account raises Wazuh rule 100130 | `svc-breakglass`, rule 100130 | B7 section 5, `team/Shaker-siem/wazuh-config/` | The rule was checked in `wazuh-logtest` only; no live agent has produced the alert, and siem01 is not reachable from the lab yet | `STAGED` |

Correction applied to the chapter text: statement 10.1.7 keeps the design intent but the report must
not say the alert has been observed. Chapter 7 records rule 100130 as verified in the rule tester.

### 10.2 Password and authentication

| Statement | Control named | Where specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.2.1 length 12, history 12, age 90, lockout 5/15 | GPO `Security-Baseline` | B4 section 5 | GPO exists on the domain; the password policy was temporarily relaxed during the build and has to be restored, which is recorded as an open item in `team/STATUS.md` | `STAGED` |
| 10.2.2 MFA for remote clinical access | pfSense User Manager TOTP, OpenVPN UDP 1194 | B0, B7 | Configured on fw01; inbound testing is limited by the home router NAT, so the evidence is LAN-side only | `STAGED` |
| 10.2.5 unique local administrator passwords | Windows LAPS backed up to AD | B7 | Specified in the runbook; not yet configured on the domain controllers | `NOT RUN` |
| 10.2.6 Fail2ban 5 attempts / 1 hour | Fail2ban jail | B5 section 6 | Configured on the Linux staging hosts; the ban event has not been demonstrated on the final lab | `STAGED` |

Correction applied: statement 10.2.5 described LAPS as if it were in place. The chapter text now
presents it as the intended control with the configuration step referenced, and section 11.3 lists it
among the controls not yet exercised.

### 10.3 Acceptable use and BYOD

| Statement | Control named | Where specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.3.2 removable media blocked | GPO `Block-USB` | B4 section 6 | GPO exists in the domain; no client-side test recorded | `STAGED` |
| 10.3.3 unapproved software blocked | AppLocker allow-list | B4 section 7, B7 | AppLocker is configured in **AuditOnly** on the Windows 11 Education client. Enforcement has not been switched on, so no deny event exists | `STAGED` |
| 10.3.4 BYOD internet only | Guest VLAN 50 deny-all, DHCP relay | A section 6, B0 | Guest isolation is a Gate 1 test and has not been run | `NOT RUN` |
| 10.3.7 screen lock 5 minutes | GPO `Lock-Screen-5min` | B4 section 6 | GPO exists; no recorded client test | `STAGED` |

Correction applied: the AppLocker statement now says the control is configured in audit mode and that
enforcement is the remaining step. The report must not imply an application was ever blocked.

### 10.4 Data protection and privacy

| Statement | Control named | Where specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.4.4 encryption in transit | TLS on nginx (emr01, portal01, pacs01) | B5 | TLS configured on the staging stack; the study read-back test over HTTPS passed on TCP 4242 for DICOM | `STAGED` |
| 10.4.4 encryption of exports | GPG client-side, keys held in Egypt | B8 section 1.2 | Procedure written; no export executed | `NOT RUN` |
| 10.4.10 synthetic data only | Synthea and TCIA datasets | `team/data/data-manifest.md` | 10 Synthea patients (seed `20261212`) and 58 public de-identified CT images, both generated 2026-12-12 and hashed | `REPRODUCED` |

This is the one policy area with real evidence, because the data work is done. It is also the area
where the claim matters most: the statement that no personal data is processed is now backed by a
manifest with versions, seeds and hashes rather than by assertion.

### 10.5 Incident response

| Statement | Control named | Where specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.5.1 continuous detection | Wazuh agents, Suricata, FSRM, syslog | B7, B8 | Suricata 7.0.10 is running IDS-only on six interfaces with ET Open loaded and WAN alerts observed (2026-12-10). Wazuh v4.9.2 runs on staging siem01 with no enrolled lab agent. FSRM screening is not configured. Syslog delivery is unverified because siem01 is not reachable | `STAGED` |
| 10.5.3 P1 invokes the DR runbook | B8 failover runbook | B8 | Runbook written; no timed failover has been executed | `NOT RUN` |
| 10.5.6 post-incident review within 5 days | DR timeline log | B8 | The log format exists; no incident has been exercised | `NOT RUN` |

### 10.6 Backup and retention

| Statement | Control named | Where specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.6.1 3-2-1 with immutable offsite copy | restic to Azure Blob, immutability policy | A section 10, B8 | Storage account `nilecarebkup561983` exists with a 365-day immutability policy and versioning enabled. No restic job has run against it | `STAGED` |
| 10.6.2 immutability verified by deletion attempt | Scenario 8 | C-test-plan | Not run | `NOT RUN` |
| 10.6.4 backups validated by restore | Scenarios 7-8 | C-test-plan | Not run | `NOT RUN` |
| 10.6.7 recovery objectives from Table 8.2 | MariaDB replication, nightly dump | A section 11, B8 | Replication is not running; the IPsec tunnel is down | `NOT RUN` |

Correction applied: the chapter text now separates the immutable storage that exists from the restore
test that does not. The report states the target RTO and RPO as targets.

### 10.7 Patch and vulnerability management

| Statement | Control named | Where specified | Evidence today | Maturity |
|---|---|---|---|---|
| 10.7.2 patch cadence via deferral GPOs | Server/clinical deferral GPOs | B4 section 8 | GPOs specified; WSUS is deliberately not deployed (section 11.3) | `STAGED` |
| 10.7.3 authenticated scans before and after hardening | Nessus Essentials | C-test-plan scenario 9 | Not run | `NOT RUN` |
| 10.7.5 Lynis indices recorded before and after | Ansible `hardening.yml` | B5, `team/Shaker-siem/` | Lynis index 64 measured on the siem01 staging build **before** hardening; the after value does not exist | `STAGED` |

Correction applied: the policy statement no longer implies a before/after pair. Only the before value
exists, and Chapter 9 reports it as a single measurement.

### 10.8 Roles

The table in 10.8 named a data and compliance lead who is no longer part of the project. The role is
now held by the project owner, and the table is updated accordingly; the escalation path changes from
"data and compliance lead" to "project owner". No other role changes.

## What the review changes in the report

1. Every policy statement that named a control as if it were operating now states whether the control
   is designed, built or evidenced. The distinction is carried in the policy text itself, not only in
   the limitations section.
2. AppLocker is described as configured in audit mode. The report does not claim an application was
   blocked.
3. Wazuh rule 100130 is described as verified in the rule tester, not as an observed alert.
4. Windows LAPS is described as the intended control with its configuration step, not as configured.
5. Backup immutability is described as provisioned and untested for restore.
6. The Lynis figure is reported as one measurement (before hardening) and not as a delta.
7. The role table no longer names a person who has left the project.

## What this review could not fix

The gaps are implementation gaps, not wording gaps. Nothing in this document turns a `NOT RUN` control
into a measured one: the firewall functional tests, the client-side GPO tests, the AppLocker
enforcement test, the SIEM enrollment, the replication, the restore and the vulnerability scan are all
still work that has to be executed on the final lab before Chapter 9 can report results. What the
review does is stop Chapter 10 from implying they already were.
