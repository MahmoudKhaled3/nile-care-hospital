# Assembly guide: from an empty Workstation to the whole estate

Owner: Mahmoud Khaled. Date: 2026-12-12.

This guide takes one laptop from a fresh VMware Workstation to the complete laboratory, in the order the
work has to happen, with a checkpoint after every stage. Each checkpoint is a command and the result that
tells you the stage worked. Do not move to the next stage until the checkpoint passes: almost everything
that goes wrong later is a stage that was skipped.

Where a runbook already covers a step in detail, the guide names the file instead of repeating it.

---

## 0. How to read this

The estate is nine local virtual machines and one cloud machine:

| Machine | Where it comes from | Built by |
|---|---|---|
| `fw01` | you build it from the pfSense installer | you |
| `dc01`, `dc02` | you build them from Windows Server 2025 Evaluation | you |
| `win-client` | you build it from the Windows 11 media | you |
| `emr01`, `pacs01`, `portal01`, `lin-client` | arrive as OVA files | Linux workstream |
| `siem01` | arrives as an OVA file | SIEM workstream |
| `cloud-dr` | already exists in Azure | cloud DR workstream |

Three words are used throughout, and they mean exactly what they mean in the report:

- **Built** means the machine exists and answers on the network.
- **Staged** means it was built somewhere else and has not yet been reproduced here.
- **Accepted** means the checkpoint evidence exists on this laptop.

Nothing in this guide produces a measured result on its own. It produces a working estate; the tests that
measure it are in `report/C-test-plan.md`.

---

## 1. What must be in hand before you start

| Item | Where it comes from | How to check it arrived complete |
|---|---|---|
| VMware Workstation Pro 17 | installed on the laptop | `Help → About` shows 17.x. The free-for-personal-use licence is enough; snapshots and OVA import are the two features this guide depends on. |
| The laptop itself | — | At least 16 GB RAM (the sizing assumes 15.9 GB usable) and roughly 200 GB free across the two datastores: the E: SSD holds the hot set, the D: HDD holds the cold set and the ISOs. |
| pfSense installer | Netgate, `netgate-installer` | Its published SHA-256 matches the download before you install. |
| Windows Server 2025 Evaluation ISO | Microsoft Evaluation Centre | The ISO opens and the edition list shows Standard and Datacenter with Desktop Experience. |
| Windows 11 media | the ISO already downloaded | Setup shows editions; the client is built as Windows 11 Education (setup index 4). |
| `emr01.ova`, `pacs01.ova`, `portal01.ova`, `lin-client.ova` | the Linux workstream | One `.ova` file each, not an `.ovf` plus a `.vmdk`. Ask the sender for the SHA-256 of each file and compare: `sha256sum emr01.ova`. Each file is hundreds of megabytes to a few gigabytes; anything under 200 MB is a failed export. |
| `siem01.ova` | the SIEM workstream | Same checks. The OVA must have been exported after the Wazuh manager was installed, so its size is larger than a bare Ubuntu install. |
| The repository | `git clone https://github.com/MahmoudKhaled3/nile-care-hospital.git` | `git log --oneline -1` shows the branch tip you were given. The datasets are inside it; see the next two rows. |
| Synthea CSV export | in the repository at `team/data/synthea/csv/` | `cd team/data && sha256sum -c hashes-sha256.txt` — the committed files report `OK`. |
| The DICOM series | not in the repository, 30.5 MB, re-fetched | Either the two zips from `team/data/dicom/` sent to you directly, or `bash team/data/generate-data.sh /tmp/nile-data`, which fetches them and checks every hash. Do not proceed with the imaging stages without them. |
| Vault entries | your password vault | The Orthanc password for `radiology`, the IPsec pre-shared key for the tunnel, and the domain administrator password. The import script and the tunnel configuration read them from the environment; no secret goes in a file. |
| The cloud side | the cloud DR workstream | A running `cloud-dr` machine, its public IP, the tunnel parameters and the replica running. Section 7 lists exactly what to ask for. |

