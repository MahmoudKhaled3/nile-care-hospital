# Linux, Ansible and Linux backup

The Linux side of the build is staged on a preparation laptop with 8 GB of RAM, starting with `emr01`, then `pacs01` and `portal01` as memory allows, and `lin-client` as an Ubuntu Server minimal guest built from B5. Every staged step is repeated on the project laptop before it counts as reproduced.

## Objective

Build and document the Linux service and automation side so that it can be reproduced on the project laptop. Staging runs on the preparation laptop; the integrated build runs on the project laptop.

## Memory rule

The preparation laptop has `8 GB RAM`. CPU, free disk and virtualisation support are `<PENDING>`. The full estate does not fit. Build one VM or one service phase at a time, and keep every staged result labelled `STAGED` until it is reproduced on the project laptop.

## Primary work

1. Stage Ubuntu Server `24.04.3` for the four Linux VMs: `emr01`, `pacs01`, `portal01` and `lin-client`, using the addresses and roles in A.
2. Implement B5: OpenEMR/nginx/PHP-FPM/MariaDB, Orthanc/DICOMweb, portal01, UFW/AppArmor/Fail2ban, SSSD integration after dc01 exists, Linux-side rsyslog forwarding in coordination with SIEM workstream, and Ansible.
3. In Gate 3, configure and run Ansible on the base siem01 VM handed over by SIEM workstream. Coordinate Linux-side agent installation with SIEM workstream in Gate 5 and keep the Wazuh agent playbook aligned with the SIEM workstream's settings. The SIEM workstream owns manager and alert validation.
4. Implement B8 §1/§3 Linux backup pieces: MariaDB dump, GPG/restic flow, Ansible configuration backup, and the Linux service configuration backups.
5. Own the replication source and EMR validation. The Cloud DR workstream owns the cloud replica and Mahmoud owns the firewall path. The replica initiates TCP 3306 to emr01 over IPsec.

## Ansible placement

The project files place the Ansible control node on `siem01`. WSL may be used on a laptop for shellcheck and syntax checks, but WSL is not the project control-node location. This is not rewritten as an admin-host control node without an approved design change.

## Required outputs

- `HANDOFF-Linux-Build.md`.
- B5 playbooks, inventory templates, host variables, and syntax-check output.
- `linux-build-notes.md` with exact commands, errors, fixes, package versions, and staged/reproduced status.
- Linux-side agent deployment notes and Ansible changes handed to SIEM workstream for Gate 5.
- MariaDB replication and backup commands with secrets left as `<SET-IN-VAULT>`.
- A list of differences between the staging environment and the project laptop.

## Dependencies

- The AD join waits until dc01 is healthy at Gate 2.
- Gate 3 is not claimed until `ansible all -m ping`, syntax checks, and the real playbook run are evidenced.
- Gate 4 is not claimed until the IPsec path and `SHOW REPLICA STATUS` are evidenced.
- The Linux hosts and approved agent settings go to SIEM workstream before the Gate 5 validation.

## Acceptance checks

- Every service listens on the IP and ports in A.
- Ubuntu uses UFW, AppArmor, and Fail2ban; no discarded Linux stack is introduced.
- Wazuh manager is `10.10.60.21`. Events use TCP `1514`, enrollment uses TCP `1515`, and Linux syslog uses TCP `514` for the sources listed in A.
- No real password, PSK, private key, or storage key appears in files or screenshots.
- Each error is recorded with its fix; a clean-looking handoff without command output is incomplete.

## Where this work goes

The editable inventory and playbooks, the source and version of each dependency, and the order needed to rebuild all go to Mahmoud. [The handoff template](08-HANDOFF-TEMPLATE.md) carries one row per service and per test. The SIEM workstream receives the service evidence for Chapter 5, the Linux hardening evidence for Chapter 7, and the backup and replica notes for Chapter 8. The approved synthetic data manifest in [`team/data/data-manifest.md`](data/data-manifest.md) is needed before the import, and the emr01 source details go to cloud DR workstream before the replica setup.
