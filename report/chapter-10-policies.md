# Chapter 10 - Security policies

Owner: Mahmoud Khaled. Date: 2026-12-12.

State: eight policies are written and mapped to ISO/IEC 27001:2022 Annex A and to the Egyptian Personal Data Protection Law. Every policy statement that names a technical control records whether that control is designed, built or evidenced, because a policy that names a control which does not exist weakens the report rather than strengthening it. The mapping behind those statements is in `report/policy-control-evidence-review.md`.

---

## 10.0 How to read this chapter

Each policy states its purpose, scope, the controls that implement it, and the evidence that exists today. The status vocabulary is the same as the rest of the report: a control is **designed** when it is specified, **built** when it is configured, and **evidenced** when a command output or capture exists. Most controls in this chapter are built and not yet evidenced, and the tables say so.

Three frameworks are referenced: ISO/IEC 27001:2022 Annex A for the control structure, the Personal Data Protection Law for the legal duties, and the HIPAA Security Rule as an alignment reference rather than an applicable jurisdiction.

## 10.1 Access control

**Purpose.** Access to hospital systems is limited to authorised people, based on role, and reviewable afterwards.

**Scope.** The directory, the record system, the image archive, the portal, file services, the firewall and the recovery site.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Access is granted through role groups, never directly | Six role groups in the directory, and share and application permissions granted to groups | Built; group inventory captured, `<PENDING>` |
| Least privilege, cross-department access denied and logged | Inter-VLAN matrix with explicit logged denies | Designed and partly built; the deny-and-log tests have not run |
| Privileged access is separate from daily accounts | Dedicated administrative accounts and a restricted remote-desktop policy | Built; policy report `<PENDING>` |
| Network access is segmented | Firewall rule set and the server segment | Built; functional tests open |
| Linux servers join the domain only for administration | Directory integration restricted to the administrators group | Configuration written; the join waits on the directory gate |
| Access is revoked through a joiner, mover, leaver process | Account lifecycle procedure | Designed; no leaver has been exercised |
| A break-glass account exists and raises an alert | Dedicated account plus a detection rule | Rule verified in the rule tester only; no live alert |
| Record access is logged and monitored | Application audit log forwarded to the SIEM | Log path configured; forwarding unverified |

**Roles.** The IT manager approves privileged rights, department heads approve group membership, operations implement, and the security analyst reviews access records.

**Enforcement.** Quarterly access review; violations follow the acceptable-use policy; emergency changes are reviewed within 24 hours.

## 10.2 Authentication

**Purpose.** Every identity authenticates with strength proportional to what it reaches, and secrets are never exposed.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Password length 12, complexity, history 12, maximum age 90 days, lockout 5 attempts for 15 minutes | Security baseline policy object | Built; the policy was relaxed during the build and has to be restored, which is an open item |
| Multi-factor authentication for remote clinical access | TOTP through the firewall user manager on the remote-access service | Built; testing is limited to the local side by the domestic router |
| Secrets are stored only in the password vault | Vault use recorded in the contribution rules, no secret in the repository | Built; enforced by review |
| Local administrator passwords are unique per machine and rotated | LAPS, backed up to the directory | Designed, **not configured** |
| Remote authentication is protected against brute force | Fail2ban on Linux hosts, lockout on the domain | Configured; the ban has not been demonstrated on the final lab |
| Authentication failures are monitored | Detection rules and log forwarding | Rules written; no live event |

**Roles.** Operations own enforcement, users are accountable for their secrets, and the analyst reviews anomalies weekly.

## 10.3 Acceptable use and personal devices

**Purpose.** Define acceptable use and the conditions under which personal devices may touch hospital systems.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Unapproved software is blocked | Application control allow-list | Configured in **audit** mode only; no application has been blocked |
| Removable media are blocked on clinical and administrative clients | Removable storage policy object | Built; no client-side test captured |
| Personal devices reach the internet only | Guest segment with deny-all to internal networks and logged denials | Designed; the isolation test has not run |
| Screen lock at five minutes | Screen saver policy object | Built; no client-side test captured |
| Monitoring of system activity is disclosed to staff | Onboarding disclosure in the policy | Written; no acknowledgement record |

**Roles.** All staff acknowledge the policy at onboarding, department heads ensure compliance, and operations implement the controls.

## 10.4 Data protection and privacy

**Purpose.** Protect the confidentiality and integrity of personal and clinical data in line with the Personal Data Protection Law and ISO/IEC 27001:2022.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Lawful basis, consent and sensitive-data rules are applied | Policy statements and consent records procedure | Written; nothing exercised, because the laboratory holds no personal data |
| Data in transit is encrypted | TLS on every web interface and the tunnel for replication | Built for the web interfaces; tunnel not up |
| Exports are encrypted before they leave the host | Client-side encryption with keys held on premises | Procedure written; no export executed |
| Retention and deletion follow the clinical schedule | Backup retention rules | Designed; pruning untested |
| Breach notification within 72 hours | Incident procedure with a named notification owner | Written; not exercised |
| The laboratory processes only synthetic or public data | Generated dataset and public anonymised images, both hashed | **Evidenced**: manifest with versions, seed, counts and hashes |

