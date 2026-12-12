---
title: "Nile Care Hospital - Linux build kit"
subtitle: "Rebuilding the four Linux guests and the Ansible control node on your own laptop"
author: "Mahmoud Khaled"
date: "2026-12-12"
---

# Before you start

This kit rebuilds the Linux half of the laboratory from a blank laptop. It assumes Windows with VMware
Workstation Pro 17 and the virtual networks from the design package: VMnet13 for VLAN 30, VMnet14 for
VLAN 40, VMnet15 for VLAN 50, VMnet16 for VLAN 60 and VMnet17 for VLAN 70. If a network does not exist
yet, create it first in the Virtual Network Editor as host-only and switch off VMware's own DHCP on it.

You need:

- the Ubuntu Server ISO (section 1), about 3.3 GB
- this repository, for the runbooks in `report/B-runbooks/` and the data in `team/data/`
- roughly 40 minutes per guest, plus an hour for the automation layer
- the vault entries for the application passwords; nothing in this kit contains a password

Two facts about scope, so nothing surprises you later. First, this kit builds the hosts and installs
the services; it does not reproduce the evidence already captured at staging level, and every number
you produce is your own measurement on your own lab. Second, the Ansible layer has never been executed
anywhere, so section 7 is the first run of it, not a repeat.

# 1. The ISO, verified

The runbooks name Ubuntu Server 24.04.3 LTS, and this kit uses it so that the build matches the
documentation and the package versions the report describes. Ubuntu publishes newer point releases of
the same LTS series; they are listed with their verified hashes in case you prefer one, with the
consequence stated.

| Release | File | Size (bytes) | SHA-256 |
|---|---|---|---|
| 24.04.3 (used here) | `ubuntu-24.04.3-live-server-amd64.iso` | 3,303,444,480 | `c3514bf0056180d09376462a7a1b4f213c1d6e8ea67fae5c25099c6fd3d8274b` |
| 24.04.4 | `ubuntu-24.04.4-live-server-amd64.iso` | 3,405,469,696 | `e907d92eeec9df64163a7e454cbc8d7755e8ddc7ed42f99dbc80c40f1a138433` |
| 24.04.5 | `ubuntu-24.04.5-live-server-amd64.iso` | 4,080,486,400 | `97f3d7ffb032c3eb3b23d2c8be9cc76e60c2c1f2c0146ba5ba9fe01cafae0fd8` |

Download page, vendor only: <https://releases.ubuntu.com/24.04.3/>

Direct link for the 24.04.3 image:
<https://releases.ubuntu.com/24.04.3/ubuntu-24.04.3-live-server-amd64.iso>

The hashes above were read from the publisher's own checksum file on 2026-12-12, and all three links
resolved with the sizes shown:

```powershell
# on Windows, after downloading
certutil -hashfile ubuntu-24.04.3-live-server-amd64.iso SHA256
```

The output must be the 24.04.3 value in the table. If it is not, delete the file and download again
rather than continuing: every later step assumes a clean image.

If you use 24.04.4 or 24.04.5 instead, the build still works, but two things change and you should say
so in the report: the package versions will differ slightly from the ones recorded here, and your Lynis
baseline is your own measurement rather than a comparison with the staging host.

<div style="page-break-before: always;"></div>

# 2. The virtual machines

Create these in this order. The disk sizes are thin-provisioned; the memory is what the host can afford
concurrently, and the design's power policy is to run `emr01` and `siem01` together and bring the others
up only when needed.

| # | Name | VLAN / network | Address | vCPU | RAM | Disk | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `emr01` | VLAN 70 / VMnet17 | 10.10.70.21 | 2 | 2 GB | 16 GB | OpenEMR, MariaDB, nginx |
| 2 | `pacs01` | VLAN 30 / VMnet13 | 10.10.30.21 | 1 | 1 GB | 12 GB | Orthanc, DICOMweb, nginx |
| 3 | `portal01` | VLAN 40 / VMnet14 | 10.10.40.10 | 1 | 768 MB | 8 GB | nginx reverse proxy |
| 4 | `lin-client` | VLAN 50 / VMnet15 first | 10.10.50.60 | 1 | 512 MB | 8 GB | Test client, one NIC, re-homed per scenario |
| 5 | `siem01` | VLAN 60 / VMnet16 | 10.10.60.21 | 2 | 4 GB | 24 GB | Ansible control node; the SIEM itself is built by the SIEM workstream |

