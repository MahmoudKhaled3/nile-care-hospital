# Chapter 5 - Linux server implementation

Owner: Mahmoud Khaled. Date: 2026-12-12. Text is ready to paste into the template chapter.

State at the time of writing: the four Linux hosts were built on a staging network and the services
described below were installed there. Nothing in this chapter has been reproduced on the final lab,
and the automation layer has not executed at all. Where a value depends on a run that has not
happened, it appears as `<PENDING>` with the command that produces it, and the evidence register at
the end of the chapter names the file that is still missing. That distinction is deliberate: a
command that is written but not executed is a plan, and the chapter says so.

---

## 5.1 Base build

Four hosts run Ubuntu Server 24.04.3 LTS, installed from the official image
(`ubuntu-24.04.3-live-server-amd64.iso`, 3,303,444,480 bytes, SHA-256 `c3514bf0…744b` checked against
the published `SHA256SUMS`), with the default LVM layout, the OpenSSH server enabled and no snaps.

| Host | Role | Address | vCPU / RAM / disk | Network |
|---|---|---|---|---|
| `emr01` | OpenEMR and MariaDB | 10.10.70.21 | 2 / 2 GB / 16 GB | VMnet17, VLAN 70 servers |
| `pacs01` | Orthanc and DICOMweb | 10.10.30.21 | 1 / 1 GB / 12 GB | VMnet13, VLAN 30 medical |
| `portal01` | Patient portal reverse proxy | 10.10.40.10 | 1 / 768 MB / 8 GB | VMnet14, VLAN 40 DMZ |
| `lin-client` | Test client, re-homed per scenario | 10.10.50.60 / 10.10.60.150 / 10.10.30.60 | 1 / 512 MB / 8 GB | VMnet15, 16 or 13 |
| `siem01` | Wazuh manager and Ansible control node | 10.10.60.21 | 2 / 4 GB / 24 GB | VMnet16, VLAN 60 management |

Addressing is static through netplan, with the domain controllers as resolvers on `emr01` and the
firewall interface of each segment as the resolver elsewhere. Time comes from `dc01` on `emr01` and
from the local pfSense interface on the other hosts, so that log timestamps and Kerberos tickets stay
within the tolerance the domain requires.

The base build installs `chrony`, `ufw`, `fail2ban`, `apparmor`, `auditd`, `rsyslog`, `lynis` and
`unattended-upgrades`, and takes a Lynis baseline **before** any hardening, because the hardening
result in Chapter 7 is a comparison and a comparison needs a starting value:

```bash
lynis audit system --quick | tee /root/lynis-before.txt
```

Baseline index per host: `<PENDING>`, from `/root/lynis-before.txt` on each of `emr01`, `pacs01` and
`portal01`. The staged siem01 build reported an index of 64 before hardening; that is the SIEM host,
not these three, and it is recorded separately in Chapter 9.

Package versions actually installed: `<PENDING>`, from `apt policy <package>` on each host, recorded in
`team/linux-build-notes.md`. The design pins OpenEMR 7.0.2, PHP 8.3 and the Ubuntu archive versions of
nginx, MariaDB and Orthanc; the installed versions must match the design or the difference must be
explained.

## 5.2 `emr01` - the electronic medical record

### 5.2.1 Web stack and database

OpenEMR 7.0.2 runs under nginx with PHP-FPM 8.3 and a local MariaDB instance. The database is created
before the web installer runs, and the application account is local to the host:

```sql
CREATE DATABASE openemr CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'openemr'@'localhost' IDENTIFIED BY '<SET-IN-VAULT>';
GRANT ALL ON openemr.* TO 'openemr'@'localhost';
```

`mysql_secure_installation` removes anonymous accounts and the test database and disallows remote root
login. The web installer is then run once over HTTPS, and `setup.php` is deleted afterwards, which the
installer itself instructs.

### 5.2.2 TLS

The lab issues its own certificate rather than relying on a public authority, because the hostnames are
internal and no public authority can validate them:

