# Chapter 3 - Architecture

Owner: Mahmoud Khaled. Date: 2026-12-12.

State: the design is complete, recorded in the design package, and every other document follows it. The firewall carries the rule set described here and the intrusion detection service is running on it, but the functional firewall tests have not been executed, so the matrix in this chapter is a specification with partial implementation, not a verified result.

---

## 3.1 Design approach

The architecture answers one question: what has to be true so that a compromised clinical workstation cannot reach the record server, and so that the hospital can still recover when something does reach it. Four decisions follow from that, and everything else in this chapter is their consequence.

**Segment by function, then deny between segments.** Seven VLANs separate clinical work, administration, medical devices, the internet-facing portal, guests, management and servers. Traffic between them exists only where a flow in the policy matrix allows it, and every other flow is blocked and logged.

**Keep the directory in one place and make everything else consume it.** Two domain controllers hold identity, DNS and the address service; the Linux servers join the domain where they need to, and the medical segment deliberately does not.

**Treat the internet-facing host as disposable.** The patient portal is a reverse proxy in its own segment with one published path; it holds no data and can be rebuilt.

**Assume the site will be lost.** A cloud replica and immutable backups exist so that a ransomware event that destroys the on-premises copies is a bad day rather than the end of the project.

## 3.2 Network segmentation

| VLAN | Name | Subnet | Gateway | Address service | Purpose |
|---|---|---|---|---|---|
| 10 | Clinical | 10.10.10.0/24 | 10.10.10.1 | `dc01` by relay, `.100` to `.200` | Doctors, nurses, EMR workstations |
| 20 | Admin | 10.10.20.0/24 | 10.10.20.1 | `dc01` by relay, `.100` to `.200` | Billing, HR, reception, domain-joined Linux tools |
| 30 | Medical / PACS | 10.10.30.0/24 | 10.10.30.1 | Static | Imaging modality simulation and `pacs01`, not domain-joined |
| 40 | DMZ | 10.10.40.0/24 | 10.10.40.1 | Static | `portal01`, the only internet-facing host |
| 50 | Guest | 10.10.50.0/24 | 10.10.50.1 | `dc01` by relay, `.50` to `.250` | Internet only |
| 60 | Management | 10.10.60.0/24 | 10.10.60.1 | Static | `siem01` and the administrator host |
| 70 | Servers | 10.10.70.0/24 | 10.10.70.1 | Static | `dc01`, `dc02`, `emr01` |
| 90 | Remote access | 10.10.90.0/24 | pfSense | Virtual | OpenVPN clients, no VM |
| cloud | DR network | 172.16.0.0/16, subnet `snet-dr` 172.16.10.0/24 | Azure | Azure | `cloud-dr`, the replica and the backup target |

The server segment is the one addition that matters most against the original flat design: without it, a single compromised clinical workstation shares a broadcast domain with the domain controllers and the record server. With it, that workstation reaches the servers only on the ports the matrix allows.

## 3.3 Virtual networking

The laboratory runs on one hypervisor, and the hypervisor cannot tag 802.1Q frames, so each VLAN is a separate host-only virtual network and the firewall holds one adapter per VLAN. The routing and filtering model is identical to a switched deployment; what is missing is switch-level capability, which is recorded as a limitation rather than glossed over.

| Virtual network | Carries | Subnet | Address service on the segment |
|---|---|---|---|
| VMnet8 (NAT) | WAN, all outbound traffic | provider range | upstream |
| VMnet10 | VLAN 10 clinical | 10.10.10.0/24 | off, `dc01` serves it |
| VMnet12 | VLAN 20 administration | 10.10.20.0/24 | off, `dc01` serves it |
| VMnet13 | VLAN 30 medical | 10.10.30.0/24 | off, static addressing |
| VMnet14 | VLAN 40 DMZ | 10.10.40.0/24 | off, static addressing |
| VMnet15 | VLAN 50 guest | 10.10.50.0/24 | off, `dc01` serves it by relay |
| VMnet16 | VLAN 60 management | 10.10.60.0/24 | off, static addressing |
| VMnet17 | VLAN 70 servers | 10.10.70.0/24 | off, static addressing |

The firewall has eight adapters, one per network in the order above. The host itself holds one adapter on the management network with a static address and a route into the lab, which is how evidence is captured and how the management-origin tests in Chapter 9 are run.

## 3.4 Addressing