`lin-client` is deliberately single-homed and re-addressed per scenario: 10.10.50.60 on VLAN 50 for the
guest-segmentation test, 10.10.60.150 on VLAN 60 for the SSH test, 10.10.30.60 on VLAN 30 for the DICOM
test. That is a documented lab simplification, not a design choice.

# 3. The installer, prompt by prompt

Boot the ISO and answer:

| Prompt | Answer |
|---|---|
| Language / keyboard | English, your layout |
| Type of install | Ubuntu Server (not the minimized image) |
| Network | Leave DHCP for now; the static address is set in section 4 immediately after first boot |
| Proxy | None |
| Ubuntu archive mirror | Default, from your country |
| Guided storage | Use the entire disk, default LVM layout, no separate swap partition |
| Storage confirmation | Accept, then confirm the destructive action on the named disk only |
| Profile | Your name, server name = the hostname from the table, username `opsadmin`, a password from the vault |
| Ubuntu Pro | Skip |
| SSH | **Install OpenSSH server: yes** |
| Featured snaps | **Select none** |
| Reboot | Reboot and remove the ISO from the virtual CD |

Repeat for each host, changing only the server name. Do not install snaps: the runbook installs
everything from the archive, and a snap-based nginx or a snap-only tool would change paths that later
steps assume.

# 4. First boot, every host

Log in as `opsadmin` and do these four things in this order. Each one is a checkpoint: if it fails, stop
and fix it before the next host, because a wrong address or a wrong clock will break the domain join and
the logs later.

**4.1 Static address.** Create `/etc/netplan/01-static.yaml` (mode 600), with the interface name from
`ip -br link`:

```yaml
network:
  version: 2
  ethernets:
    ens160:
      addresses: [10.10.70.21/24]          # per host, from the table
      routes:
        - to: default
          via: 10.10.70.1                  # per host: the pfSense interface of that VLAN
      nameservers:
        addresses: [10.10.70.11, 10.10.70.12]   # emr01 only; other hosts use their VLAN gateway
        search: [nilecare.local]
```

```bash
sudo chmod 600 /etc/netplan/01-static.yaml
sudo netplan apply
ip -br addr show        # CHECKPOINT: the address from the table, nothing else
ping -c 2 10.10.70.1    # CHECKPOINT: the gateway answers
```

**4.2 Time.** `sudo timedatectl set-timezone Africa/Cairo`, then point chrony at `10.10.70.11` on
`emr01` and at the local pfSense interface on the other hosts. Kerberos rejects a host whose clock is
more than five minutes out, so this is not cosmetic.

**4.3 Updates and base packages.**

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y chrony vim curl unzip ufw fail2ban apparmor auditd rsyslog needrestart lynis
sudo systemctl restart chrony
timedatectl status      # CHECKPOINT: the timezone and a synchronised clock
```

**4.4 Lynis baseline, before any hardening.**

```bash
sudo lynis audit system --quick | sudo tee /root/lynis-before.txt
sudo grep -i 'hardening index' /root/lynis-before.txt
```

CHECKPOINT: you have a number. Write it down for this host; Chapter 7 compares it with the post-hardening
run, and without the baseline there is nothing to compare.

# 5. Host by host

## 5.1 `emr01` - OpenEMR and MariaDB

**Packages.**

```bash
sudo apt install -y nginx mariadb-server php8.3-fpm php8.3-mysql php8.3-xml php8.3-mbstring \
  php8.3-gd php8.3-curl php8.3-zip php8.3-intl php8.3-soap php8.3-ldap ghostscript