```bash
openssl req -x509 -nodes -days 825 -newkey rsa:2048 \
  -keyout /etc/nginx/ssl/emr01.key -out /etc/nginx/ssl/emr01.crt \
  -subj "/CN=emr01.nilecare.local/O=NileCare Lab/C=EG"
```

nginx terminates TLS 1.2 and 1.3, redirects port 80 to 443, refuses `.env`, `.sql` and `.conf` files,
and proxies PHP to the FPM socket. The OpenEMR directories that the application must write to are
allowed explicitly and are watched by the file-integrity monitoring in Chapter 7, which is why they can
be writable without becoming a blind spot.

Evidence: `fig-5.1-openemr-login-https.png`, the login page over TLS. `<PENDING>` until captured.

### 5.2.3 Audit logging

Clinical access has to be recorded somewhere a SIEM can read it, so OpenEMR writes its audit trail to a
file as well as to the database:

```bash
mkdir -p /var/log/openemr && chown www-data:www-data /var/log/openemr && chmod 750 /var/log/openemr
```

with a logrotate rule (weekly, eight rotations, compressed). Audit logging and user tracking are
enabled in the application, and the log path is set to `/var/log/openemr/audit.log`. The check is
direct: open one patient record as a user and confirm the event appears in the file.

Audit line observed: `<PENDING>`, from `tail /var/log/openemr/audit.log` after a record access.

### 5.2.4 Clinical data

The record set is synthetic and comes from the project's own generated dataset, not from a manual
entry exercise: Synthea v4.0.0 with seed `20261212` produced ten patients and 18 CSV tables, and the
files are committed with their hashes in `team/data/`.

The CSVs are loaded into a `synthea_raw` schema so that the provenance is visible in the database
itself: every table is created with the column count of its CSV header, and each row is loaded as
text, with no interpretation or cleaning. `team/data/import-gate3.sh emr <csv-dir>` performs the load
and prints the row count per table, which is the number this section reports.

Rows loaded per table: `<PENDING>`, from `team/data/import-gate3.sh emr` on `emr01`, written to
`gate3-import-results.txt`. The expected counts from the files themselves are 10 patients, 320
encounters, 4,103 observations, 263 conditions, 704 procedures and 89 medications; the observed counts
replace them once the script has run.

Ten patients are then registered in OpenEMR itself, because the demonstration needs records a clinician
can open: `PAT-VIP-001` first, then `PAT-0002` to `PAT-0010`, with demographic data taken from the
Synthea export. `team/data/import-gate3.sh patients <csv-dir>` prints that registration list from the
real file.

Registration evidence: `<PENDING>`, screenshot of the OpenEMR patient list.

The simplification is stated rather than hidden: the CSVs are loaded as raw text and the ten
demonstration patients are registered through the application, rather than through a full HL7 or FHIR
pipeline from Synthea into OpenEMR. That pipeline is recorded as future work in section 11.4.

### 5.2.5 Replication source

`emr01` is the source of the EMR replication that the disaster-recovery site consumes in Chapter 6 and
Chapter 8. The configuration sets a server identifier, row-based binary logging limited to the
`openemr` schema, and a replication account that only the cloud replica address may use:

```ini
[mariadb]
server_id        = 1
log_bin          = /var/log/mysql/mariadb-bin
binlog_format    = ROW
binlog_do_db     = openemr
bind_address     = 0.0.0.0
```

The firewall rule that permits TCP 3306 is scoped to the replica's address (`172.16.10.10`) in both
directions, so the database port is not open to the lab at large.

Binary log position: `<PENDING>`, from `SHOW BINARY LOG STATUS`. Replication itself is not configured
in this chapter; it belongs to Chapter 8, and it cannot start before the IPsec tunnel exists.

## 5.3 `pacs01` - the image archive

