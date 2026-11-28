# Azure Blob Storage & Immutability Evidence (`B6 §5`)

Date: 2026-11-28
Storage Account: `nilecarebkup561983`
Resource Group: `nilecare-dr`
Location: `spaincentral`

---

## 1. Storage Account Security & Versioning

Verified via `az storage account show` & `az storage account blob-service-properties show`:

```text
Name                Location      Sku           HttpsOnly    MinTls    ImmutableWithVersioning
------------------  ------------  ------------  -----------  --------  -------------------------
nilecarebkup561983  spaincentral  Standard_LRS  True         TLS1_2    True

IsVersioningEnabled    Name     ResourceGroup
---------------------  -------  ---------------
True                   default  nilecare-dr
```

- `AllowBlobPublicAccess`: `False`
- Container `backups`: created with `--public-access off`

---

## 2. Container Immutability (WORM) Policy

Verified via `az storage container immutability-policy show --account-name nilecarebkup561983 --container-name backups --resource-group nilecare-dr -o table`:

```text
ImmutabilityPeriodSinceCreationInDays    Name     ResourceGroup    State
---------------------------------------  -------  ---------------  --------
365                                      default  nilecare-dr      Unlocked
```

- Retention period: **365 days**
- State: `Unlocked` (per `B6 §5`, ready to lock after Gate 6 validation test)

---

## 3. Lifecycle Policy

Applied via `az storage account management-policy create`:
- Policy: `DefaultManagementPolicy` (`LastModifiedTime`: `2026-11-28T17:43:13Z`)
- Rule `cleanup`: deletes `blockBlob` objects under `backups/scratch` after `30` days; protected immutable backups remain untouched.

---

## 4. Restic Backup Destination (Pending Gate 6 / `B8`)

- Target repository URL: `azure:backups:/emr01` (plus `/dc02`, `/pacs01` per B8)
- Storage key and `RESTIC_PASSWORD` remain outside GitHub (`<SET-IN-VAULT>` / `/etc/nilecare/backup.env` on backup hosts).
- Portal screenshot `blob-immutability-policy.png` to be stored in controlled local evidence folder (`<PENDING>`).