sudo mysql_secure_installation
```

CHECKPOINT: `systemctl status nginx mariadb php8.3-fpm` shows all three active. If PHP packages are not
found, run `apt-cache policy php8.3-fpm` and record what the archive offers on your point release before
changing anything.

**Database and application account.**

```sql
CREATE DATABASE openemr CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'openemr'@'localhost' IDENTIFIED BY '<from the vault>';
GRANT ALL ON openemr.* TO 'openemr'@'localhost';
```

**OpenEMR 7.0.2.** The release archive is 209,854,194 bytes and is published by the project on
SourceForge:

```bash
cd /tmp
curl -L -o openemr.tar.gz 'https://sourceforge.net/projects/openemr/files/OpenEMR%20Current/7.0.2/openemr-7.0.2.tar.gz/download'
tar xzf openemr.tar.gz -C /var/www/html/
sudo mv /var/www/html/openemr-* /var/www/html/openemr
sudo chown -R www-data:www-data /var/www/html/openemr
sudo mkdir -p /var/www/html/openemr/sites/default/documents/{customizations,letter_templates,collected_rules}
sudo chown -R www-data:www-data /var/www/html/openemr/sites/default
```

**TLS.**

```bash
sudo mkdir -p /etc/nginx/ssl && cd /etc/nginx/ssl
sudo openssl req -x509 -nodes -days 825 -newkey rsa:2048 \
  -keyout emr01.key -out emr01.crt \
  -subj "/CN=emr01.nilecare.local/O=NileCare Lab/C=EG"
sudo chmod 600 emr01.key
```

nginx site: listen 443 with TLS 1.2 and 1.3, redirect 80 to 443, root `/var/www/html/openemr`, PHP
proxied to `unix:/run/php/php8.3-fpm.sock`, and a deny rule for `.env`, `.sql` and `.conf`. The full
file is in `report/B-runbooks/B5-linux.md` section 2.2; copy it rather than retyping it.

```bash
sudo ln -s /etc/nginx/sites-available/openemr.conf /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
```

CHECKPOINT: open `https://10.10.70.21`, accept the self-signed certificate, and the OpenEMR setup wizard
appears. Complete it with database `openemr`, the local account, and an admin password from the vault;
then delete `setup.php` as the wizard instructs.

**Audit log.**

```bash
sudo mkdir -p /var/log/openemr
sudo chown www-data:www-data /var/log/openemr && sudo chmod 750 /var/log/openemr
```

Then in OpenEMR enable Audit Logging and User Tracking and set the log path to
`/var/log/openemr/audit.log`. CHECKPOINT: open one record, then
`sudo tail /var/log/openemr/audit.log` and see the event.

**Clinical data.** Copy the CSV folder to the host and load it:

```bash
scp -r team/data/synthea/csv opsadmin@10.10.70.21:/tmp/synthea-csv
ssh opsadmin@10.10.70.21
sudo bash /tmp/import-gate3.sh emr /tmp/synthea-csv
```

CHECKPOINT: the script prints one row count per table and a total, and writes
`gate3-import-results.txt`. That file is the evidence for the import; keep it.

**Replication source.** Set `server_id = 1`, `log_bin`, `binlog_format = ROW` and
`binlog_do_db = openemr` in `/etc/mysql/mariadb.conf.d/60-replication.cnf`, restart MariaDB, then:

```bash
sudo mariadb -e "SHOW BINARY LOG STATUS\G"
```

CHECKPOINT: a file name and position are printed. Record them; the replica configuration in Chapter 8
needs them. Do not open TCP 3306 to anything except the DR replica address.

## 5.2 `pacs01` - Orthanc with DICOMweb

```bash
sudo apt install -y orthanc orthanc-dicomweb nginx dcmtk
sudo cp /etc/orthanc/orthanc.json /etc/orthanc/orthanc.json.orig
```

The archive in Ubuntu 24.04 ships Orthanc 1.12.2 and the DICOMweb plugin 1.16; confirm with
`apt policy orthanc orthanc-dicomweb` and record the versions you actually get.

Edit `/etc/orthanc/orthanc.json`: `"Name": "NileCare-PACS"`, `"DicomPort": 4242`, `"HttpPort": 8042`,
`"DicomAet": "NILE-PACS"`, `"RemoteAET": { "MOD-SIM": true }`, `"AuthenticationEnabled": true`,
`"DicomWeb": { "Enable": true, "StowModules": ["dicom-web"] }`.

TCP 4242, not 104: that decision is recorded in the decision register, and the runbook and the tests use
it consistently.

TLS: nginx on 443 proxying to `127.0.0.1:8042`, certificate generated the same way as on `emr01`.

```bash
sudo nginx -t && sudo systemctl reload nginx && sudo systemctl restart orthanc
```

