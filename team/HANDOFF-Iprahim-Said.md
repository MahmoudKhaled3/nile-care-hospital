# Nile Care - Team Member Handoff (`Iprahim Said`)

| Field | Value |
|---|---|
| Owner and brief | Iprahim Said — `team/03-Iprahim-Said.md` (Azure Disaster Recovery and Cloud Security / B6) |
| Handoff date and branch / PRs | 2026-12-11 — `work/iprahim-handoff-english-status-update` (following merged PR #6, PR #7, and PR #13) |
| Environment used | Windows + Azure CLI `2.93.0` + `Azure for Students` (`$100` credit) — `spaincentral` (`Standard_D2s_v4`) |
| Time remaining | `<PENDING>` (depends on Gate 4/5/6 live peering schedule with Mahmoud, Youssef, and Shaker) |

## Work Package Checklist

| Required item | State | Expected outcome | Actual observation | Deliverable / evidence path | Remaining / owner |
|---|---|---|---|---|---|
| 1. B6 §1 Pre-flight | `DONE` | Verify Azure for Students subscription, allowed region, SKU, quota, Public IP, and cost estimate before provisioning | `$100` student credit active; `uaenorth` and `swedencentral` constraints documented (`NotAvailableForSubscription` and `sys.regionrestriction` policy). `spaincentral` + `Standard_D2s_v4` approved for testing by Mahmoud. | `team/azure-preflight.md` | Portal `$100` credit balance screenshot `<PENDING>` in controlled local evidence folder (Iprahim) |
| 2. `nilecare-dr`, `vnet-dr`, `snet-dr`, `nsg-dr`, `cloud-dr` | `DONE` | Create `vnet-dr` (`172.16.0.0/16`), `snet-dr` (`172.16.10.0/24`), `nsg-dr` (SSH via `10.10.60.0/24` only + UDP `500/4500` + `DenyAll`), and `cloud-dr` (`172.16.10.10`) | Provisioned in `spaincentral`: Ubuntu 24.04 LTS, `Standard_D2s_v4`, static Standard Public IP `158.158.106.107`, Private IP `172.16.10.10`, 30 GB OS disk, `opsadmin` SSH key auth, and 2 GB `/swapfile`. | `team/azure-resources.txt` | None for base build; VM kept `VM deallocated` until Gate 4 test |
| 3. strongSwan, MariaDB replica prereqs, restic, and Blob immutability | `PARTIAL` | Stage services on `cloud-dr` and provision immutable Blob container (365-day WORM + versioning) | Installed `strongSwan 5.9.13`, `MariaDB 10.11.14` (`active`, `openemr` DB, `60-replica.cnf`), and `restic 0.16.4` with `<HOME_PUBLIC_IP>` and `<SET-IN-VAULT>` placeholders. Created `nilecarebkup561983` (`Standard_LRS`, HTTPS, `TLS1_2`, versioning, `backups` container with 365-day `Unlocked` immutability + 30-day `scratch` lifecycle). | `team/strongswan-cloud.conf`, `team/azure-blob-evidence.md`, `<PENDING>` (live tunnel, replica, and `blob-immutability-policy.png`) | Portal `blob-immutability-policy.png` `<PENDING>` (Iprahim); live IPsec peering with Mahmoud (`fw01` WAN IP + UDP `500/4500` + vault PSK); `CHANGE REPLICATION SOURCE` + `restic init` with Youssef (`emr01`) in Gate 4/6 |
| 4. Azure Monitor, Budget, and Deallocation | `DONE` | Configure metric alerts, `$10/month` budget, and deallocate VM when idle | Created `ag-email`, alerts `cloud-dr-cpu` (`>85%`) and `blob-capacity` (`>4 GB`), and `nilecare-budget` (`$10.0/month`, `$2.59` MTD spend as of `2026-12-09`). Confirmed `cloud-dr` is `VM deallocated`. | `team/azure-monitor-evidence.md` | Portal budget and alerts screenshots (`azure-monitor-alerts.png`) `<PENDING>` in controlled local evidence folder (Iprahim) |
| 5. Gate 4 (IPsec + MariaDB wire test) and Gate 5 (Wazuh agent) | `PENDING` | Verify live IPsec tunnel (`INSTALLED`), MariaDB replication (`Seconds_Behind_Source`), and Wazuh agent on `cloud-dr` | `<PENDING>` — awaiting Mahmoud's home WAN IP / vault PSK and Gate 3 completion (`emr01`, `siem01`). | `<PENDING>` (`fig-6.2-vpn-tunnel-status.png`, `replica-status.png`) | Mahmoud (`fw01`), Youssef (`emr01`), Shaker (`siem01`), and Iprahim (`cloud-dr`) |

## Controlled Local Evidence Checklist (Outside GitHub)

| Evidence item | Target filename | Status |
|---|---|---|
| Azure for Students `$100` credit screenshot | `azure-student-credit.png` | `<PENDING>` |
| Azure Portal `$10` budget & Monitor alerts screenshot | `azure-monitor-alerts.png` | `<PENDING>` |
| Azure Portal Blob 365-day immutability screenshot | `blob-immutability-policy.png` | `<PENDING>` |
| Site-to-site VPN tunnel status (both ends) | `fig-6.2-vpn-tunnel-status.png` | `<PENDING>` |
| MariaDB `SHOW REPLICA STATUS\G` (`Yes` / `0` lag) | `replica-status.png` | `<PENDING>` |

## Reproduction Steps and Design Deviations

1. Verified subscription and registered `Microsoft.Compute`, `Microsoft.Network`, and `Microsoft.Storage` via Azure CLI `2.93.0`.
2. Provisioned `nilecare-dr`, `vnet-dr` (`172.16.0.0/16`), `snet-dr` (`172.16.10.0/24`), `nsg-dr`, and `cloud-dr` (`Standard_D2s_v4`, `172.16.10.10`, Public IP `158.158.106.107`).
3. Staged `/swapfile`, `/etc/ipsec.conf`, `/etc/ipsec.secrets` (`chmod 600`, `<SET-IN-VAULT>`), and `/etc/mysql/mariadb.conf.d/60-replica.cnf` via Azure Run Command with zero public SSH exposure.
4. Created `nilecarebkup561983` with `--enable-alw true`, versioning, `backups` container, 365-day `Unlocked` immutability policy, and `DefaultManagementPolicy`.
5. Created `ag-email`, `cloud-dr-cpu`, `blob-capacity`, and `nilecare-budget` (`$10/month`), then ran `az vm deallocate -g nilecare-dr -n cloud-dr`.

**Approved deviations from `report/A-design-package.md` / `report/B-runbooks/B6-cloud.md`:**
- **Region:** `spaincentral` instead of `uaenorth` (all `Standard_B*` SKUs restricted with `NotAvailableForSubscription` in `uaenorth`; `swedencentral` blocked by subscription `sys.regionrestriction` policy).
- **VM SKU:** `Standard_D2s_v4` (2 vCPU, 8 GB RAM, `$0.107/hr` while running) instead of `Standard_B1s` / `Standard_B2ats_v2`; approved for testing by Mahmoud on `2026-12-10` with VM kept `VM deallocated` outside test windows.

## Integration Handoff

| Question | Answer |
|---|---|
| Who receives this and what do they start with? | **Mahmoud:** Use non-secret `cloud-dr` Public IP `158.158.106.107` and Phase 1/2 parameters from `team/strongswan-cloud.conf` on `fw01`; provide home WAN IP (with UDP `500/4500`) and vault PSK when scheduling Gate 4 test. **Youssef:** Use `172.16.10.10` as MariaDB replica host after `emr01` binary log setup. **Shaker:** Reference `spaincentral`, `Standard_D2s_v4`, and `nilecarebkup561983` in Chapters 6/8 and PDPL synthetic-data note. |
| Which gates, chapters, or figures are affected? | Gate 4, Gate 5, Gate 6; Chapters 6 and 8; Figures 6.1 and 6.2; Deliverable D (PDPL synthetic-data note). |
| Where is the rollback / previous state if an update fails? | `PR #6` (`59124a7`), `PR #7` (`5b5ca4c`), and `PR #13` merged in `main`; `cloud-dr` is `VM deallocated` and no live tunnel/replica changes have been activated yet. |
| Shaker: were evidence items opened and matched against requirements? | `<PENDING>` |
| Mahmoud: do deliverables align with the design and test environment? | `<PENDING>` (deviation to `spaincentral` + `Standard_D2s_v4` approved for testing; live Gate 4 peering `<PENDING>`) |
| Decision and date | `<PENDING>` |
