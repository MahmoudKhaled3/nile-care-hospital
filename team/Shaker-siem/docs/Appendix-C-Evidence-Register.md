# Appendix C — Evidence Register (`Nile Care Hospital`)

**Owner:** Mahmed Shaker (`team/05-Mahmed-Shaker.md`)  
**Last Updated:** 2026-12-02  
**Evidence Directory:** `D:\NileCare\evidence\`

> **QA Rule:** Every screenshot must be opened, verified against its target deliverable, and confirmed free of plaintext passwords, API keys, or sensitive credentials before marking `Secrets Free = Yes`.

## 1. Local Staging Evidence (`siem01` — Pre-Gate 5)

| Evidence ID | Filename | Gate / Phase | Description | Date Captured | Status | Secrets Free | Target Chapter / Figure |
|---|---|---|---|---|---|---|---|
| `EV-001` | `siem01-vm-settings-staged.png` | Phase 1 (Base VM) | VMware settings for `siem01` (2 vCPU, 4 GB RAM, 24 GB disk, Ubuntu 24.04.3 LTS) | 2026-12-02 | `STAGED` | Yes | Ch. 5 / Handoff |
| `EV-002` | `siem01-lynis-before-staged.png` | Phase 1 (Base VM) | Lynis 3.0.9 baseline audit on `siem01` before hardening (`Hardening index = 64`, `255` tests) | 2026-12-02 | `STAGED` | Yes | Ch. 9 (Hardening Table) |
| `EV-003` | `siem01-wazuh-version-staged.png` | Phase 2 (Staging) | Wazuh `v4.9.2` (revision `40921`) version check, `wazuh-indexer` active status, and staging IP | 2026-12-02 | `STAGED` | Yes | Ch. 7 / Handoff |
| `EV-004` | `siem01-wazuh-dashboard-staged.png` | Phase 2 (Staging) | Wazuh Dashboard accessible over HTTPS (`192.168.101.150`), Manager & Indexer operational | 2026-12-02 | `STAGED` | Yes | Ch. 7 (Staging Proof) |
| `EV-005` | `siem01-vip-rule-logtest-staged.png` | Phase 2 (Staging) | `wazuh-logtest` verification of custom decoder `openemr_audit` and VIP rule `100100` (`level 12`, `Alert to be generated`) | 2026-12-02 | `STAGED` | Yes | Ch. 7 / Ch. 9 (Scenario 6) |

---

## 2. Integrated Final Lab Evidence (`Gate 3 – Gate 6` — Pending)

| Evidence ID | Filename | Gate / Phase | Description | Owner | Status | Secrets Free | Target Chapter / Figure |
|---|---|---|---|---|---|---|---|
| `EV-101` | `fig-7.2-wazuh-dashboard.png` | Gate 5 | Live Wazuh Dashboard on `10.10.60.21` showing all enrolled Linux, Windows, pfSense, and cloud-dr agents | Mahmed Shaker | `PENDING` | `<PENDING>` | Ch. 7 (`fig-7.2`) |
| `EV-102` | `wazuh-vip-alert.png` | Gate 5 | Live Wazuh alert for rule `100100` triggered by accessing `PAT-VIP-001` on `emr01` | Mahmed Shaker | `PENDING` | `<PENDING>` | Ch. 9 (Scenario 6) |
| `EV-103` | `siem01-lynis-after.png` | Gate 3 / Gate 5 | Lynis post-hardening audit score on `siem01` after Ansible hardening | Youssef / Mahmed Shaker | `PENDING` | `<PENDING>` | Ch. 9 (Hardening Table) |
| `EV-104` | `wazuh-config-backup.png` | Gate 6 | Proof of `/var/ossec/etc` backup in private GitHub repo and `restic` snapshot | Mahmed Shaker | `PENDING` | `<PENDING>` | Ch. 8 / Gate 6 |