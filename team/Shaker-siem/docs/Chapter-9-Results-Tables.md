# Chapter 9 — Verification & Testing Results Tables (`Nile Care Hospital`)

**Owner:** Mahmed Shaker (`team/05-Mahmed-Shaker.md`)  
**Last Updated:** 2026-12-03  
**Status:** `TEMPLATE / STAGED` (Awaiting Gate 3 & Gate 5 live lab measurements)

---

## Table 9.1 — Linux Server Hardening Comparison (`Lynis` Before vs. After)

| Hostname | Role | IP Address (`Final Lab`) | Lynis Version | Score Before (`Baseline`) | Score After (`Post-Ansible`) | Improvement (`Delta`) | Evidence IDs |
|---|---|---|---|---|---|---|---|
| `siem01` | Wazuh SIEM Server | `10.10.60.21` | `3.0.9` | `64` (`255` tests) | `<PENDING>` | `<PENDING>` | `EV-002`, `EV-103` |
| `emr01` | OpenEMR Application Server | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| `pacs01` | Orthanc PACS Server | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| `db01` / Other Linux | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |

---

## Table 9.2 — Security & SIEM Verification Scenarios (Wazuh Scope)

| Scenario # | Test Description | Target Host / Component | Expected Wazuh Rule / Outcome | Observed Result | Status | Evidence ID |
|---|---|---|---|---|---|---|
| `Scenario 3` | Brute-force SSH login attempt & Fail2ban active block | Linux Servers + `siem01` | Fail2ban bans source IP; Wazuh triggers Rule `100120` (`level 10`) | `<PENDING>` | `NOT RUN` | `<PENDING>` |
| `Scenario 5` | Unauthorized file modification in monitored sensitive path (FIM) | `emr01` (`/var/www/html/openemr/etc`, `/etc/nginx`, `/etc/mysql`) | Real-time `syscheck` FIM alert generated in Wazuh Dashboard | `<PENDING>` | `NOT RUN` | `<PENDING>` |
| `Scenario 6` | Access to VIP patient medical record (`PAT-VIP-001`) | `emr01` (`OpenEMR`) → `siem01` | Custom decoder `openemr_audit` extracts `patient_id`; Wazuh triggers Rule `100100` (`level 12`) | Staging verified via `wazuh-logtest` (`Alert to be generated`); live Gate 5 test pending | `STAGED` | `EV-005` (Staging), `EV-102` (Live) |
| `Scenario 9` | IDS alert forwarding from firewall & break-glass account monitoring | `pfSense` (`Suricata`) / `svc-breakglass` → `siem01` | Syslog reaches `10.10.60.21:514`; Rules `100140` (`level 9`) & `100130` (`level 12`) trigger | `<PENDING>` | `NOT RUN` | `<PENDING>` |

---

## Table 9.3 — Wazuh Agent Enrollment & Telemetry Summary (`Gate 5`)

| Agent Name | OS / Platform | Assigned Group | IP Address | Connection Status | FIM Enabled | Evidence ID |
|---|---|---|---|---|---|---|
| `emr01` | Ubuntu Server 24.04 | `linux-servers` | `<PENDING>` | `<PENDING>` | Yes | `EV-101` |
| `pacs01` | Ubuntu Server 24.04 | `linux-servers` | `<PENDING>` | `<PENDING>` | Yes | `EV-101` |
| `win-client01` | Windows 10/11 | `windows-clients` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `EV-101` |
| `pfSense` (Syslog) | FreeBSD / Suricata | Syslog (`UDP/TCP 514`) | `<PENDING>` | `<PENDING>` | N/A | `EV-101` |
| `cloud-dr` | Linux DR Node | `linux-servers` | `<PENDING>` | `<PENDING>` | `<PENDING>` | `EV-101` |