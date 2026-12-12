# GATE-5 - Wazuh and integrated monitoring

**State:** `PENDING`
**Owner:** Mahmed Shaker; Linux agents with Youssef, pfSense forwarding with Mahmoud
**Runbook:** [`report/B-runbooks/B7-security.md`](../../report/B-runbooks/B7-security.md) and
[`team/Shaker-siem/docs/Gate5-Gate6-Runbook.md`](../Shaker-siem/docs/Gate5-Gate6-Runbook.md)
**Chapter:** 7
**Tracking issue:** #5
**Depends on:** GATE-3 and GATE-4 accepted

## What this gate delivers

siem01 running on the real network at `10.10.60.21`, every agent enrolled and active, syslog
arriving from the firewall and from the Linux servers, and one real alert raised by real activity
rather than by `wazuh-logtest`.

## Entry criteria

- GATE-3 accepted: Linux hosts hardened and reachable, Ansible proven.
- GATE-4 accepted: tunnel up, so the cloud agent path exists.
- siem01 moved or rebuilt on VMnet16 with the static address, gateway `10.10.60.1` and the DCs as
  DNS.
- The decoder and rule files that ship in `team/Shaker-siem/wazuh-config/` match what runs on
  siem01. This is currently not the case and must be resolved before any rule claim is repeated.

## Steps

1. Move siem01 to VMnet16, set the static address, and confirm reachability from MGMT.
2. Confirm the manager, indexer and dashboard versions, and record them.
3. Add the two syslog listeners: UDP 514 for pfSense and Suricata, TCP 514 for the Linux servers
   only. Guest is not a permitted source.
4. Install and pin the agent version that matches the manager, enroll the Linux servers into
   `linux-servers`, the Windows client into `windows-clients`, and confirm each one active.
5. Configure pfSense remote logging to `10.10.60.21:514/UDP` and prove receipt, not just the rule.
6. Raise a real VIP record access on emr01 and confirm rule 100100 in the dashboard.
7. Run scenario 5 (SSH protection) and confirm the Fail2ban ban reaches Wazuh.
8. Confirm Suricata alerts forwarded from fw01 appear in Wazuh.
9. Run Lynis on siem01 after hardening and record the index.

## Evidence required

| File | Content |
|---|---|
| `fig-7.2-wazuh-dashboard.png` | Dashboard with every enrolled agent active |
| `wazuh-vip-alert.png` | The live rule 100100 alert, with host and time |
| `agent_control -l` output | Agent list with status |
| syslog receipt | Firewall log line received, or a packet capture |
| `siem01-lynis-after.png` | Post-hardening index |
| `wazuh-config-backup.png` | Gate 6 item, but produced from this state |

## Exit criteria

- Every agent active in the dashboard, and the agent list saved.
- Syslog received from pfSense and from each Linux server, with the source addresses allowed by
  the rule set.
- One live rule 100100 alert from real access, plus the scenario 5 ban alert.
- Suricata alerts visible in Wazuh.
- The committed decoder and rule files are the ones that produced the evidence, with matching
  field names, descriptions and levels.

## Open items recorded today

- No agent has ever enrolled; the staging dashboard shows no agents.
- The committed decoder and rule files disagree with the staging `wazuh-logtest` screenshot on the
  decoded field name, the rule 100100 description and its groups, and rule levels differ between
  Chapter 9 and the rule file. This must be reconciled, not papered over.
- siem01 is still on NAT, not VMnet16.
- pfSense syslog delivery has never been verified; the ping to `10.10.60.21` returned 0/4.

## Do not

- Do not change rule levels or decoder content in this package without recording which source is
  authoritative first.
- Do not present `wazuh-logtest` output as a live detection.
