# Nile Care Hospital — Report Quality Assurance (`report-qa.md`)

**QA Owner:** Mahmed Shaker (`team/05-Mahmed-Shaker.md`)  
**Last Updated:** 2026-12-09  
**Overall Status:** `IN PROGRESS` (Pre-Gate 5). `[x]` means checked and closed on the date above; `[ ]` is still open.

---

## 1. Security & Secrets Hygiene Check

| Check ID | Verification Item | Status | Notes / Action Needed |
|---|---|---|---|
| `QA-SEC-01` | All screenshots in `evidence/` opened and checked for plaintext passwords, API keys, or tokens | `[x]` | 5 `siem01` staging screenshots verified clean |
| `QA-SEC-02` | All handoff files and config snippets use `<SET-IN-VAULT>` or redacted placeholders instead of real secrets | `[x]` | Verified in `HANDOFF-Mahmed-Shaker.md` |
| `QA-SEC-03` | No personal host IPs, private keys, or sensitive local paths leaked in final report figures | `[ ]` | `<PENDING>` |

---

## 2. Evidence & Appendix C Alignment

| Check ID | Verification Item | Status | Notes / Action Needed |
|---|---|---|---|
| `QA-EV-01` | Every figure referenced in Chapters 1–9 exists in `evidence/` and matches its exact filename | `[ ]` | `<PENDING>` |
| `QA-EV-02` | Every item in `Appendix-C-Evidence-Register.md` has a valid status (`VERIFIED` / `STAGED`) and owner | `[ ]` | Local staging items logged |
| `QA-EV-03` | Staging screenshots (`*-staged.png`) are replaced by final Gate 5/6 lab screenshots where required | `[ ]` | Required for `fig-7.2` and `wazuh-vip-alert.png` |

---

## 3. Technical Consistency & Formatting

| Check ID | Verification Item | Status | Notes / Action Needed |
|---|---|---|---|
| `QA-FMT-01` | Exact software versions recorded (no `4.x` or vague versions — e.g., `Wazuh v4.9.2`, `Lynis 3.0.9`, `Ubuntu 24.04.3 LTS`) | `[ ]` | Verified for `siem01` |
| `QA-FMT-02` | IP addresses, VLANs, and hostnames match `A-design-package.md` across all chapters and diagrams | `[ ]` | Confirm `siem01 = 10.10.60.21` on `VMnet16` |
| `QA-FMT-03` | All Chapter 9 tables (Hardening Before/After & Test Scenarios) contain measured values with no `<PENDING>` left | `[ ]` | `<PENDING>` |
| `QA-FMT-04` | All draw.io diagrams exported cleanly (high resolution, readable labels, consistent styling) | `[ ]` | `<PENDING>` |

---

## 4. Team Handoff Sign-Off Tracker

| Team Member | Handoff File Received | Evidence Reviewed | Secrets Free | QA Sign-Off |
|---|---|---|---|---|
| Mahmed Shaker (`siem01` / Wazuh / QA) | Yes (Staging) | Yes (5/5 Staging) | Yes | `STAGED` |
| Mahmoud (Lab Host / Network / Integration) | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| Youssef (Ansible / Hardening) | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
| Other Team Members (Gate 4 Services) | `<PENDING>` | `<PENDING>` | `<PENDING>` | `<PENDING>` |
