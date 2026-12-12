# Chapter 6 - Cloud disaster recovery

Owner: Mahmoud Khaled. Date: 2026-12-12.

State: the Azure side is provisioned and documented, and the tunnel between the laboratory and the cloud site is not up. The replica is not running, no backup has been uploaded, and the virtual machine is deallocated to stop the meter. Every value in this chapter that would come from a live tunnel or a running replica is marked as pending with the command that produces it.

---

## 6.1 Resource group and network

Everything for the recovery site lives in one resource group, `nilecare-dr`, in the `spaincentral` region.

| Resource | Configuration |
|---|---|
| Virtual network | `vnet-dr`, 172.16.0.0/16 |
| Subnet | `snet-dr`, 172.16.10.0/24 |
| Network security group | `nsg-dr`, three rules |
| Public address | `cloud-drPublicIP`, 158.158.106.107 |
| Virtual machine | `cloud-dr`, Standard_D2s_v4, Ubuntu 24.04 LTS, 30 GB system disk |
| Storage account | `nilecarebkup561983`, standard locally redundant, TLS 1.2, HTTPS only, versioning on, immutable policy 365 days |
| Monitoring | Metric alerts `cloud-dr-cpu` and `blob-capacity`, action group `ag-email` |

The region was not a free choice. The student subscription restricts deployments to a short list of regions and refuses certain virtual machine sizes in some of them, so `spaincentral` with a D-series machine is the combination the subscription accepts. That is recorded as a decision with its reason rather than presented as a design preference.

The network security group is deliberately three rules long:

| Priority | Rule | Source | Port | Purpose |
|---|---|---|---|---|
| 100 | Allow SSH over the tunnel | 10.10.60.0/24 | TCP 22 | Administration only from the management segment, never from the internet |
| 110 | Allow IPsec | any | UDP 500, 4500 | Tunnel establishment |
| 4096 | Deny all inbound | any | any | Everything else |

Public SSH from the internet is denied by that third rule, and the virtual machine has key-only authentication with no password login, which is why the deny rule is safe to have at the bottom rather than the top.

## 6.2 The recovery virtual machine

The machine is a 2 vCPU, 8 GB instance with a 30 GB system disk and a 2 GB swap file, running Ubuntu 24.04 LTS. Software was installed through the platform's command channel rather than by opening SSH to the internet, which kept the machine closed while it was being prepared.

Installed for its three jobs: a software tunnel endpoint for the site-to-site connection, a database engine to hold the replica, and a backup client that writes to the immutable storage account.

Cost behaviour is part of the design: the machine is deallocated whenever a laboratory session is not running, because the retail rate is charged per hour and a recovery site that is idle for a week should not cost a week of hours. The student credit is the constraint the whole cloud side is built around.

## 6.3 The tunnel

The tunnel is a policy-based connection between the firewall in the laboratory and a software endpoint in Azure, chosen because the managed VPN gateway is a paid resource and a software endpoint is not.

| Parameter | Value |
|---|---|
| Version | IKEv2 |
| Authentication | Pre-shared key, held in the password vault and never in the repository |
| Encryption | AES-256 with SHA-256, Diffie-Hellman group 14 |
| Local subnet pair | 10.10.70.0/24 to 172.16.10.0/24 for replication |
| Second pair | 10.10.60.0/24 to 172.16.10.0/24 for agent telemetry |
| Key lifetime | 8 hours for phase 1, 1 hour for phase 2 |
| Dead peer detection | Restart on failure |

One operational caveat belongs here rather than in a footnote: the laboratory side sits behind a domestic connection whose public address can change, and the tunnel is therefore initiated outbound from the firewall to the fixed Azure address. If the domestic address changes and the tunnel does not come back, the peer address on the firewall has to be corrected. That is a real constraint of a laboratory built at home, not a defect of the design.

Tunnel state: **not established**. The two endpoints are configured and the security group permits the tunnel, but the connection has never come up, so there is no tunnel evidence and no traffic has crossed it.

Verification, when the tunnel is brought up:

```bash
sudo ipsec statusall          # on cloud-dr: connection state, bytes in and out
ping -c 3 10.10.70.21         # from cloud-dr to emr01 over the tunnel
```

## 6.4 The replica

The replica is a second database engine on the recovery machine that consumes the binary log of the record database over the tunnel, with a target recovery point of 15 minutes. The direction matters: the replica initiates the connection to the source, so the source needs no inbound rule and the only permitted flow is 3306 from 172.16.10.10 to 10.10.70.21.

Replication state: **not started**, because it cannot start before the tunnel exists. Chapter 8 documents the wire test that proves data actually arrives, which is the only evidence that counts for this section.

## 6.5 Immutable backup storage

The storage account is the part of the cloud design that already exists and already enforces its property: a 365-day time-based retention policy on the backup container, with versioning enabled and public access disabled. An object written there cannot be deleted or altered for a year, which is the whole point of having a copy off site.

The policy is currently unlocked, which is deliberate: a locked policy cannot be removed or shortened, and locking it before the first real restore drill would remove the ability to correct a mistake during the project. The trade-off is stated: unlocked means an administrator with sufficient rights could remove the policy, which is exactly why the account keys are held only in the environment of the backup hosts and never in the repository.

| Item | Value |
|---|---|
| Container | `backups`, private |
| Retention | 365 days, time based, unlocked |
| Versioning | Enabled |
| Upload evidence | `<PENDING>`, no backup has been written yet |
| Deletion attempt refused | `<PENDING>`, this is scenario 8 |

## 6.6 Monitoring

Two metric alerts exist: processor on the recovery machine and capacity on the storage account, both routed to an email action group. They are the minimum that makes an unattended recovery site observable, and they are not a substitute for the SIEM: the recovery machine also carries an agent that reports to the SIEM over the tunnel once the tunnel exists.

Alert state: configured, never fired. That is expected for a deallocated machine, and it is recorded as configured rather than as validated.

## 6.7 Data residency and cross-border transfer

The recovery site stores a database replica and encrypted backups outside Egypt. In this laboratory the only data in either place is synthetic or public: the record database holds the generated Synthea dataset, and the images are public de-identified studies. Nothing personal crosses a border in this build, which is what makes the design acceptable for a laboratory exercise.

The same architecture with real patient data would raise a question this report does not answer: whether placing a replica and off-site backups outside Egypt constitutes a transfer requiring authorisation under the Personal Data Protection Law. That is a legal question, and a legal opinion on cross-border data flow is outside the scope of this report and would need review before any real patient data were placed in the cloud site. The technical facts the design does support are stated above; the legal conclusion is not invented here.

## 6.8 What this chapter does not claim

The resources exist and their configuration is recorded from the platform's own output. The tunnel has never been up, the replica has never run, no backup has been uploaded and no alert has fired. This chapter therefore describes a provisioned recovery site, not a working one, and Chapter 8 is where a working one would be demonstrated.

## Evidence register (chapter 6)

| File | Content | State |
|---|---|---|
| `azure-resource-list.txt` | Resource inventory from the platform | Committed, sanitised |
| `azure-nsg-rules.txt` | Security group rules | Committed, sanitised |
| `fig-6.1-cloud-dr-architecture.drawio` | Architecture diagram, editable source | Committed |
| `ipsec-tunnel-up.png` | Tunnel state on both ends | `<PENDING>` |
| `replica-status.txt` | Replica threads and lag | `<PENDING>` |
| `blob-immutability.png` | Retention policy on the container | `<PENDING>` |
| `alert-rule.png` | Metric alert configuration | `<PENDING>` |