**Checkpoint 1.** Every row above is ticked. If an OVA fails its hash, stop and ask for it again: a
truncated OVA imports and then fails in ways that look like configuration errors for hours.

---

## 2. The network, built before any guest boots

VMware Workstation cannot tag 802.1Q frames, so each VLAN is a separate virtual network and the firewall
carries one adapter per network. Create all of them first; a guest started on a network that does not
exist yet comes up unreachable and you will debug the guest instead of the network.

Run Workstation **as administrator**, then **Edit → Virtual Network Editor → Change Settings**.

| VMnet | Type | VLAN it represents | Subnet | VMware DHCP | Host virtual adapter |
|---|---|---|---|---|---|
| VMnet8 | NAT (the default) | WAN, internet egress for `fw01` | 192.168.x.0/24, as Workstation set it | on | as Workstation set it |
| VMnet10 | Host-only | 10 Clinical | 10.10.10.0/24 | **off** | off |
| VMnet12 | Host-only | 20 Admin | 10.10.20.0/24 | **off** | off |
| VMnet13 | Host-only | 30 Medical | 10.10.30.0/24 | **off** | off |
| VMnet14 | Host-only | 40 DMZ | 10.10.40.0/24 | **off** | off |
| VMnet15 | Host-only | 50 Guest | 10.10.50.0/24 | **off** | off |
| VMnet16 | Host-only | 60 MGMT | 10.10.60.0/24 | **off** | **on** |
| VMnet17 | Host-only | 70 Servers | 10.10.70.0/24 | **off** | off |

VMnet11 is deliberately unused and kept as a spare. Workstation supports VMnet0 to VMnet19 only.

For each row from VMnet10 down: select the network (or **Add Network…** if it is not listed), choose
**Host-only**, clear **Use local DHCP service to distribute IP address to VMs**, and set the subnet and
mask exactly as the table gives them. On **VMnet16 only**, tick **Connect a host virtual adapter to this
network**. Click **Apply**, then **OK**.

Then give the host its own address on VMnet16, in Windows: **Settings → Network & internet → the VMware
Network Adapter VMnet16 → Edit IP assignment → Manual**, address `10.10.60.100`, mask
`255.255.255.0`, gateway empty. Add the route that lets the host reach every segment through the
firewall, in an elevated Command Prompt:

```
route -p add 10.10.0.0 mask 255.255.0.0 10.10.60.1
```

**Checkpoint 2.** `ipconfig` shows the VMnet16 adapter at `10.10.60.100` with no gateway, and
`route print` lists the persistent route. The route does not answer yet: `fw01` does not exist. That is
expected, and it is the first thing that starts working in stage 3.

The full detail, including the evidence to capture, is `report/B-runbooks/B0-prep-pfsense.md` section 1.

---

## 3. Stage 1: the firewall

Build `fw01` first, from the installer, exactly as `report/B-runbooks/B0-prep-pfsense.md` describes.
Sizing is 1 vCPU, 1 GB, 16 GB on E:, and it carries eight adapters in this order, which matters because
pfSense names them by order of appearance:

| Adapter | Network | Interface name in pfSense | Address |
|---|---|---|---|
| 1 | VMnet8 | WAN | from the VMware NAT |
| 2 | VMnet10 | CLINICAL | 10.10.10.1/24 |
| 3 | VMnet12 | ADMIN | 10.10.20.1/24 |
| 4 | VMnet13 | MEDICAL | 10.10.30.1/24 |
| 5 | VMnet14 | DMZ | 10.10.40.1/24 |
| 6 | VMnet15 | GUEST | 10.10.50.1/24 |
| 7 | VMnet16 | MGMT | 10.10.60.1/24 |
| 8 | VMnet17 | SERVERS | 10.10.70.1/24 |

