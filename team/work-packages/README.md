# Work packages - one per gate

The project is finished when the services work together, the tests prove it, and the report says
what actually happened. These six work packages are the structure for that, in order. A gate
starts only when the previous gate is accepted, and no gate is marked passed on activity alone.

| Gate | Work package | Owner | Depends on | State today |
|---|---|---|---|---|
| 1 | [GATE-1 VMware networks and fw01](GATE-1-vmware-pfsense.md) | Mahmoud | none | `PARTIAL` |
| 2 | [GATE-2 Windows and AD](GATE-2-windows-ad.md) | Mahmoud | GATE-1 accepted | `PARTIAL` |
| 3 | [GATE-3 Linux base and Ansible](GATE-3-linux-ansible.md) | Youssef Al-Sayed (siem01 base from Shaker) | GATE-2 accepted | `PENDING` |
| 4 | [GATE-4 Azure, IPsec and replication](GATE-4-azure-ipsec.md) | Iprahim Said (fw01 side: Mahmoud) | GATE-3 accepted | `PENDING` |
| 5 | [GATE-5 Wazuh and integrated monitoring](GATE-5-wazuh-monitoring.md) | Mahmed Shaker (agents: Youssef, pfSense forwarding: Mahmoud) | GATE-3 and GATE-4 accepted | `PENDING` |
| 6 | [GATE-6 Backup, restore and release](GATE-6-backup-release.md) | Mahmoud with all owners | GATE-5 accepted | `PENDING` |

## How a work package is used

1. The owner works only inside the package that is currently open.
2. The package's entry criteria are checked and written down before any step runs. If an entry
   criterion is missing, the gate is `BLOCKED`, not started.
3. Each step is executed from the runbook section named in the package. Results are recorded as
   observed, with `<PENDING>` left in place until the observation exists.
4. The evidence listed in the package is saved to `E:\NileCare\evidence\`, summarised in
   [`../EVIDENCE-INDEX.md`](../EVIDENCE-INDEX.md), and referenced by filename in the Pull Request.
5. Exit criteria are checked by someone other than the owner. Only then does the package move to
   `ACCEPTED` in [`../STATUS.md`](../STATUS.md), in a status-only PR after the work PR is merged.
6. A decision that is still open in [`../../report/DECISIONS.md`](../../report/DECISIONS.md) is
   never resolved by guessing inside a work package. The step waits, and the package records the
   decision ID that blocks it.

## Rules that apply to every package

- One branch per package, `work/<member>-<package>`, Pull Request into `main`, no direct commits
  and no force pushes.
- No secrets, keys, PSKs, vault files, VM disks, ISO media or real patient data in any commit,
  screenshot or handoff.
- A measured value is never pre-filled. A staged screenshot is never presented as a gate pass.
- A gate that fails is fixed and re-run. The next gate does not start on a partial fix.