CHECKPOINT: `curl -k -u radiology:<vault> https://10.10.30.21/statistics` returns JSON. An empty
archive still returns counts of zero, which is the correct first-boot answer.

**Import the images.**

```bash
scp -r team/data/dicom opsadmin@10.10.30.21:/tmp/dicom
ssh opsadmin@10.10.30.21
unzip -o /tmp/dicom/series-1.zip -d /tmp/dicom/s1 && unzip -o /tmp/dicom/series-2.zip -d /tmp/dicom/s2
ORTHANC_USER=radiology ORTHANC_PASS='<vault>' sudo -E bash /tmp/import-gate3.sh pacs /tmp/dicom
```

CHECKPOINT: the script reports 58 uploaded images, no failures, and then the archive's own statistics
showing 2 series and 58 instances. Those numbers are the evidence.

## 5.3 `portal01` - the DMZ reverse proxy

```bash
sudo apt install -y nginx
```

One site: listen 443 with TLS, `location /portal/` proxying to `https://10.10.70.21/portal/`, and an
explicit `return 403` for `/interface` and `/adminer`. Certificate generated as before, CN
`portal01.nilecare.local`.

```bash
sudo nginx -t && sudo systemctl reload nginx
```

CHECKPOINT:

```bash
curl -k -I https://10.10.40.10/portal/     # expect 200 or a redirect to the portal login
curl -k -I https://10.10.40.10/interface   # expect 403
```

Save both outputs.

## 5.4 `lin-client` - the test client

```bash
sudo apt install -y dcmtk curl
```

CHECKPOINT: `echoscu -aet MOD-SIM -aec NILE-PACS 10.10.30.21 4242` succeeds once the client is re-homed
to VLAN 30 at 10.10.30.60. On another VLAN it must fail, and that failure is itself evidence for the
segmentation scenario.

## 5.5 `siem01` - the Ansible control node

The SIEM host is built by the SIEM workstream; this section adds the control node to it.

```bash
sudo apt install -y ansible-core sshpass python3-pip
sudo mkdir -p /opt/nilecare/{playbooks,group_vars,host_vars,files}
```

Copy the Ansible folder committed in this repository (the `ansible/` directory under `team/`) into `/opt/nilecare/`, or clone the repository there, then:

```bash
cd /opt/nilecare
ansible --version
ansible all -m ping
```

CHECKPOINT: every Linux host answers `pong`. A host that does not is a key, address or firewall problem,
and it will fail every later step, so fix it here.

Then the playbooks, in this order, one at a time, reading the output before the next:

```bash
ansible-playbook playbooks/users.yml --syntax-check && ansible-playbook playbooks/users.yml
ansible-playbook playbooks/hardening.yml --syntax-check && ansible-playbook playbooks/hardening.yml
ansible-playbook playbooks/packages.yml --syntax-check && ansible-playbook playbooks/packages.yml
ansible-playbook playbooks/rsyslog.yml --syntax-check && ansible-playbook playbooks/rsyslog.yml
```

`wazuh-agent.yml` belongs to Gate 5 and is not run here. Save the output of each run as
`ansible-<name>.log`; the `--syntax-check` line and the `PLAY RECAP` block are the two lines that
matter, and the recap is what proves a run actually happened.

CHECKPOINT after hardening: `sudo lynis audit system --quick | sudo tee /root/lynis-after.txt` on each
host. Before and after numbers are the Chapter 7 result.

# 6. Order, and the checkpoint at each step

| Step | What | Checkpoint before moving on |
|---|---|---|
| 1 | Create the five VMs | Each boots to the installer |
| 2 | Install Ubuntu on all five | `ip -br addr` shows the address from the table |
| 3 | Static address, time, updates, Lynis baseline | Gateway answers, clock synchronised, baseline number recorded |
| 4 | `emr01` web stack and OpenEMR | Setup wizard reachable over HTTPS |
| 5 | `emr01` audit log and data import | Row counts printed and saved |
| 6 | `emr01` replication source | Binary log file and position printed |
| 7 | `pacs01` Orthanc and TLS | `/statistics` returns JSON |
| 8 | `pacs01` image import | 58 images, 2 series, no failures |
| 9 | `portal01` proxy | `/portal/` answers, `/interface` returns 403 |
| 10 | `lin-client` DICOM tools | C-ECHO succeeds on VLAN 30 |
| 11 | `siem01` Ansible | `ansible all -m ping` returns pong from every host |
| 12 | Playbooks, in order | Each `PLAY RECAP` has no failed task |
| 13 | Lynis after hardening | A second number per host |

