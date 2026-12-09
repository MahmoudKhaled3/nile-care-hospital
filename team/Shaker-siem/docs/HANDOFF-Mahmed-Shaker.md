# Nile Care Hospital — Team Member Handoff Report (`Mahmed Shaker`)

| Field | Value |
|---|---|
| Name & Brief | Mahmed Shaker — `team/05-Mahmed-Shaker.md` (siem01, Wazuh, Evidence & Report Assembly) |
| Handoff Date & Revision / Branch | 2026-12-09 — Base siem01 + Wazuh Staging, submitted as PR #11 (`mohamedshaker606-patch-2`, merge commit `9763c18`) |
| Environment Used | Windows Laptop + VMware Workstation + Ubuntu Server 24.04.3 LTS (`siem01`: 2 vCPU, 4 GB RAM, 24 GB disk, NAT staging) |
| Estimated Time Remaining | `<PENDING>` (depends on Gate 3 & Gate 4 completion before Gate 5 integration on Mahmoud's laptop) |

| Deliverable Item | Status | Expected Outcome | Observed Result | Handoff File / Evidence | Missing Items / Issues & Owner |
|---|---|---|---|---|---|
| 1. Build clean base `siem01` VM (pre-Gate 3) | `STAGED` | Ubuntu Server 24.04, `2 vCPU`, `4 GB RAM`, `24 GB` disk, updated OS, base packages, `lynis-before` baseline | Built `siem01` per design specs, enabled OpenSSH (`opsadmin`), set timezone to `Africa/Cairo`, updated OS, installed base packages, and ran `lynis-before` (`Hardening index = 64`, `255` tests, `Lynis 3.0.9`). Saved clean baseline snapshot `siem01-base-clean`. | `siem01-vm-settings-staged.png`, `siem01-lynis-before-staged.png` | Reproduce on Mahmoud's laptop (`VMnet16`, `10.10.60.21`) and hand over to Youssef for Ansible setup in **Gate 3**. |
| 2. Standalone Wazuh Staging on `siem01` | `STAGED` | Install Wazuh all-in-one, tune JVM heap to 1 GB, configure agent groups, FIM, custom decoder/rules, and validate rule `100100` | Installed `Wazuh v4.9.2` (revision `40921`), tuned JVM heap to `-Xms1g -Xmx1g`, verified all 3 services (`active`), accessed Dashboard, created `linux-servers` and `windows-clients` groups, configured FIM (`agent.conf`), added `local_decoder.xml` & `local_rules.xml`, and verified rule `100100` via `wazuh-logtest` (`level 12`, `Alert to be generated`). Saved snapshot `siem01-wazuh-staged`. | `siem01-wazuh-version-staged.png`, `siem01-wazuh-dashboard-staged.png`, `siem01-vip-rule-logtest-staged.png` | Configure syslog listener on `10.10.60.21:514` and enroll live agents during **Gate 5** on Mahmoud's laptop. |
| 3. Gate 5 Integrated Wazuh & Agent Enrollment | `NOT RUN` | Enroll Linux, Windows, pfSense/Suricata, and cloud-dr agents; capture live VIP alert (`rule 100100`) from OpenEMR | `<PENDING>` | `<PENDING>` (`fig-7.2-wazuh-dashboard.png`, `wazuh-vip-alert.png`) | Awaiting Gate 3 & Gate 4 acceptance; coordinate with Mahmoud, Youssef, and Iprahim. |
| 4. Wazuh Configuration Backup (Gate 6 / B8 §3) | `NOT RUN` | Back up `/var/ossec/etc` to private GitHub repo and weekly `restic` snapshot | `<PENDING>` | `<PENDING>` | Execute during **Gate 6** after Gate 5 configuration is finalized. |
| 5. Diagrams, Evidence Register, Ch. 9 Tables & Report QA | `PARTIAL` | draw.io diagrams, Appendix C register, Chapter 9 result tables, `report-qa.md`, and assembled report | Initial versions committed: architecture diagram, Appendix C register (5 staging items logged, live items `PENDING`), Chapter 9 tables (staging row filled, live rows `PENDING`), `report-qa.md` (pre-Gate 5). The assembled report has not started. | `team/Shaker-siem/docs/fig-7.1-siem-architecture.drawio`, `Appendix-C-Evidence-Register.md`, `Chapter-9-Results-Tables.md`, `report-qa.md` | Assembled report and final QA run belong to Gate 6, after Gate 5 evidence exists. |

---

## Reproduction Steps & Technical Notes

- **OS & Software Versions:** Ubuntu Server `24.04.3` LTS | Lynis `3.0.9` | Wazuh `v4.9.2` (revision `40921`).
- **Secrets & Credentials:** `opsadmin` password and Wazuh Dashboard `admin` password are stored securely outside the repository (`<SET-IN-VAULT>`). No secrets appear in files or screenshots.
- **Staging vs. Final Lab Difference:** Staging uses VMware `NAT` (`192.168.101.150/24` on `ens33`). On Mahmoud's final lab laptop, the NIC maps to `VMnet16` with static IP `10.10.60.21/24` per `A-design-package.md`.
- **Errors Encountered & Fixes:**
  - **Error:** Applying rule `100140` (Suricata) directly from `B7-security.md` with `<decoded_as>suricata</decoded_as>` caused `wazuh-manager` to fail on restart; `wazuh-analysisd -t` reported `ERROR: Invalid decoder name: 'suricata'`.
  - **Fix:** Updated rule `100140` to match `<program_name>suricata</program_name>`. Re-ran `wazuh-analysisd -t` (clean) and restarted `wazuh-manager` (`active`).

## Integration Checkpoint

| Question | Answer |
|---|---|
| Who receives this handoff and what do they start with? | **Mahmoud & Youssef:** Receive `siem01-base-clean` (or rebuild steps) to configure `10.10.60.21` on `VMnet16` and install Ansible in **Gate 3**. |
| Which Gates, Chapters, or Figures are affected? | **Gate 3** (Ansible), **Gate 5** (Wazuh), Chapter 7 (`fig-7.2-wazuh-dashboard.png`), and Chapter 9 (Scenarios 3, 5, 6, 9). |
| Where is the rollback point if an update fails? | Clean base snapshot `siem01-base-clean` (pre-Wazuh) and staged snapshot `siem01-wazuh-staged` (post-Wazuh configuration). |
| Shaker: Have all evidence files been opened and verified? | Yes — all 5 staging screenshots were reviewed and confirmed free of secrets. |
| Mahmoud: Do outputs match the design and run in the target environment? | `<PENDING>` (awaiting integration on Mahmoud's laptop). |
| Decision & Date | `<PENDING>` |
