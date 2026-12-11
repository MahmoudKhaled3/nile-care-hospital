# HANDOFF-Iprahim-Said — Progress Update

**Date:** 2026-12-09 (English alignment update: 2026-12-11)  
**Branch:** `work/iprahim-handoff-english-status-update`  
**Project:** Nile Care Hospital  
**Merged PRs:** PR #6 (`work/iprahim-azure-preflight`, `59124a7`), PR #7 (`work/iprahim-azure-resources`, `5b5ca4c`), and PR #13 (`work/iprahim-progress-update-2026-12-09`). Mahmoud approved `spaincentral` + `Standard_D2s_v4` for testing on `2026-12-10` with `cloud-dr` kept `VM deallocated` outside test windows.

---

## 1. Completed Cloud Infrastructure (`DONE` / `MEASURED` via CLI)

| Item | State | Observed / configured details | Repository reference |
|---|---|---|---|
| `Azure for Students` & pre-flight | `DONE` | `$100` credit active; `uaenorth` and `swedencentral` restrictions documented (`NotAvailableForSubscription` and `sys.regionrestriction`); `spaincentral` + `Standard_D2s_v4` approved for testing | `team/azure-preflight.md` |
| Resource group, VNet, and NSG | `DONE` | `nilecare-dr` in `spaincentral`, `vnet-dr` (`172.16.0.0/16`), `snet-dr` (`172.16.10.0/24`), `nsg-dr` (`AllowSSH-viaVPN` `10.10.60.0/24` TCP `22`, `AllowIPsec` UDP `500/4500`, `DenyAll`) | `team/azure-resources.txt` |
| `cloud-dr` base VM & staged services | `DONE` (base) | Ubuntu 24.04 LTS, Public IP `158.158.106.107`, Private IP `172.16.10.10`, 30 GB OS disk, 2 GB `/swapfile`; `strongSwan 5.9.13`, `MariaDB 10.11.14` (`active`, `openemr` DB, `60-replica.cnf`), and `restic 0.16.4` staged with `<HOME_PUBLIC_IP>` and `<SET-IN-VAULT>` | `team/azure-resources.txt`, `team/strongswan-cloud.conf` |
| Immutable Blob backup storage | `DONE` | `nilecarebkup561983` (`Standard_LRS`, HTTPS, `TLS1_2`, versioning enabled) + `backups` container with 365-day `Unlocked` immutability policy + 30-day `backups/scratch` lifecycle | `team/azure-blob-evidence.md` |
| Monitor alerts, budget & deallocation | `DONE` | `ag-email`, alerts `cloud-dr-cpu` (`>85%`) and `blob-capacity` (`>4 GB`), `nilecare-budget` (`$10.0/month`, `$2.59` MTD spend as of `2026-12-09`), and `cloud-dr` confirmed `VM deallocated` | `team/azure-monitor-evidence.md` |

---

## 2. Remaining Work & Team Dependencies (`Gate 4 / 5 / 6`)

| Remaining item | Gate | Waiting on | What is needed to proceed |
|---|---|---|---|
| 1. Live **IPsec VPN** peering (`fw01` <-> `cloud-dr`) | Gate 4 | **Mahmoud** | Non-secret `cloud-dr` config sent (`158.158.106.107`, IKEv2 AES-256/SHA-256/DH14); awaiting Mahmoud's home WAN Public IP (with UDP `500/4500` forwarding if required), shared PSK via vault, and agreed time window to boot `cloud-dr` |
| 2. Live **MariaDB Replica** (`emr01` -> `cloud-dr`) | Gate 4 | **Youssef** (+ **Mahmoud**) | After Gate 3 and `emr01` build (with **Salh**'s synthetic data), Youssef creates `repl` user and provides `SHOW BINARY LOG STATUS` `File` / `Position` + UFW rule for `172.16.10.10:3306` |
| 3. **`restic`** initialization, backup/restore & WORM lock | Gate 6 | **Youssef** + **Mahmoud** | Run `B8` backup jobs from `emr01`/`dc02`/`pacs01` using vault `RESTIC_PASSWORD`, validate restore, then lock 365-day immutability |
| 4. **Wazuh Agent** enrollment (`cloud-dr` -> `siem01`) | Gate 5 | **Shaker** + **Youssef** | Receive `siem01` manager details after Gate 3 and enroll `cloud-dr` over the IPsec tunnel |
| 5. Controlled local Portal screenshots & live test captures | Gate 4 / 6 | **Iprahim** + **Shaker** | `<PENDING>`: `azure-student-credit.png`, `azure-monitor-alerts.png`, `blob-immutability-policy.png`, plus `fig-6.2-vpn-tunnel-status.png` and `replica-status.png` during Gate 4 |

---

## Cost & Power Control Note

- `cloud-dr` remains **`VM deallocated`** (`$0.00/hr` compute) and will only be powered on during coordinated **Gate 4 / 5 / 6** test windows and the final demo rehearsal.