Do not skip ahead on a failed checkpoint. Every later step in this kit assumes the previous one worked,
and a build that half-works produces evidence that cannot be used.

# 7. The two things that need you at the keyboard

**7.1 Registering the ten patients in OpenEMR.** The raw CSV load puts the data in the database, but the
demonstration needs records a clinician can open in the application. The registration list is generated
from the real export:

```bash
bash team/data/import-gate3.sh patients team/data/synthea/csv
```

It prints ten rows: `PAT-VIP-001` first, then `PAT-0002` to `PAT-0010`, each with the Synthea UUID, first
name, last name, gender and birth date. Enter them in OpenEMR, take a screenshot of the patient list, and
keep it. `PAT-VIP-001` is the record the VIP-access scenario uses, so it must exist with that exact
identifier.

**7.2 The DICOM test with screenshots.** From `lin-client` re-homed to VLAN 30:

```bash
echoscu  -aet MOD-SIM -aec NILE-PACS 10.10.30.21 4242
findscu  -aet MOD-SIM -aec NILE-PACS 10.10.30.21 4242 -P -k QueryRetrieveLevel=STUDY
storescu -aet MOD-SIM -aec NILE-PACS 10.10.30.21 4242 <one-series-image>.dcm
```

Capture the terminal output of each and a screenshot of the study visible in the Orthanc web interface
over TLS. Four images are expected: C-ECHO, C-FIND, C-STORE and the study read-back. If a command fails,
keep the failure text: a documented failure is usable evidence, an edited transcript is not.

# 8. The Gate 3 import, and what to send back

The import is two commands, both already covered above: `import-gate3.sh emr` on `emr01` and
`import-gate3.sh pacs` against `pacs01`. What matters is that the output is kept, because the report
takes its numbers from those files and from nothing else.

Send back:

- `gate3-import-results.txt` from `emr01` and from the PACS import
- `lynis-before.txt` and `lynis-after.txt` per host
- `ansible-<name>.log` per playbook, with the `PLAY RECAP` block intact
- `curl` output for the portal (200 and 403) and for `/statistics`
- the four DICOM captures and the OpenEMR patient-list screenshot
- `apt policy` output for nginx, MariaDB, PHP, Orthanc and ansible-core, so the version table is real

# 9. What needs confirmation rather than guessing

These are the points where the kit says "check this" instead of asserting a value, and they are here on
purpose:

1. **PHP and MariaDB versions on your point release.** The Ubuntu archive carries PHP 8.3 and MariaDB for
   24.04, but the exact package versions depend on which point release you install and on the current
   archive state. `apt policy php8.3-fpm mariadb-server` gives the answer; do not take a number from this
   document.
2. **Orthanc versions.** The archive carries Orthanc 1.12.2 and DICOMweb 1.16 at the time of writing.
   Confirm with `apt policy` and record what you get.
3. **The `lin-client` interface name.** `ens160` is the common name on VMware guests, but confirm with
   `ip -br link` before writing the netplan file.
4. **The OpenEMR download size.** 209,854,194 bytes at the time of writing; SourceForge can serve a
   slightly different archive after an upstream rebuild, so compare the size after downloading.
5. **Whether `ansible all -m ping` reaches every host on the first try.** SSH keys, the management-only
   SSH rule and the host firewall all have to agree. If a host fails, the fix is in the inventory or the
   key, not in the playbook.

# 10. What this kit does not build

The domain controllers, the firewall, the Windows client and the cloud DR site are outside this kit and
belong to the Windows, firewall and cloud runbooks. The SIEM itself, including the Wazuh manager, is the
SIEM workstream's build; this kit only adds the Ansible control node to that host. The domain join in
Chapter 5 section 5.5 cannot be done before Gate 2 exists, and the replication in Chapter 8 cannot be
done before the IPsec tunnel exists, so both are written as steps that follow those gates rather than as
steps in this sequence.