**Checkpoint 3.** From the host: `ping 10.10.60.1` answers, and the pfSense web interface opens at
`https://10.10.60.1`. `Diagnostics → Ping` from the firewall reaches `1.1.1.1`. Capture
`network-editor-vmnets.png` and the interface status page as the Gate 1 evidence.

---

## 4. Stage 2: the domain

Build `dc01` (2 vCPU, 2.5 GB, 24 GB on E:, 10.10.70.11) and promote it as the first controller of
`nilecare.local` with DNS and DHCP, then build `dc02` (2 vCPU, 2 GB, 24 GB on D:, 10.10.70.12) and
promote it as the second. `report/B-runbooks/B4-windows.md` has the promotion steps and the policy work.

DHCP reservations live on `dc01`, and the relay on `fw01` forwards the Clinical, Admin and Guest
segments to it. The reservation `10.10.10.110` for `win-client` is created once its NIC MAC is
recorded; until then the client takes a dynamic lease, which is `10.10.10.150` as observed.

**Checkpoint 4.** On `dc01`:

```
dcdiag /s:dc01
repadmin /replsummary
Resolve-DnsName dc01.nilecare.local
```

`dcdiag` reports no failed tests, `repadmin` shows zero failures across the naming contexts, and the name
resolves to `10.10.70.11`. Capture `dcdiag-dc01.txt` and `repadmin-replsummary.png`. This is the Gate 2
evidence.

---

## 5. Stage 3: the four Linux guests and the SIEM host, imported

### 5.1 Importing an OVA

For each OVA, in Workstation:

1. **File → Open…**, select the `.ova`, click **Open**.
2. The **Import Virtual Machine** dialog appears. Name it exactly as the design does (`emr01`,
   `pacs01`, `portal01`, `lin-client`, `siem01`) and set its location to the datastore the sizing table
   names: E: for `emr01`, D: for `pacs01` and `lin-client`, E: for `portal01` and `siem01`.
3. Click **Import** and wait. The import copies the disk; a 16 GB disk takes a few minutes on a hard
   disk.
4. If Workstation asks whether you **copied** or **moved** the virtual machine, choose **I Copied It**.
   That gives the copy a new identity; it does not change the MAC address, which is the next step.

### 5.2 What to change after every import

Open **VM → Settings…** (Ctrl+D) and work through this list before the first boot:

| Setting | What to set | Why |
|---|---|---|
| Memory | from the table below | the OVA carries the builder's memory, which may be larger than your budget |
| Processors | from the table below | same |
| Hard disk | leave it; confirm it is the size in the table and thin-provisioned | a thick disk can exhaust the datastore on import |
| Network adapter | **Custom: Specific virtual network** and the VMnet from the table | the OVA usually arrives on NAT or bridged |
| MAC address | **Advanced… → Generate** | the OVA carries the builder's MAC; two machines with the same MAC on one network produce faults that look like a broken switch |
| CD/DVD | set to **Use ISO image** only if you need one, otherwise **Auto detect** with **Connect at power on** unticked | a connected empty CD can stall a boot |
| Options → VMware Tools | tick **Synchronize guest time with host** | Kerberos fails when the guest clock drifts |

The sizing and network per guest, from `report/A-design-package.md` section 5 and table 3.3:

| Guest | vCPU | RAM | Disk | Datastore | Network | Address |
|---|---|---|---|---|---|---|
| `emr01` | 2 | 2 GB | 16 GB | E: | VMnet17 (VLAN 70) | 10.10.70.21/24, gw 10.10.70.1 |
| `pacs01` | 1 | 1 GB | 12 GB | D: | VMnet13 (VLAN 30) | 10.10.30.21/24, gw 10.10.30.1 |
| `portal01` | 1 | 768 MB | 8 GB | E: | VMnet14 (VLAN 40) | 10.10.40.10/24, gw 10.10.40.1 |
| `siem01` | 2 | 4 GB | 24 GB | E: | VMnet16 (VLAN 60) | 10.10.60.21/24, gw 10.10.60.1 |
| `lin-client` | 1 | 512 MB | 8 GB | D: | VMnet15, 16 or 13 depending on the test | 10.10.50.60, 10.10.60.150 or 10.10.30.60 |