Orthanc and its DICOMweb plugin are installed from the Ubuntu 24.04 archive, with `dcmtk` for the
command-line DICOM tests. The port decision is recorded: DICOM listens on **TCP 4242**, not the
IANA-standard 104, because 4242 is unprivileged and is the port the executed staging tests used, and
the deviation is stated in the decision register rather than left implicit.

The configuration sets the archive name `NileCare-PACS`, an AE-title allow-list that admits only the
simulated modality `MOD-SIM`, authentication on the HTTP interface, DICOMweb with STOW enabled, and
TLS terminated by nginx on 443 with Orthanc listening on 8042 behind it.

```bash
storescu -aet MOD-SIM -aec NILE-PACS 10.10.30.21 4242 <series>.dcm
```

The DICOM tests reported from staging are C-ECHO, C-FIND, C-STORE and a study read-back, all on 4242,
from `lin-client` re-homed to VLAN 30. They passed at staging level; the captured output is still
`<PENDING>`, so the maturity stays `STAGED` until the same tests run on the final lab.

Images to import: the two LungCT-Diagnosis series in `team/data/`, 58 images, uploaded either through
the web interface over TLS or with `team/data/import-gate3.sh pacs <dir>`, which posts each file to
`/dicom-web/studies` and then reads the archive's own `/statistics` for the count. Images imported and
studies stored: `<PENDING>`, from that statistics call.

`pacs01` is not joined to the domain. Its only identity is the Orthanc application credential held in
the vault, which is what the design intends: a medical device host inside VLAN 30 should not carry a
domain account it does not need.

## 5.4 `portal01` - the patient portal in the DMZ

`portal01` is a reverse proxy and nothing else. It publishes exactly one path, `/portal/`, and blocks
the staff paths `/interface` and `/adminer` with an explicit deny rather than by accident of routing,
so that the DMZ host cannot become a second door into the application.

The proxy forwards to `emr01` on 443 with the Host header preserved, and the TLS certificate is issued
the same way as on `emr01`. Only this host has an interface reachable from outside the lab, which is
the reason the portal sits in its own segment instead of sharing the server VLAN.

Verification: `<PENDING>`, from `curl -I https://10.10.40.10/portal/` (expected 200) and
`curl -I https://10.10.40.10/interface` (expected 403). Both outputs belong in the evidence folder.

## 5.5 Directory integration on `emr01`

`emr01` joins `nilecare.local` through `realmd` and SSSD, and login is restricted to the
`GRP-IT-Admins` group by an SSSD access filter as well as by `AllowGroups` in the SSH configuration, so
two independent controls have to agree before an account can open a shell.

```bash
realm discover nilecare.local
realm join nilecare.local -U administrator
realm permit -g GRP-IT-Admins
id adm.it1
```

A sudo rule for `%GRP-IT-Admins` is installed with mode 440, and password authentication for SSH is
left enabled only until key login is proven by hand, after which it is disabled.

The join depends on Gate 2: the domain, the organisational units and the group have to exist first. It
has not been performed, so this section reports the configuration and the check, not a result.
Evidence: `fig-5.2-domain-user-login-linux.png`, an SSH session as `adm.it1` followed by `sudo -v`.
`<PENDING>`.

## 5.6 Radiology share on `pacs01`

The radiology share is authorised through the Active Directory group `GRP-Radiology`; no local Linux
account is created for it, because a local account would contradict the identity design and would not
survive the domain join. Samba is configured with `valid users = @GRP-Radiology`, the directory is
group-owned with the set-group bit so new files inherit the group, and the share is not enabled until
the group exists and the host is joined.

```ini
[radiology-reports]
  path = /srv/samba/radiology
  valid users = @GRP-Radiology
  read only = no
  create mask = 0660
```

Access from the clinical VLAN is blocked by the firewall by design: reports are read from the file
server shares, and `pacs01` SMB traffic stays inside VLAN 30. That asymmetry is intentional and is
recorded in the inter-VLAN matrix rather than being an omission.

Share state: not created. `smbclient -L` output: `<PENDING>`.

