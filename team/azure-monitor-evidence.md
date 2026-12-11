# Azure Monitor Alerts, Budget & VM Deallocation Evidence (`B6 §6`)

Date: 2026-11-28 (updated 2026-12-09)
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

## 2. Cost Budget (`B6 §6` — verified 2026-12-09)

Verified via Azure Consumption Budgets API (`Microsoft.Consumption/budgets`, `2026-12-09`):

```text
Name             Amount    TimeGrain    CurrentSpend
---------------  --------  -----------  ------------------
nilecare-budget  10.0      Monthly      2.5865682813440007
```

- Budget configured in Portal: `$10.00 USD / Monthly` (`50% / 80% / 100%` thresholds)
- Observed month-to-date spend as of `2026-12-09`: **`$2.59`** (fixed disk + Standard static Public IP + Blob LRS charges while VM stays deallocated; `$100` student credit remains healthy)
- Portal screenshots (`azure-monitor-alerts.png` for alerts/budget and `azure-student-credit.png` for `$100` student credit balance, stored in controlled local evidence folder outside GitHub): `<PENDING>`

---

## 3. VM Deallocation Record

Executed `az vm deallocate -g nilecare-dr -n cloud-dr` immediately after provisioning and confirmed still deallocated on `2026-12-09`:

```text
Name      PowerState      PublicIP         PrivateIP     Location      Size
--------  --------------  ---------------  ------------  ------------  ---------------
cloud-dr  VM deallocated  158.158.106.107  172.16.10.10  spaincentral  Standard_D2s_v4
```

- Compute billing while `VM deallocated`: `$0.00/hr`
- Remaining fixed/storage charges while idle: 30 GB managed OS disk + Standard static Public IP (`158.158.106.107`) + Blob LRS storage.