### 5.3 The first boot of an imported guest

Start the machine and log in at the console. Then check, in this order:

1. **The interface name.** Ubuntu 24.04 on VMware normally brings the adapter up as `ens33`. If the guest
   was built on a different hypervisor it may be `ens160` or `ens192`, and netplan, which matches on the
   name, then applies nothing. `ip -br a` shows the real name; if it does not match the netplan file, edit
   `/etc/netplan/*.yaml` to the real name and run `sudo netplan apply`.
2. **The address.** `ip -br a` shows the address from the table above on the right interface.
3. **The gateway.** `ip route` shows `default via 10.10.x.1`.
4. **DNS.** `resolvectl status` or `/etc/resolv.conf` shows the two domain controllers,
   `10.10.70.11` and `10.10.70.12`, for the hosts that are domain members. `pacs01` is deliberately
   standalone and keeps its own resolver configuration.
5. **Time.** `timedatectl` shows the time synchronised and within a few seconds of the host.
6. **Reachability.** `ping -c 3 10.10.70.11` from `emr01` and `ping -c 3 10.10.30.21` from `pacs01` over
   the firewall.

**Checkpoint 5, per guest.** The address, gateway, DNS and time are right and the domain controllers
answer. If DNS does not answer, stop: the domain join, the certificate names and the record system's
database connection all depend on it.

### 5.4 The proving command, per guest

| Guest | The one command that proves it | What you should see |
|---|---|---|
| `emr01` | `systemctl is-active nginx mariadb php8.3-fpm` | three lines, each `active` |
| `emr01` | `curl -k -I https://10.10.70.21/` | `HTTP/1.1 200` or a `302` to the login page |
| `emr01` | `realm list` (after the domain join in stage 5.5) | the `nilecare.local` realm, configured |
| `pacs01` | `systemctl is-active orthanc nginx` | two lines, each `active` |
| `pacs01` | `curl -k -I https://10.10.30.21/` | `HTTP/1.1 200` |
| `pacs01` | from `lin-client`: `echoscu -aec NILE-PACS 10.10.30.21 4242` | `DICOM C-ECHO ... success` |
| `portal01` | `curl -k -I https://10.10.40.10/portal/` | `HTTP/1.1 200` |
| `portal01` | `curl -k -o /dev/null -s -w '%{http_code}' https://10.10.40.10/interface` | `403` |
| `siem01` | `systemctl is-active wazuh-manager` | `active` |
| `siem01` | `curl -k -I https://10.10.60.21/` | `HTTP/1.1 200` from the dashboard |
| `lin-client` | `ip -br a`, then `echoscu -aec NILE-PACS 10.10.30.21 4242` | the homed address, then `success` |

If a service is not `active`, `systemctl status <name>` and `journalctl -u <name> -n 50` name the cause
before you change anything.

### 5.5 The domain join on `emr01`

`emr01` is the only Linux host that joins the domain. It needs `dc01` healthy first, which is stage 2.
The join and the SSSD configuration are in `report/B-runbooks/B5-linux.md` section 5. After the join,
`realm list` shows the realm and `id <a domain user>` returns a uid.

**Checkpoint 6.** The five guests are imported, addressed, on the right networks, and each proving
command returns what the table says.

---

## 6. Stage 4: the datasets go in

The data goes in after `emr01` and `pacs01` are answering, and before any scenario that reads a record or
an image. The import is one script with three modes, described at the top of
`team/data/import-gate3.sh`.

On `emr01`, with the CSV folder copied over:

```
scp -r team/data/synthea/csv opsadmin@10.10.70.21:/tmp/synthea-csv
ssh opsadmin@10.10.70.21
sudo bash import-gate3.sh emr /tmp/synthea-csv
```