| Host | Role | Address | Notes |
|---|---|---|---|
| `fw01` | pfSense CE, firewall, VPN, intrusion detection, DHCP relay, NTP | `.1` on each VLAN | Web interface on the management interface |
| `dc01` | Primary domain controller, DNS, DHCP | 10.10.70.11 | Resolves itself and `dc02`; forwarders to public resolvers |
| `dc02` | Secondary domain controller, DNS, file services | 10.10.70.12 | Dual role, justified by the host memory budget |
| `emr01` | OpenEMR and MariaDB | 10.10.70.21 | Domain-joined through SSSD |
| `pacs01` | Orthanc and DICOMweb | 10.10.30.21 | Standalone authentication, AE-title allow-list |
| `portal01` | Patient portal reverse proxy | 10.10.40.10 | Only internet-exposed host |
| `siem01` | SIEM manager and automation control node | 10.10.60.21 | Collects syslog and agent telemetry |
| `win-client` | Clinical test workstation | 10.10.10.110 | Reservation in the clinical scope |
| `lin-client` | Test client, re-homed per scenario | 10.10.50.60 / 10.10.60.150 / 10.10.30.60 | Single adapter, moved between segments |
| `cloud-dr` | DR replica and backup endpoint | 172.16.10.10 | Public address on the Azure side of the tunnel |

Time is served by `dc01` on the domain and by the firewall interface of each non-domain segment, so log timestamps and Kerberos tickets stay inside the tolerance the domain requires. Name resolution follows the same split: domain clients use the domain controllers, non-domain segments use the firewall resolver with host overrides for the internal names.

## 3.5 Sizing and the concurrency budget

The reference host has 15.9 GB of usable memory, and the nine local virtual machines provision 17.75 GB in total. Running everything at once is therefore impossible by design, and the design says so instead of pretending otherwise: concurrent virtual machine memory is capped at 10.5 GB, which leaves the host at least 5.4 GB, and the machines run in phase sets.

| VM | vCPU | Memory | Disk (thin) | Phase |
|---|---|---|---|---|
| `fw01` | 1 | 1 GB | 16 GB | Always on |
| `dc01` | 2 | 2.5 GB | 24 GB | Always on |
| `dc02` | 2 | 2 GB | 24 GB | On for directory, file and backup work |
| `emr01` | 2 | 2 GB | 16 GB | On for chapters 5 to 8 |
| `pacs01` | 1 | 1 GB | 12 GB | On for imaging work |
| `portal01` | 1 | 768 MB | 8 GB | On for DMZ work |
| `siem01` | 2 | 4 GB | 24 GB | On for monitoring and automation |
| `win-client` | 2 | 4 GB | 64 GB | On for client work |
| `lin-client` | 1 | 512 MB | 8 GB | On per scenario |
| **Total** | **14** | **17.75 GB** | **196 GB thin** | **10.5 GB concurrent** |

Four phase sets cover every test in the plan: the Windows set at 9.5 GB, the Linux services set at 4.75 GB, the monitoring set at 9.5 GB and the recovery set at 9.0 GB. Each stays inside the cap, and no test in Chapter 9 needs a set that does not exist.

## 3.6 Inter-VLAN policy

The matrix is the authoritative statement of what may cross between segments. Allow means unrestricted, limited means only the ports in the flow table, and deny is an explicit logged block rather than an absence of a rule, so that a blocked attempt leaves a record.

::: {.landscape}

| From / to | Clinical | Admin | Medical | DMZ | Guest | Management | Servers | Internet |
|---|---|---|---|---|---|---|---|---|
| Clinical | - | Deny | Limited 443 | Limited 443 | Deny | Limited 1514/1515 | Limited AD, EMR 443 | Limited 80/443 |
| Admin | Deny | - | Limited 443 | Limited 443 | Deny | Limited 1514/1515 | Limited AD, SMB, EMR 443 | Limited 80/443 |
| Medical | Deny | Deny | - | Deny | Deny | Limited 1514/1515, 514 | Deny, logged | Limited to the update mirror |
| DMZ | Deny | Deny | Deny | - | Deny | Limited 1514/1515, 514 | Limited 443 to `emr01` | Limited to the update mirror |
| Guest | Deny | Deny | Deny | Deny | - | Deny | Deny | Limited 80/443 |
| Management | Limited management ports | Limited management ports | Limited management ports | Limited management ports | Deny | - | Limited management ports | Limited 80/443, DNS, NTP |
| Servers | Deny | Deny | Deny | Deny | Deny | Limited 1514/1515, 514 | - | Limited updates and backup 443 |
| Internet | Deny | Deny | Deny | Limited 443 to `portal01` | Deny | Deny | Deny | - |

:::

Two asymmetries are deliberate. Management may reach the medical segment to administer it, while the medical segment may only return telemetry; and the medical segment is denied access to the domain controllers entirely, because imaging devices are the segment most likely to be compromised and joining them to the directory would open Kerberos and LDAP from that segment into the domain for no functional gain.

