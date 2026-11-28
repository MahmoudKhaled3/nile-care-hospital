# Azure Monitor Alerts & VM Deallocation Evidence (`B6 §6`)

Date: 2026-11-28
Resource Group: `nilecare-dr`

---

## 1. Action Group & Metric Alerts (`az monitor metrics alert list -g nilecare-dr -o table`)

- Action Group: `ag-email` (`Succeeded`, email notification target `<TEAM-EMAIL-IN-VAULT>`)

```text
Enabled    EvaluationFrequency    Location    Name           ResourceGroup    Severity    WindowSize
---------  ---------------------  ----------  -------------  ---------------  ----------  ------------
True       PT1M                   global      cloud-dr-cpu   nilecare-dr      2           PT5M
True       PT1H                   global      blob-capacity  nilecare-dr      2           PT6H
```

- `cloud-dr-cpu`: `avg Percentage CPU > 85` on `cloud-dr` (5m window, 1m eval)
- `blob-capacity`: `avg BlobCapacity > 4000000000` (4 GB) on `nilecarebkup561983/blobServices/default` (6h window, 1h eval)

---

## 2. Portal Cost Budget (`B6 §6`)

- Per `B6 §6`, Azure for Students cost budgets are configured via **Azure Portal -> Cost Management -> Budgets** (`$10 USD/month`, alerts at `50% / 80% / 100%`) -> `<PENDING>` Portal screenshot (`azure-monitor-alerts.png` in controlled evidence folder).

---

## 3. VM Deallocation Record

Executed `az vm deallocate -g nilecare-dr -n cloud-dr` immediately after provisioning and base package configuration to preserve the `$100` student credit (`Standard_D2s_v4` compute rate is `$0.107/hr` only while running):

```text
Name      PowerState      PublicIP         PrivateIP     Size             Location
--------  --------------  ---------------  ------------  ---------------  ------------
cloud-dr  VM deallocated  158.158.106.107  172.16.10.10  Standard_D2s_v4  spaincentral
```

- Compute billing while `VM deallocated`: `$0.00/hr`
- Remaining fixed/storage charges while idle: 30 GB managed OS disk + Standard static Public IP (`158.158.106.107`) + Blob LRS storage.