That creates the `synthea_raw` schema, loads all eighteen tables and prints the row count per table. The
counts it prints are measured from the database; they are what goes into the manifest.

For the imaging, from any machine that can reach `pacs01` on 443, with the DICOM files extracted:

```
ORTHANC_USER=radiology ORTHANC_PASS='<from the vault>' \
  bash import-gate3.sh pacs /path/to/extracted-dicom
```

And to print the registration list for OpenEMR, with `PAT-VIP-001` first:

```
bash import-gate3.sh patients /tmp/synthea-csv
```

**Checkpoint 7.** The EMR import prints eighteen tables with non-zero rows and a total that matches the
manifest (10 patients, 320 encounters, 4,103 observations). The imaging import reports 58 instances
accepted. The Orthanc web interface at `https://10.10.30.21/` lists two studies. Save the script's
output file (`gate3-import-results.txt`) as the Gate 3 evidence.

---

## 7. Stage 5: the cloud side

You cannot import this one. `cloud-dr` is an Azure machine built by the cloud DR workstream, and your
part is the tunnel and the replica.

**What has to be running on their side before you start:** the `cloud-dr` machine started (it is
deallocated when idle, so ask for it to be started), its public IP recorded, the strongSwan service
running, the MariaDB server running, and the storage account with its immutability policy in place.

**What you need from them, as values:**

| Value | What it is for |
|---|---|
| the public IP of `cloud-dr` | the tunnel peer address on `fw01` |
| the local and remote subnet pairs | `10.10.70.0/24` to `172.16.10.0/24` for replication |
| the pre-shared key | in the vault, never in a message or a file |
| the replica user and its password | the replication account on `emr01`, also in the vault |
| the storage account name | where the nightly dump is written |

**What you do:** on `fw01`, add the IPsec phase 1 and phase 2 entries with those values, and confirm the
tunnel comes up under **Status → IPsec**. On `emr01`, start the replication source and check it with
`SHOW BINARY LOG STATUS`. On `cloud-dr`, the workstream starts the replica and proves it with
`SHOW REPLICA STATUS`, which has to show `Slave_IO_Running: Yes` and `Slave_SQL_Running: Yes` and a
non-zero `Seconds_Behind_Master` that falls to zero.

**Checkpoint 8.** `fw01` shows the tunnel up, and `cloud-dr` reaches `emr01` on TCP 3306 across it. If
either fails, the three usual causes are a pre-shared key that does not match, a local subnet that does
not match the design (`10.10.70.0/24`), or a home connection whose public address changed so the peer
address on `fw01` is stale. The third one is a known constraint of this laboratory and is recorded in
Chapter 6.

---

## 8. Stage 6: the SIEM agents, and the demonstration order

The Wazuh manager is already on `siem01` when the OVA arrives. What is missing is the agents and a live
alert. `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` has the configuration; the Linux side is in
`team/youssef-linux/ansible/playbooks/wazuh-agent.yml`.

**Checkpoint 9.** The dashboard at `https://10.10.60.21/` lists the enrolled agents as `Active`, and a
deliberate failed logon on one host raises an alert in the dashboard. That alert is the Gate 5 evidence.

### 8.1 Which guests run together

The laptop has 15.9 GB usable and the nine local machines provision 17.75 GB, so they never all run.
Keep the running set at or below 10.5 GB and the host keeps at least 5.4 GB for itself.

| Part of the demonstration | Running | Count | RAM |
|---|---|---:|---:|
| Windows, the domain and the file shares | `fw01` + `dc01` + `dc02` + `win-client` | 4 | 9.5 GB |
| The Linux services, driven from the host | `fw01` + `emr01` + `pacs01` + `portal01` | 4 | 4.75 GB |
| Wazuh and the event review | `fw01` + `dc01` + `emr01` + `siem01` | 4 | 9.5 GB |
| Live DR, if the rehearsal worked | `fw01` + `dc01` + `emr01` + `win-client`, plus `cloud-dr` in Azure | 4 local + 1 cloud | 9.5 GB, 7.5 GB after `emr01` is powered off |