The last row is the one place in this chapter where the claim rests on real evidence rather than on configuration, and it is the claim that matters most: the statement that no personal data is processed is backed by a manifest rather than by an assertion.

**Cross-border note.** The recovery site holds a replica and backups outside Egypt. With synthetic data that raises no legal question. With real patient data it would, and a legal opinion on cross-border data flow is outside the scope of this report and would need review before any real data were placed there. The policy does not state a conclusion it cannot support.

## 10.5 Incident response

**Purpose.** Detect, triage, contain, eradicate and learn from incidents in a repeatable way, and meet the statutory notification duty.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Detection is continuous | Intrusion detection on six interfaces, agent telemetry, log collection, file screening | Intrusion detection running with WAN alerts observed; no agent enrolled; screening not configured |
| Events are triaged within one working hour | Severity scale and triage procedure | Written; no incident exercised |
| A major incident invokes the recovery runbook | Recovery runbook with isolation, scope, eradication and restore steps | Written; no timed exercise |
| Personal-data breaches are notified within 72 hours | Notification procedure and named owner | Written; not exercised |
| Evidence is preserved before remediation | Append-only timeline log | Format defined; no exercise |
| Post-incident review within five working days | Review template | Written; not used |
| Drills run at least once per semester | Two scenarios in the test plan | Not run |

## 10.6 Backup and retention

**Purpose.** Guarantee recoverability within the stated objectives and retain data no longer than the schedule allows.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Three copies, two media, one off site and immutable | Replication, nightly encrypted dump, immutable container | Storage policy exists; no copy has been written |
| Backups cannot be deleted by ransomware | 365-day retention policy on the container | Provisioned; deletion attempt not tested |
| Backups are validated by restore, not by job success | Restore drill in the recovery runbook | Not run |
| Retention follows the schedule and expired copies are pruned | Backup client retention rules | Designed; untested |
| Keys never sit on the backup target | Client-side encryption with keys on premises | Built by design; no backup written yet |

## 10.7 Patch and vulnerability management

**Purpose.** Keep exposure measured and reduced through a repeating cycle.

**Statements and controls.**

| Statement | Control that implements it | Status |
|---|---|---|
| Every asset is known before it can be patched | Asset inventory in the design package | Written; inventory verified against the hypervisor `<PENDING>` |
| Security updates are applied on a cadence | Update deferral policy on servers and clients | Built; no compliance report |
| Vulnerability scanning runs before and after hardening | Scanner with a single policy, two exports | **Not run** |
| Hardening baselines are applied before production segments | Hardening playbook and policy baseline | Playbook written; never executed |
| Findings that cannot be patched get a documented acceptance | Risk acceptance procedure | Written; no finding to accept yet |

The honest state of this policy is that it describes a cycle that has not completed a single turn: no scan, no comparison, no patch report. The one number that exists is a hardening index of 64 measured on the SIEM host before hardening, reported as a single measurement and not as a delta.

## 10.8 Roles and escalation

| Role | Responsibility |
|---|---|
| Incident commander | Severity assignment, decisions, authorises recovery |
| Security analyst | Triage, evidence preservation, scope assessment, review |
| Systems engineer | Containment and recovery execution |
| Cloud and recovery engineer | Cloud site, tunnel, storage, cloud-side recovery |
| Data and compliance lead | Data provenance, references, policy wording, simulated communications |
| Evidence and release lead | Evidence register, report assembly, release checks |

**Escalation.** Detection by anyone or by a monitor, then the analyst within one working hour, then the incident commander for a major incident, and the compliance lead for simulated communications. Out of hours the on-call rotation covers the commander and engineer roles, and the compliance lead is engaged immediately for any suspected personal-data breach.

## 10.9 What this chapter does not claim

Of the eight policies, one control area rests on evidence (synthetic data only), a handful are built and unevidenced, and several are designed and not configured at all. The chapter states which is which in every table rather than at the end, because a reader who stops after the statements would otherwise take the whole chapter as current practice.

## Evidence register (chapter 10)

| File | Content | State |
|---|---|---|
| `policy-control-evidence-review.md` | Full mapping of statement to control to evidence | Committed |
| `gpresult-<host>.html` | Applied policy per host | `<PENDING>` |
| `access-review-2026-12.csv` | Group membership review | `<PENDING>` |
| `fail2ban-sshd-<host>.txt` | Brute-force protection state | `<PENDING>` |
| `wazuh-rule-100130-logtest.txt` | Break-glass rule verification | `<PENDING>` |
| `scan-before.csv`, `scan-after.csv` | Vulnerability comparison | `<PENDING>` |