## 3.7 Allowed flows

| Flow | Ports | Purpose |
|---|---|---|
| Clinical, Admin to `dc01` and `dc02` | 53, 88, 464, 389, 636, 3268, 445, 135, 49152 to 49252, 123 | Directory, DNS, Kerberos, time |
| Firewall relay to `dc01` | 67 | Address assignment for the clinical, admin and guest segments |
| Clinical, Admin, Management to `emr01` | 443 | Record access over TLS |
| Clinical, Admin to `pacs01` | 443 | Image access over TLS |
| Internet to `portal01` | 443 | Published portal path |
| Portal to `emr01` | 443 | Application path from the DMZ |
| Every agent segment to `siem01` | 1514, 1515 | Agent telemetry and enrolment |
| Linux hosts to `siem01` | 514 | System log forwarding |
| Management to Linux hosts | 22 | Administration and automation |
| Management to Windows hosts | 3389, 5985 | Administration and automation |
| `cloud-dr` to `emr01` over the tunnel | 3306 | Replication, initiated by the replica |
| `cloud-dr` to `siem01` over the tunnel | 1514 | DR site agent telemetry |

The dynamic RPC range is restricted on both domain controllers to 49152 to 49252, so that the directory ports are a known list rather than the full ephemeral range. Without that restriction the firewall rule for domain controllers would have to allow thousands of ports, which is the same as allowing everything.

## 3.8 Technology selection

| Function | Choice | Reason |
|---|---|---|
| Hypervisor | VMware Workstation Pro 17 | Free for personal use, snapshots for the evaluation period and recovery tests, host-only networks map one to one onto the VLANs |
| Firewall and router | pfSense CE 2.9.2 | Open source, per-interface rule sets, built-in relay, IPsec for the site-to-site tunnel, TOTP for remote access, package for intrusion detection |
| Intrusion detection | Suricata 7.0.10 with the open rule set | Runs on the firewall, monitors the WAN and the internal segments, forwards alerts to the SIEM without a second appliance |
| SIEM | Wazuh 4.9.2, all in one | One tool for agents, file integrity, vulnerability detection and dashboards, which is what the memory budget allows |
| Directory | Windows Server 2025 Evaluation | Directory, DNS, address service and policy in one role set, with a 180-day evaluation that matches the project |
| Clinical client | Windows 11 Education, unactivated | Application control enforcement requires Education or Enterprise, and this edition enforces it without an expiring evaluation |
| Linux base | Ubuntu Server 24.04 LTS | One distribution for servers and client, with AppArmor, the host firewall, Fail2ban and unattended upgrades available by default |
| Record system | OpenEMR 7.0.2 with MariaDB | Open source clinical workflows, LDAP authentication against the directory, and binary logging for replication |
| Imaging | Orthanc with the DICOMweb plugin | Lightweight archive with a REST interface, packaged in the distribution, and seeded from public anonymised images |
| Portal | nginx reverse proxy | A single published path on the only internet-facing host |
| Automation | Ansible from a control node on `siem01` | Agentless over SSH and WinRM, idempotent, and the co-location with the SIEM is documented as a laboratory consolidation |
| Cloud DR | Azure for Students, one VM and one storage account | A replica and an immutable target without a paid VPN gateway, using a software tunnel endpoint instead |
| Backup | restic with GPG and systemd timers | Client-side encryption, deduplication, a native storage backend and journal-recorded runs |
| Validation | Nessus Essentials, Lynis, DICOM tooling | Vulnerability comparison before and after hardening, a hardening index, and a simulated modality for the imaging tests |

## 3.9 What this chapter does not claim

The design is complete and every other document in the repository follows it. The firewall is configured and the intrusion detection service is running on six interfaces with alerts observed on the WAN interface on 2026-12-10. What has not happened is the functional verification: the deny-and-log cases, the guest isolation test and the inter-VLAN checks are Gate 1 work and are still open, so the matrix above describes intended behaviour with partial evidence rather than measured behaviour.

## Evidence register (chapter 3)

| File | Content | State |
|---|---|---|
| `fig-3.1-network-architecture.png` | VLAN and segment diagram | Committed, editable source present |
| `fig-3.2-vmnet-map.png` | Virtual network settings per segment | `<PENDING>` |
| `fw01-interface-assignments.png` | Eight adapters with their networks | `<PENDING>` |
| `fw01-rules-export.xml` | Exported rule set | `<PENDING>` |
| `fw01-deny-log.txt` | Logged denials for the guest and inter-VLAN tests | `<PENDING>` |
