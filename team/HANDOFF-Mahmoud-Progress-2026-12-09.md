# HANDOFF-Mahmoud — Progress Update

**Date:** 2026-12-09  
**Branch:** work/mahmoud-progress-handoff-2026-12-09  
**Project:** Nile Care Hospital  
**Status convention:** Reported work is distinguished from work verified by final-lab evidence. This handoff records only the progress described by Mahmoud; it does not replace the required screenshots, command outputs, or final-laptop revalidation.

## Progress reported by Mahmoud

| Work package | Reported status | Evidence / acceptance status |
|---|---|---|
| VMware lab networks for WAN, VLANs 10/20/30/40/50/60/70 | Configured | Recheck on Mahmoud's final laptop; attach Virtual Network Editor screenshots |
| fw01 / pfSense installation | Installed; version reported as pfSense 2.9.2-RELEASE | Capture installed version and VM settings on final laptop |
| fw01 interfaces and gateway addresses | Eight adapters assigned; VLAN gateway addresses configured; WebGUI reachable from MGMT | Attach interface map and test evidence |
| Firewall aliases and interface rules | Initial aliases/rules created | Ordering, source/destination, logging and functional tests remain to be reviewed |
| dc01 | VM created; name, address 10.10.70.11/24, gateway and domain DNS suffix configured; AD DS/DNS/DHCP roles installed; DNS forwarders set; DHCP authorization reported | Capture current role/domain health, dcdiag, DNS resolution and DHCP output |
| dc02 | VM created | Promotion, DNS, replication, shares and backup remain unverified |
| DHCP scopes | Clinical, Admin and Guest scopes created; old 192.168.1.0 scope disabled | Test relay/leases and attach evidence |
| pfSense DNS Resolver | Enabled; host overrides added for emr01, pacs01 and portal01 | Confirm domain override and DNS resolution from intended clients |

## Remaining work owned by Mahmoud

### Gate 1 — validate network and pfSense

1. Reconcile VMnet8 and VMnet10/12/13/14/15/16/17 on the final laptop with Deliverable A.
2. Confirm fw01 target settings: 1 GB RAM, 16 GB disk, BIOS, eight NICs in the approved order.
3. Review each firewall rule and alias against A. Specifically inspect Clinical rule order, Medical default-deny source and PACS01 syslog source, MGMT default-deny behavior while retaining Anti-Lockout, Guest DNS/NTP behavior, and logging on deny rules.
4. Verify whether the designed WAN TCP 443 forward to 10.10.40.10:443 is required and correctly restricted; do not claim it works without a test.
5. Confirm DHCP relay for Clinical/Admin/Guest and collect actual leases.
6. Test Guest internet access and a logged deny to the Servers VLAN. Save screenshots and logs.
7. Record pfSense version, interface assignments, redacted configuration export, and gate status.

### Gate 2 — finish Windows

1. Check the current dc01 domain/forest state; complete the domain promotion if not already done.
2. Complete DNS zones and validate local and external resolution.
3. Verify the three DHCP scopes, relay, reservations and actual leases. Add 10.10.70.12 as DNS only after dc02 is promoted and verified as a DNS server.
4. Finish OUs, groups and synthetic test users; document and resolve the reported ADIdentityNotFoundException.
5. Configure and verify the approved GPOs, including security baseline, lock screen, removable storage, drive mapping, Windows Firewall, RDP/RPC restrictions and staged update deferral.
6. Promote existing dc02 as a secondary domain controller; verify with repadmin and dcdiag.
7. Configure file shares, SMB/NTFS permissions and FSRM on dc02. Use only the harmless empty-file screening test described in B4.
8. Build/join win-client (Windows 11 Education), confirm its real MAC reservation, and verify domain login/GPO/AppLocker enforcement. Audit-mode evidence is not enforcement evidence.
9. Configure Windows System State backup and perform the agreed restore validation.

### Integration after team dependencies are ready

- Configure the pfSense side of IPsec with Iprahim and Youssef using approved endpoint/selectors. Never put a PSK or private key in GitHub or chat.
- Permit only the approved cloud-dr-to-emr01 TCP 3306 direction and verify the replication wire test with the service owners.
- Coordinate Windows and pfSense/Suricata agent and event checks with Shaker during Gate 5.
- Complete Gate 6 and final-lab rehearsal with the relevant owners. Keep concurrent VM RAM at or below 10.5 GB.
- Create the final integration status and technical sign-off only after actual evidence is reviewed.

## Evidence checklist

| Evidence | Status |
|---|---|
| VMware VMnet screenshots from final laptop | PENDING |
| fw01 VM settings and interface assignment screenshot | PENDING |
| pfSense version and redacted configuration export | PENDING |
| DHCP relay, leases, Guest allowed/denied test logs | PENDING |
| dcdiag and DNS validation output | PENDING |
| OUs/groups/users and GPO/gpresult evidence | PENDING |
| AppLocker enforced block evidence from Windows 11 Education | PENDING |
| dc02 replication, shares, FSRM evidence | PENDING |
| Windows System State backup and restore evidence | PENDING |
| pfSense IPsec status and cloud-to-EMR TCP 3306 test | PENDING |
| Final-laptop integration status and gate log | PENDING |

## Safety and reporting

- Never include passwords, PSKs, private keys, storage keys, or real patient data in this repository.
- Staging work remains STAGED until reproduced on Mahmoud's final laptop.
- Use DONE/PASS only when the required command output or screenshot exists and has been reviewed.
- Preserve unresolved issues and measured fields as PENDING; do not invent results.
