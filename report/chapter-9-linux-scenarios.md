# Chapter 9 (Linux rows) - scenarios 4, 5 and 9

Owner: Mahmoud Khaled. Date: 2026-12-12. These are the result rows for the three scenarios that
exercise the Linux side of the build. The remaining scenarios belong to the firewall, Windows and
disaster-recovery sections of the chapter.

State: none of the three has been executed. Each row states the pass criterion, the command that
produces the result and what is still missing, rather than a result. No value in this file is a
measurement.

---

## Scenario 4 - guest segmentation

**Purpose.** Show that a device on the guest network reaches the internet and nothing internal.

**Setup.** `lin-client` is re-homed to VLAN 50 at 10.10.50.60. The firewall denies guest traffic to
every internal segment and logs the denial.

**Procedure.**

```bash
# from lin-client on VLAN 50
ping -c 3 10.10.70.21          # emr01, expected: no reply
curl -m 5 -k https://10.10.40.10/portal/   # portal01, expected: no connection
curl -m 5 https://www.ubuntu.com           # internet, expected: reachable
```

The firewall log on `fw01` is then checked for the denied attempts, and the SIEM is checked for the
matching event. If no IDS signature fires, that is recorded as a coverage note; a detection is never
invented to make the row look complete.

**Pass criterion.** Zero successful connections from the guest segment to any internal address, and
the denials visible in the firewall log.

| Field | Value |
|---|---|
| Internal connections that succeeded | `<PENDING>` |
| Deny entries in the firewall log | `<PENDING>` |
| SIEM event correlation | `<PENDING>` |
| Result | `<PENDING>` |
| Evidence | `fig-9.4-guest-segmentation.png`, `fw01-deny-log.txt` |

## Scenario 5 - SSH protection

**Purpose.** Show that repeated failed SSH attempts are banned, that the ban is visible to the SIEM, and
that the address is released cleanly afterwards.

**Setup.** `lin-client` on VLAN 60 at 10.10.60.150, which is the only segment permitted to reach SSH on
the servers. Fail2ban is configured to ban after five failures for one hour.

**Procedure.**

```bash
# from lin-client, with a disposable test identity, never a real credential
for i in $(seq 1 6); do ssh baduser@10.10.70.21; done
fail2ban-client status sshd            # on emr01: the source address is listed as banned
fail2ban-client set sshd unbanip <addr>  # clean release after the evidence is captured
```

The Wazuh manager is then checked for the matching authentication-failure event and the ban event.

**Pass criterion.** The source address is banned after the configured number of failures, the SIEM
records both the failures and the ban, and the address can be released without restarting the service.

| Field | Value |
|---|---|
| Failures before the ban | `<PENDING>` |
| Ban visible in `fail2ban-client status sshd` | `<PENDING>` |
| SIEM event for the ban | `<PENDING>` |
| Clean unban | `<PENDING>` |
| Result | `<PENDING>` |
| Evidence | `fig-9.5-ssh-ban.png`, `fail2ban-sshd-emr01.txt` |

## Scenario 9 - vulnerability scan before and after hardening

**Purpose.** Measure what hardening changed, using the same scanning policy on the same hosts before
and after.

**Setup.** Nessus Essentials with one policy, credentialed checks where the target supports them, run
against the Linux hosts before hardening and again after it. The tool substitution is stated in the
limitations: Nessus Essentials rather than OpenVAS, because a GVM virtual machine does not fit the host
memory budget.

**Procedure.** Scan, export the findings as CSV, apply the hardening playbook, scan again with the same
policy, export again, then compare the two exports per severity.

**Pass criterion.** The comparison is complete and the change is explained; the scenario does not
require the second scan to show zero findings, because a zero-finding hospital network would be a
suspicious result rather than a good one.

| Field | Value |
|---|---|
| Critical / High / Medium / Low before | `<PENDING>` |
| Critical / High / Medium / Low after | `<PENDING>` |
| Findings closed by the hardening | `<PENDING>` |
| Findings accepted with a reason | `<PENDING>` |
| Result | `<PENDING>` |
| Evidence | `scan-before.csv`, `scan-after.csv`, `fig-9.9-vulnerability-comparison.png` |

Two related measurements belong beside this row and are also empty: the Lynis hardening index per host
before and after (Chapter 7, section 7.5.3), and the Ansible run itself, which has never executed and
therefore has no output to compare.

## What these three rows have in common

Each one needs the same four things before it can report a result: the final lab built, the automation
executed, the SIEM reachable so that events can be correlated, and the evidence captured to a file. The
first is a build task with a written kit, the second is one command per playbook, the third is the
`siem01` base image, and the fourth is a screenshot discipline. None of them is an analysis problem, and
none of them can be closed by writing.

## Evidence register (chapter 9, Linux rows)

| File | Content | State |
|---|---|---|
| `fig-9.4-guest-segmentation.png` | Guest segment reachability results | `<PENDING>` |
| `fw01-deny-log.txt` | Firewall denials for the guest attempts | `<PENDING>` |
| `fig-9.5-ssh-ban.png` | Fail2ban ban and SIEM event | `<PENDING>` |
| `fail2ban-sshd-emr01.txt` | Jail status on `emr01` | `<PENDING>` |
| `scan-before.csv`, `scan-after.csv` | Nessus exports, same policy | `<PENDING>` |
| `fig-9.9-vulnerability-comparison.png` | Before-and-after comparison | `<PENDING>` |
