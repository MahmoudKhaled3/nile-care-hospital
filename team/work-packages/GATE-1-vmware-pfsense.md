# GATE-1 - VMware networks and fw01

**State:** `PARTIAL`
**Owner:** Mahmoud (lead integration)
**Runbook:** [`report/B-runbooks/B0-prep-pfsense.md`](../../report/B-runbooks/B0-prep-pfsense.md)
**Chapter:** 3
**Tracking issue:** #1

## What this gate delivers

The hypervisor network model and the perimeter firewall exist, are addressed as designed, and
enforce the firewall matrix: Guest cannot reach internal systems and the deny is logged, while the
permitted paths work.

## Entry criteria

- Host recorded: CPU model, usable RAM, free space, virtualization support. The design is sized
  against a 15.9 GB reference host; the final laptop is reported as a 9th-gen i7 with 16 GB.
- ISO media verified by SHA-256 (Ubuntu 24.04.3, Netgate Installer v1.2).
- `E:\NileCare\evidence\` exists and is writable.

## Steps

1. Create and verify VMnet10, 12, 13, 14, 15, 16 and 17, plus VMnet8 for WAN, per B0 §1. VMnet11
   stays spare; nothing above VMnet19 is used.
2. Build fw01 to the approved shape: 1 GB RAM, 16 GB disk, BIOS, eight NICs in the documented
   order.
3. Install pfSense CE through the Netgate Installer, then record the exact version at install.
4. Assign the eight interfaces and gateways per B0 §3: WAN on VMnet8, CLINICAL `10.10.10.1/24`,
   ADMIN `10.10.20.1/24`, MEDICAL `10.10.30.1/24`, DMZ `10.10.40.1/24`, GUEST `10.10.50.1/24`,
   MGMT `10.10.60.1/24`, SERVERS `10.10.70.1/24`.
5. Configure the DNS Resolver with upstream forwarders, the `nilecare.local` override to DC01 and
   host overrides for emr01, pacs01 and portal01.
6. Configure DHCP relay for CLINICAL, ADMIN and GUEST to DC01 and DC02 (B4 §3).
7. Create the aliases and the per-interface rule set exactly as written in B0 §5, including the
   logged default deny on every interface and the Guest block row.
8. Enable remote syslog to `10.10.60.21:514/UDP`. Delivery cannot be verified before GATE-5.
9. Install Suricata in IDS-only mode on WAN, CLINICAL, DMZ, SERVERS, MEDICAL and GUEST; load ET
   Open; enable EVE JSON and alert-to-system-log.
10. Run the functional checks: MGMT WebGUI, Guest internet egress, Guest to internal deny in the
    firewall log, WAN NAT/443 only if the portal internet test is in scope.

## Evidence required

| File | Content |
|---|---|
| `network-editor-vmnets.png` | Virtual Network Editor showing every VMnet and its subnet |
| `fw01-interface-assignments.png` | pfSense interface and gateway assignment |
| `fw01-version.png` | Dashboard version string |
| `fig-7.1-firewall-rules-per-interface.png` | Rules screen per interface |
| `fw-default-deny-log.png` | Logged deny, including the Guest to internal test |
| `suricata-alerts.png` | IDS interface status, ET Open update result, alert sample |
| gate log entry | Date, version, what was tested, result |

## Exit criteria

- All seven VMnets evidenced, not just VMnet10 and VMnet16.
- pfSense version recorded and interfaces match S-02.
- MGMT WebGUI reachable, Guest egress works, Guest to Servers deny appears in the log.
- Rule review completed against B0 §5 by someone other than the owner.
- No secret appears in any screenshot.

## Open items recorded today

- VMnet12/13/14/15/17 have no final-laptop evidence yet.
- Firewall functional tests, rule ordering and logging are not fully evidenced.
- Syslog delivery to siem01 is blocked until SIEM01 exists at `10.10.60.21` (GATE-5).
- AppLocker and GPO work belongs to GATE-2, not here.

## Do not

- Do not mark Gate 1 passed because the firewall answers on HTTPS.
- Do not change the rule set without updating B0 §5 and the diagram in the same Pull Request.