## 5.7 Automation

Ansible runs from the control node on `siem01`, which the SIEM workstream provides as a base image.
The repository holds five playbooks and per-host variables:

| Playbook | What it does |
|---|---|
| `users.yml` | Creates the operations account, installs its key and disables password authentication |
| `hardening.yml` | Applies sysctl settings, the SSH hardening drop-in, UFW rules from host variables and a default deny, and enables Fail2ban and AppArmor |
| `packages.yml` | Installs the package set each host needs |
| `rsyslog.yml` | Points every host at the SIEM collector |
| `wazuh-agent.yml` | Installs the agent and registers it with the manager, to be used at Gate 5 |

The inventory separates Linux servers, Linux clients and Windows hosts, with the Windows connection
using WinRM on 5985 inside the segmented lab; the design records that production requires 5986 with
TLS, and the limitation is repeated in section 11.3.

The automation layer has **not executed**. `ansible all -m ping` has not run, no syntax check output is
stored, and no playbook has touched a host. The evidence for this section is therefore
`<PENDING>`: `ansible all -m ping`, then `ansible-playbook --syntax-check` per playbook, then the real
run output per host, saved as `ansible-<name>.log`. Until those exist, Chapter 9 reports the Ansible
scenario as not executed, and the services described above are the result of manual staging work rather
than of the automation.

## 5.8 Central logging

Every Linux host forwards to the SIEM collector on `siem01`:

```bash
echo '*.* @@10.10.60.21:514' > /etc/rsyslog.d/90-forward-siem.conf
systemctl restart rsyslog
logger -t nilecare "test syslog forwarding"
```

The firewall permits exactly that flow from the server VLANs to `10.10.60.21` on UDP 514 and nothing
else, and the same collector receives the firewall and IDS events, so operating-system, firewall and
intrusion events land in one place.

Receipt is unverified: `siem01` was not reachable from the lab during the staging work, so the
sender-side test proves the client is configured and proves nothing about delivery. Delivery evidence
is `<PENDING>`, from `tcpdump -n -i any udp port 514` on `siem01` while the test message is sent.

---

## 5.9 Chapter summary

| Section | What exists | What is missing |
|---|---|---|
| 5.1 Base build | Four hosts built at staging level, addressing and time configured | Lynis baselines, package version table, reproduction on the final lab |
| 5.2 `emr01` | Web stack, TLS, audit path and replication source configured at staging level | Row counts, patient registration, binary log position, TLS and audit evidence |
| 5.3 `pacs01` | Orthanc with DICOMweb, AE allow-list and TLS configured; DICOM tests passed at staging level | Captured DICOM output, imported image count, configuration screenshot |
| 5.4 `portal01` | Reverse proxy with one published path and two blocked paths | The two `curl` results |
| 5.5 Directory | SSSD configuration and sudo rule written | The join itself, which waits on Gate 2 |
| 5.6 Radiology share | Samba configuration written | Group existence, join, share creation |
| 5.7 Automation | Five playbooks and an inventory written | Every run: ping, syntax check, execution |
| 5.8 Logging | Client configuration written | Delivery proof, which waits on `siem01` reachability |

## Evidence register (chapter 5)

| File | Content | State |
|---|---|---|
| `fig-5.1-openemr-login-https.png` | OpenEMR login over TLS | `<PENDING>` |
| `fig-5.2-domain-user-login-linux.png` | Domain user SSH and `sudo -v` on `emr01` | `<PENDING>` |
| `realm-sssd-output.png` | `realm list` and the SSSD configuration | `<PENDING>` |
| `ansible-playbooks-run.png` | Playbook run summary | `<PENDING>` |
| `orthanc-aet-config.png` | AE-title allow-list | `<PENDING>` |
| `lynis-before.txt` | Baseline index per host | `<PENDING>` |
| `gate3-import-results.txt` | Row counts from the EMR and PACS import | `<PENDING>` |
