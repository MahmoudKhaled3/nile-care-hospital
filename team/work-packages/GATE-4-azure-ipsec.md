# GATE-4 - Azure, IPsec and database replication

**State:** `PENDING`
**Owner:** cloud DR workstream (cloud side); Mahmoud (fw01 IPsec side)
**Runbook:** [`report/B-runbooks/B6-cloud.md`](../../report/B-runbooks/B6-cloud.md)
**Chapter:** 6
**Tracking issue:** #3
**Depends on:** GATE-3 accepted

## What this gate delivers

A live site-to-site tunnel from fw01 to `cloud-dr`, MariaDB replicating from emr01 to the cloud
replica with a measured lag, immutable backup storage proven, monitoring alerts wired, and the
residency wording agreed.

## Entry criteria

- GATE-3 accepted: emr01 is running MariaDB with binary logging enabled.
- The pfSense WAN address is known and recorded as `<HOME_PUBLIC_IP>` in the tunnel config.
- The PSK exists in the team vault only, never in a file, screenshot or chat.
- `D-04` recorded: `spaincentral` with `Standard_D2s_v4`, and only synthetic lab data leaves Egypt.

## Steps

1. Confirm the provisioned resources still match `S-05` and `S-06`: `spaincentral`,
   `Standard_D2s_v4`, `vnet-dr` `172.16.0.0/16`, `nsg-dr`, Blob `nilecarebkup561983`.
2. Start `cloud-dr`, install or confirm strongSwan, and install the tunnel configuration with the
   real WAN address and the vaulted PSK.
3. Configure the pfSense side of the tunnel: phase 1 and phase 2 to the two on-prem subnets in
   `S-08`/B6, and the IPsec interface rules that allow only cloud-dr to emr01 on TCP 3306.
4. Bring the tunnel up and record `ipsec statusall` from both ends.
5. Configure the MariaDB replica on `cloud-dr` from the emr01 binlog position, then prove it with
   `SHOW REPLICA STATUS` and a timed write on emr01 observed on the replica.
6. Prove the immutability policy: attempt to modify or delete a blob inside the retention window
   and record the refusal.
7. Confirm the Monitor alerts and the action group, and record current credit spend.
8. Deallocate `cloud-dr` at the end of the lab and record the command and the resulting state.

## Evidence required

| File | Content |
|---|---|
| `fig-6.2-vpn-tunnel-status.png` | `ipsec statusall` plus pfSense IPsec status |
| `replica-status.png` | `SHOW REPLICA STATUS\G` with `Replica_SQL_Running: Yes` |
| `replication-wire-test.png` | A row written on emr01 read back from the replica, with timestamps |
| `blob-immutability-policy.png` | Policy view plus the refused modification |
| `azure-monitor-alerts.png` | Both metric alerts and the action group |
| `team/azure-resources.txt` | Resource inventory kept current |
| budget note | Credit spend at the date of the run |

## Exit criteria

- Tunnel `INSTALLED` on both ends, with the security associations listed.
- Replica running with a measured lag, and the wire test observed within the target seconds.
- Immutability refusal recorded, and the retention period stated in the report matches the policy.
- Alerts and action group confirmed; VM deallocated at the end of the session.
- Chapter 6 wording matches `D-04`: `spaincentral`, synthetic data only, no claim of in-country
  storage while the data sits in Spain.

## Open items recorded today

- The tunnel has never been up; `ipsec statusall` is `<PENDING>`.
- MariaDB replication has never run.
- Blob immutability and Monitor are documented from the portal and CLI, but the refusal test is
  not recorded.
- §6.6 wording follows `D-04`; the production recommendation and the PDPL analysis stay in
  Deliverable D.

## Do not

- Do not put the PSK, the subscription id or any storage key in the repository, a screenshot or a
  chat message.
- Do not leave `cloud-dr` running between sessions; the student credit is finite.
