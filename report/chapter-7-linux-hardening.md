# Chapter 7 (Linux half) - hardening of the Linux hosts

Owner: Mahmoud Khaled. Date: 2026-12-12. This section covers the Linux side of the security
implementation. The firewall and segmentation controls are in Chapter 3, the Windows hardening is in Chapter 4, and the intrusion detection deployment is recorded with the firewall in Chapter 3.

State: the hardening playbook is written and the manual configuration was applied on the staging
hosts. No hardening run has been executed from the control node, and no before-and-after comparison
exists yet. Every measured value below is `<PENDING>` with the command that produces it.

---

## 7.5.1 What the hardening does

Four mechanisms carry the Linux hardening, and each one is applied by the same playbook so that a
rebuilt host lands in the same state as the staging host.

**Kernel and network parameters.** Reverse-path filtering, refusal of ICMP redirects, no sending of
redirects, restricted `dmesg` access and SYN cookies. These are the settings that stop the host being
useful as a spoofing relay or as an amplification source.

**SSH.** Root login disabled, authentication attempts limited to four, X11 forwarding off, a
five-minute client-alive interval, and an `AllowGroups` restriction to `sudo` and `GRP-IT-Admins`. The
SSH port is reachable only from the management segment (10.10.60.0/24), which means a compromised
clinical workstation cannot even attempt a login on a server.

**Host firewall.** UFW is configured with explicit allows and then set to deny incoming by default. The
allows come from per-host variables, so `pacs01` opens 443 and the intra-VLAN DICOM and SMB ports while
`emr01` opens 443 only. The order matters and the playbook enforces it: SSH is allowed before the
default deny is set, so the run cannot lock itself out of the host.

**Intrusion response and confinement.** Fail2ban bans five failed SSH attempts for one hour, AppArmor
runs its profiles in enforce mode, and `auditd` records the system calls that matter for forensic
reconstruction.

## 7.5.2 What the checks show, and what is still missing

Each host is verified with the same four checks, and the results are the evidence for this section:

```bash
sshd -T | grep -E 'permitrootlogin|passwordauthentication|maxauthtries'
ufw status verbose
fail2ban-client status sshd
apparmor_status | grep -c 'profiles are in enforce'
```

| Host | `sshd -T` | `ufw status verbose` | Fail2ban jail | AppArmor enforce count |
|---|---|---|---|---|
| `emr01` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| `pacs01` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| `portal01` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |

The values are empty because the playbook has not run. Writing "enabled" here without the command
output would be an assertion, and the point of the table is that it is not one.

## 7.5.3 Lynis before and after

Lynis produces a hardening index that can be compared, which makes it the honest way to report a
hardening result. The baseline is taken immediately after the base build, before any hardening, and the
second run is taken after the playbook has applied:

```bash
lynis audit system --quick | tee /root/lynis-before.txt
# apply hardening
lynis audit system --quick | tee /root/lynis-after.txt
```

| Host | Before | After | Delta |
|---|---|---|---|
| `emr01` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| `pacs01` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| `portal01` | `<PENDING>` | `<PENDING>` | `<PENDING>` |

One measured value does exist and belongs to a different host: the staged `siem01` build reported a
Lynis index of **64** before hardening. It is reported as a single measurement, not as a delta, and it
is not evidence for the three hosts above.

## 7.5.4 Firewall and segmentation as a Linux control

The host firewall is the inner ring, not the only one. The inter-VLAN policy on `fw01` decides what may
cross between segments, and UFW decides what the host accepts even if a rule on the firewall is wrong.
The two are deliberately redundant: a mistake in one does not open the host.

The exception that is documented rather than hidden is the DICOM flow. `pacs01` accepts TCP 4242 and
445 only from 10.10.30.0/24, the medical segment, so the imaging traffic never leaves its VLAN and the
radiology share is not reachable from clinical workstations.

## 7.5.5 What this section does not claim

No exploit was attempted against these hosts, no scan was run against them in this chapter, and no
hardening delta is reported. Scenario 9 in Chapter 9 is where a scan measures the effect, and that scan
has not run either. What exists today is a configured baseline and a set of checks that will produce
the numbers when someone runs them on the final lab.

## Evidence register (chapter 7, Linux)

| File | Content | State |
|---|---|---|
| `sshd-t-<host>.txt` | `sshd -T` output per host | `<PENDING>` |
| `ufw-status-<host>.txt` | UFW state and rules per host | `<PENDING>` |
| `fail2ban-sshd-<host>.txt` | Jail status and banned addresses | `<PENDING>` |
| `apparmor-<host>.txt` | Enforced profile count | `<PENDING>` |
| `lynis-before.txt`, `lynis-after.txt` | Hardening index per host | `<PENDING>` |
