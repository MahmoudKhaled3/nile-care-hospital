# GATE-3 - Linux base and Ansible

**State:** `PENDING`
**Owner:** Linux build workstream; siem01 base build handed over by SIEM workstream
**Runbook:** [`report/B-runbooks/B5-linux.md`](../../report/B-runbooks/B5-linux.md)
**Chapter:** 5
**Tracking issue:** #2
**Depends on:** GATE-2 accepted

## What this gate delivers

Four Linux hosts built and reachable, the services they exist for actually running (OpenEMR,
Orthanc with DICOMweb, the DMZ reverse proxy), the Ansible layer executing for real from the
control node on siem01, and the AD join working from a Linux host.

## Entry criteria

- GATE-2 accepted: domain, DNS, DHCP and the OU/group structure exist, and `GRP-IT-Admins` is a
  real group.
- siem01 base VM handed over by SIEM workstream and reachable at `10.10.60.21`.
- SSH keys for `opsadmin` distributed and key login verified by hand before password auth is
  disabled.
- Decisions `D-01` (DICOM TCP 4242) and `D-03` (radiology through `GRP-Radiology`) are recorded in
  [`report/DECISIONS.md`](../../report/DECISIONS.md).

## Steps

1. Build emr01, pacs01, portal01 and lin-client on the approved VMnets with the addresses in
   `S-02`, from a clean Ubuntu 24.04.3 baseline.
2. Install the Ansible control node on siem01, `ansible-galaxy collection install -r
   requirements.yml`, then `ansible all -m ping` and `--syntax-check` on every playbook.
3. Run the playbooks in order: `users.yml`, `hardening.yml`, `packages.yml`, `rsyslog.yml`.
   Record the real output, including any failed task.
4. Install and configure OpenEMR on emr01 behind nginx with TLS (B5 §2).
5. Install Orthanc with DICOMweb on pacs01, set the AE title allowlist, and run C-ECHO, C-FIND and
   C-STORE from lin-client on TCP 4242 (`D-01`).
6. Configure portal01 as the DMZ reverse proxy per B5 §4: serve `/portal/` only, block `/interface`
   and `/adminer` (`D-02`).
7. Join emr01 to `nilecare.local` with SSSD, restrict login to `GRP-IT-Admins`, and prove a domain
   user login with `sudo -v`.
8. Configure the radiology Samba share per B5 §6 with `valid users = @GRP-Radiology`, after the
   domain join (`D-03`).
9. Run Lynis before and after hardening on every host and record both indices.

## Evidence required

| File | Content |
|---|---|
| `ansible-playbooks-run.png` | Play recap per playbook, no `failed=1` |
| `ansible-<name>.log` | Saved run output |
| `fig-5.1-openemr-login-https.png` | OpenEMR login page over HTTPS |
| `orthanc-web-https.png`, `orthanc-aet-config.png` | Orthanc UI and AE configuration |
| `fig-5.2-domain-user-login-linux.png` | Domain login plus `realm list` output |
| `lynis-before.txt`, `lynis-after.txt` | Hardening comparison per host |
| DICOM output | `echoscu`, `findscu`, `storescu` transcripts from lin-client |

## Exit criteria

- `ansible all -m ping` returns pong from every managed host, and every playbook has run for real
  with no failed task.
- OpenEMR reachable over HTTPS; Orthanc DICOMweb answering; portal proxy passing only the intended
  path.
- Domain login works on emr01 and is restricted to the IT admin group.
- Lynis index after hardening recorded for each host, with the delta shown.
- Raw command outputs and versions saved, so nothing stays `<PENDING>` in the evidence index.

## Open items recorded today

- Staging was built on a staging network, so nothing is `REPRODUCED` on the final lab yet.
- Ansible has never run: only YAML parsing was checked.
- `lin-client` has no fixed address until its VLAN is chosen for the run.
- `D-01`, `D-02` and `D-03` are decided and applied in B5; the Samba share still waits on the
  domain join and the AD group.

## Do not

- Do not run `hardening.yml` before key login is proven, and do not run it on siem01, which is
  the SIEM workstream's host.
- Do not enable the Samba share before `D-03` is recorded.