Between parts, suspend rather than power off where you can: a suspended Windows Server resumes in
seconds, and a cold boot of `dc01` plus `win-client` costs minutes you do not have in front of an audience.
Suspend costs disk, so check free space before the session.

---

## 9. The ten things most likely to go wrong

| # | What you see | What it is | What to do |
|---|---|---|---|
| 1 | The guest boots and has no address, or only a link-local one | the interface name in the guest does not match the netplan file (`ens160` where the file says `ens33`) | `ip -br a` for the real name, edit the netplan file, `sudo netplan apply` |
| 2 | Two machines on one network answer intermittently, or ARP entries flap | the OVA carried the builder's MAC and now two guests share it | Settings → Network Adapter → Advanced → **Generate**, then reboot the guest and re-check its DHCP reservation |
| 3 | The guest gets a `192.168.x` address | its adapter is on **NAT** or **Bridged** instead of the custom VMnet | Settings → Network Adapter → **Custom: Specific virtual network** |
| 4 | A guest gets a `10.10.x` address that is not the one you set | VMware's DHCP is still enabled on that VMnet | Virtual Network Editor → that network → clear **Use local DHCP service** |
| 5 | Two hosts claim the same address | the imported guest kept the builder's static address, or a reservation collides | compare `ip -br a` with table 3.3; correct the guest, not the design |
| 6 | The domain join fails with "the clock skew is too great", or Kerberos errors appear later | the guest clock drifted past five minutes | Options → VMware Tools → **Synchronize guest time with host**; `timedatectl set-ntp true`; rejoin |
| 7 | The domain join fails with "the domain could not be contacted" | DNS points at a controller that is off, or the guest cannot reach VLAN 70 | `ping 10.10.70.11`, `resolvectl status`, and confirm the gateway is `10.10.x.1` on the guest's own segment |
| 8 | The import refuses the OVA, or the guest will not start | the OVA was exported at a hardware version newer than your Workstation | update Workstation, or **VM → Manage → Change Hardware Compatibility** after import |
| 9 | A machine pauses with a disk error, or the datastore fills | thin disks grew: Windows updates on `win-client` add tens of gigabytes | free space on that datastore, delete stale snapshots, and keep the cold set on D: |
| 10 | Guests fail to start, or the host becomes unusable and swaps | too many machines running at once | power off down to the 10.5 GB set in section 8.1; the cap is the design, not a suggestion |

Two more that belong to specific stages rather than to the assembly: a service that is `inactive` right
after import (usually a failed first boot before the network was right; `journalctl -u <service> -n 50`
names it), and a tunnel that will not come up (section 7's three causes).

---

## 10. Where the detail lives

| Topic | File |
|---|---|
| Networks, VM sizing, addressing, the policy matrix | `report/A-design-package.md` sections 3 to 6 |
| VMware networks and the firewall build | `report/B-runbooks/B0-prep-pfsense.md` |
| The Windows build, promotion and policy | `report/B-runbooks/B4-windows.md` |
| The Linux build, the domain join, the services | `report/B-runbooks/B5-linux.md` |
| Hardening | `report/B-runbooks/B7-security.md`, `report/chapter-7-linux-hardening.md` |
| The tunnel, the replica and the storage | `report/B-runbooks/B6-cloud.md` |
| Backup and restore | `report/B-runbooks/B8-backup-dr.md` |
| The SIEM configuration and the Gate 5/6 runbook | `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` |
| The datasets and their manifest | `team/data/README.md`, `team/data/data-manifest.md` |
| The tests that measure the estate | `report/C-test-plan.md` |
| What is built, staged and accepted | `team/STATUS.md` |

**One last thing.** The checkpoints in this guide produce evidence. Save the output of each one as the
file its work package names, because a stage that passed without a captured result is, in this project,
still `PENDING` when the report is written.
