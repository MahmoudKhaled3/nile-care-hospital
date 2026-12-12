# Ansible for the Linux hosts

Control node: `siem01`, directory `/opt/nilecare` (per A and B5 section 7). WSL or a laptop VM is for syntax checks only.

Status: **drafted, not executed**. Only YAML parsing was checked. `ansible-playbook --syntax-check`, `ansible all -m ping` and real runs are `NOT RUN` until siem01 is handed over by SIEM workstream (Gate 3).

## Order

1. On siem01: `ansible-galaxy collection install -r requirements.yml`
2. Create `opsadmin` and push the SSH key on each target (B5 section 7 Linux prep), then `ansible all -m ping`
3. `ansible-playbook playbooks/users.yml` (verify key login first)
4. `ansible-playbook playbooks/hardening.yml`
5. `ansible-playbook playbooks/packages.yml`
6. `ansible-playbook playbooks/rsyslog.yml`
7. Gate 5 only: `ansible-playbook playbooks/wazuh-agent.yml`

Syntax check each: `ansible-playbook playbooks/<name>.yml --syntax-check`.

## Changes from the B5 drafts (for Mahmoud's review)

- `users.yml`: password-auth-off written to its own drop-in file instead of editing `sshd_config`.
- `hardening.yml`: SSH rule is added before default deny and enable. The nginx jail uses a `has_nginx` host variable (the old `'nginx' in group_names` check could never be true). Scoped extra rules (replication 3306 from 172.16.10.10) come from `ufw_extra_rules`.
- `packages.yml`: unchanged in logic.
- `wazuh-agent.yml`: uses a `signed-by` keyring, replaces the address with `replace`, inserts `localfile` blocks before `</ossec_config>`, and supports pinning the agent version.
- Added `rsyslog.yml` for B5 section 8.
- Review fixes (2026-12-10): `hardening.yml` and `packages.yml` now exclude `siem01` (the SIEM workstream's host); AppArmor uses `aa-status --enabled` instead of a silent `|| true` and `apparmor-utils` is installed; `wazuh-agent.yml` is pinned to `4.9.2-1` to match the manager (confirm the exact revision with `apt-cache madison wazuh-agent`). The placeholder `host_vars/siem01.yml` was removed.

## Open items

- pacs01 DICOM port is decided: TCP 4242 (`D-01`), with the SMB rules enabled in `host_vars/pacs01.yml`.
- `ntp_source` for lin-client at VLAN 60 is an assumption: confirm against A.
- `lin-client` address in `inventory.ini` stays `<PENDING-per-rehoming>`: set it for the active VLAN before running the full inventory.
- Windows hosts are not in this inventory (Mahmoud owns them).
