# Mahmoud - Lead Integration, VMware, Windows, and Final Lab

هتشتغل مباشرة على لابك. اللاب i7 جيل تاسع و16 GB RAM حسب مواصفاتك. سجّل المساحة الفاضية وحالة virtualization ومسار المشروع عليه، وبعدها امسك الـgates بالترتيب الموجود في [دليل الدمج](07-INTEGRATION-PLAYBOOK.md).

## Mission

Own the final working environment on your laptop and connect every member's output into one reproducible project. You are the technical sign-off owner, not the only person who writes every file.

## Implementation progress recorded on 2026-12-09

The current execution state is maintained in [HANDOFF-Mahmoud-Progress-2026-12-09.md](HANDOFF-Mahmoud-Progress-2026-12-09.md) and [WINDOWS-AD-PROGRESS-2026-12-09.md](WINDOWS-AD-PROGRESS-2026-12-09.md).

- **fw01:** pfSense CE 2.9.2-RELEASE reported installed; eight interface gateways, MGMT WebGUI, DNS Resolver/overrides, DHCP Relay and initial aliases/rules configured. Firewall functional checks and final-laptop VMnet evidence remain open.
- **DC01/DC02:** domain `nilecare.local`; DC01 `10.10.70.11` is PDC/FSMO holder; DC02 `10.10.70.12` is additional DNS/GC DC. AD replication showed 0 failures across five naming contexts. DHCP failover is configured and Normal; Clinical lease observed.
- **Directory/policy:** OU/group/user inventory and 11 GPOs created. Security-Baseline was linked to Domain Controllers OU. AppLocker is AuditOnly; do not describe it as enforced yet.
- **File services:** HR/IT FSRM 5 GB quotas and executable file screens configured. DFSR Department Data is State 4 on both DCs, but SMB share path/content/ACL parity remains unresolved. DC01 HR/IT NTFS roots showed Everyone FullControl and legacy SID entries; DC02 HR/Profiles/users-data shares point to missing E: paths.
- **Backup:** Windows Server Backup installed; new DC01 F: disk prepared; System State run started. Completion, off-host archive copy and restore are pending.

The domain password policy was temporarily relaxed by command (minimum length 1, complexity disabled, history 0); verify and restore the approved design baseline before security acceptance. Gate 1 and Gate 2 remain PARTIAL.

## Primary work

1. Gate 1: verify the remaining VMnets read-only, correct the fw01 VM to the approved target, install pfSense through B0 §3 or the documented fallback, assign interfaces in NIC order, and record exact pfSense version.
2. Gate 2: build dc01 on `10.10.70.11`, DNS, DHCP scopes/relay, OUs, users, groups, GPOs, and the early/domain AppLocker evidence.
3. Windows backup work: dc02 integration, System State path, FSRM coordination, and the Windows side of B8.
4. Gate 4: configure the pfSense side of IPsec and the approved firewall direction `cloud-dr -> emr01 TCP 3306`.
5. Final Gate 6: coordinate restore and rehearse the defense on the same laptop.
6. Merge all reviewed handoffs, resolve conflicts against A, and sign the final technical checklist.

Your four VMs are `fw01`, `dc01`, `dc02` and `win-client`. The SIEM workstream owns `siem01` and Wazuh. In Gate 5, connect that setup on your laptop, coordinate Windows agent checks and pfSense/Suricata forwarding, and sign off with the actual evidence. For the defense, switch between the groups listed in the [demo schedule](07-INTEGRATION-PLAYBOOK.md#5-demo-power-schedule).

## Exact source sections

- `B0-prep-pfsense.md` §§1-8.
- `B4-windows.md` §§1-9.
- `B6-cloud.md` pfSense/IPsec side.
- `B8-backup-dr.md` §§2-5.
- `C-test-plan.md` scenarios 1, 2, 7, and the final orchestration of 3, 6, 8, and 9.

## Required outputs

- `HANDOFF-Mahmoud.md`.
- fw01 `.vmx` and settings evidence, with the final approved folder and RAM.
- `fw01-interface-assignments.png`, `fw-default-deny-log.png`, and gate log entries.
- dc01/dc02 command outputs, GPO/AppLocker evidence, and Windows backup evidence.
- pfSense version, interface map, firewall export, and IPsec status evidence.
- Final `INTEGRATION-STATUS.md` listing every member's status and unresolved issue.

## Acceptance checks

- fw01 has `1 GB`, `16 GB` disk, BIOS, and eight NICs: VMnet8, VMnet10, VMnet12, VMnet13, VMnet14, VMnet15, VMnet16, VMnet17.
- Gate 1 is not marked PASS until its B0 §8 checks are actually evidenced.
- dc01 `dcdiag`, DNS, DHCP relay, and GPO output are captured.
- No Windows result is called passed without a screenshot or command output.
- Every technical merge is checked against A before SIEM workstream updates the report.

## Stop conditions

Stop and report if a member proposes a different IP/port/VM size, if a VMnet cannot be reproduced, if a secret appears in a handoff, or if a test result has no evidence.

## Handoff format

Use [the handoff template](08-HANDOFF-TEMPLATE.md). Add a row for Gate 1, dc01/Windows validation, dc02 and shares, pfSense IPsec, and Windows/pfSense backup. Include the final laptop capacity, VM settings, evidence and the outstanding checks for each gate. The SIEM workstream reviews the evidence paths. You own the final lab and its release.

## Where your work goes

Ch. 3 receives the approved network and firewall implementation. Ch. 4 receives the Windows build and its validation. Ch. 6 receives your VPN-side values, and Ch. 8 receives your backup and recovery evidence. Give SIEM workstream the approved facts plus filenames. Use your integration status file to track which revision of each of the other four handoffs is on your laptop and which checks were repeated.
