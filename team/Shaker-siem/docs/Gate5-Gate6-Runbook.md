# Nile Care Hospital — Gate 5 & Gate 6 Execution Runbook (`siem01`)

**Owner:** Mahmed Shaker (`team/05-Mahmed-Shaker.md`)  
**Target Host:** `siem01` (`10.10.60.21/24` on `VMnet16`)  
**Status:** `READY FOR GATE 5` — **DO NOT RUN ON STAGING NAT VM**

---

## Part 1: Switch `siem01` Network to Final Lab (`VMnet16` / `10.10.60.21`)
*Run only after moving/cloning `siem01` to Mahmoud's final lab host and mapping NIC to `VMnet16`.*

1. Edit Netplan configuration:
```bash
sudo nano /etc/netplan/50-cloud-init.yaml
```

2. Set static IP (adjust gateway/DNS to match `A-design-package.md` if needed):
```yaml
network:
  version: 2
  ethernets:
    ens33:
      dhcp4: no
      addresses:
        - 10.10.60.21/24
      routes:
        - to: default
          via: 10.10.60.1
      nameservers:
        addresses: [10.10.70.11, 10.10.70.12]
```

3. Apply and verify:
```bash
sudo netplan apply && ip -4 addr show ens33 && ping -c 3 10.10.60.1
```

---

## Part 2: Enable Syslog Listener for `pfSense` & `Suricata` (Port 514)
*Run on `siem01` after `10.10.60.21` is active.*

1. Open `/var/ossec/etc/ossec.conf`:
```bash
sudo nano /var/ossec/etc/ossec.conf
```

2. Add both blocks inside `<ossec_config>`. Two listeners are needed: pfSense/Suricata sends syslog over UDP, and the Linux hosts forward over TCP because `team/youssef-linux/ansible/playbooks/rsyslog.yml` uses `*.* @@10.10.60.21:514` (`@@` is TCP). Add or remove source ranges only with the owner of that host.
```xml
<!-- pfSense / Suricata: UDP 514 from the pfSense VLAN 60 address only -->
<remote>
  <connection>syslog</connection>
  <port>514</port>
  <protocol>udp</protocol>
  <allowed-ips>10.10.60.1/32</allowed-ips>
  <local_ip>10.10.60.21</local_ip>
</remote>

<!-- Linux hosts (emr01, pacs01, portal01, lin-client): TCP 514 -->
<remote>
  <connection>syslog</connection>
  <port>514</port>
  <protocol>tcp</protocol>
  <allowed-ips>10.10.30.0/24,10.10.40.0/24,10.10.50.0/24,10.10.60.0/24,10.10.70.0/24</allowed-ips>
  <local_ip>10.10.60.21</local_ip>
</remote>
```

3. Validate, restart, and confirm both listeners are open (UDP and TCP):
```bash
sudo /var/ossec/bin/wazuh-analysisd -t && sudo systemctl restart wazuh-manager
sudo ss -ulnp | grep 514 && sudo ss -tlnp | grep 514
```

---

## Part 3: Wazuh Agent Enrollment Commands (`Gate 5`)

### A. Linux Servers (`emr01`, `pacs01`, `cloud-dr`) — Group: `linux-servers`
Run on each target Linux server:
```bash
sudo curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --dearmor -o /usr/share/keyrings/wazuh.gpg
sudo chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt-get update
sudo WAZUH_MANAGER="10.10.60.21" WAZUH_AGENT_GROUP="linux-servers" apt-get install -y wazuh-agent
sudo systemctl daemon-reload && sudo systemctl enable wazuh-agent && sudo systemctl start wazuh-agent
sudo systemctl is-active wazuh-agent
```

### B. Windows Workstations — Group: `windows-clients`
Run in **PowerShell (Run as Administrator)** on each Windows client:
```powershell
Invoke-WebRequest -Uri https://packages.wazuh.com/4.x/windows/wazuh-agent-4.9.2-1.msi -OutFile $env:tmp\wazuh-agent.msi
msiexec.exe /i $env:tmp\wazuh-agent.msi /q WAZUH_MANAGER='10.10.60.21' WAZUH_AGENT_GROUP='windows-clients'
NET START WazuhSvc
```

### C. Verify Enrolled Agents on `siem01`
```bash
sudo /var/ossec/bin/agent_control -l
```

---

## Part 4: Gate 5 Live Verification & Evidence Checklist
- [ ] Open `https://10.10.60.21` and verify all agents show **Active**.
- [ ] Capture `fig-7.2-wazuh-dashboard.png` (no secrets visible).
- [ ] Trigger VIP patient access (`PAT-VIP-001`) on `emr01` (OpenEMR) and confirm **Rule 100100** (`level 12`) appears in Wazuh Dashboard.
- [ ] Capture `wazuh-vip-alert.png` and log both in `Appendix-C-Evidence-Register.md`.
- [ ] Record `siem01` post-Ansible `lynis-after` score in `Chapter-9-Results-Tables.md`.

---

## Part 5: Gate 6 — Wazuh Configuration Backup (`/var/ossec/etc`)
*Run after Gate 5 configuration is finalized and stable.*

1. Create clean config backup archive (excluding sensitive keys if pushing to Git):
```bash
sudo tar -czvf /tmp/wazuh-etc-backup-$(date +%F).tar.gz /var/ossec/etc/ossec.conf /var/ossec/etc/rules/local_rules.xml /var/ossec/etc/decoders/local_decoder.xml /var/ossec/etc/shared/linux-servers/agent.conf
```

2. Push sanitized configs to the private GitHub repo and verify weekly `restic` snapshot includes `/var/ossec/etc`.
3. Capture `wazuh-config-backup.png` and update `Appendix-C-Evidence-Register.md`.
