# linux-build-notes.md - Youssef Al-Sayed

كل خطوة تتسجل بعد تنفيذها فعلاً. لا تكتب نتيجة لم تُجرَّب. الأسرار `<SET-IN-VAULT>`. حالة كل بند: `NOT RUN` / `STAGED` / `REPRODUCED` (على لاب Mahmoud) / `BLOCKED`.

## البيئة

| البند | القيمة |
|---|---|
| لاب Youssef: CPU | `<PENDING>` |
| RAM | 8 GB (حسب الفريق) |
| Free disk | `<PENDING>` |
| Virtualization مفعّل؟ | `<PENDING>` |
| برنامج الـVMs وإصداره | `<PENDING>` |
| OS الـhost | `<PENDING>` |
| الـISO | `ubuntu-24.04.3-live-server-amd64.iso` |
| SHA256 المحسوب | `<PENDING>` |
| تطابق مع المسجل في B5 (`c3514bf0...744b`، 3,303,444,480 byte)؟ | `<PENDING>` |

## إصدارات الحزم (تُملأ من `apt policy` / `--version`)

| الحزمة | الإصدار | المصدر | الهوست |
|---|---|---|---|
| Ubuntu | 24.04.3 | ISO رسمي | الكل |
| OpenEMR | `<PENDING>` (المخطط 7.0.2) | SourceForge | emr01 |
| MariaDB | `<PENDING>` | apt | emr01 |
| PHP-FPM | `<PENDING>` (المخطط 8.3) | apt | emr01 |
| nginx | `<PENDING>` | apt | emr01, pacs01, portal01 |
| Orthanc / DICOMweb | `<PENDING>` | apt | pacs01 |
| ansible-core | `<PENDING>` | apt (siem01) | siem01 |
| Wazuh agent | `<PENDING>` (لا يتجاوز إصدار الـmanager) | packages.wazuh.com | linux hosts |

## سجل الخطوات

قالب لكل خطوة: الأمر، المخرجات المختصرة (بعد إخفاء الأسرار)، الخطأ، الحل، الحالة.

### 0. ISO
| الأمر | المخرجات | الخطأ / الحل | الحالة |
|---|---|---|---|
| `sha256sum ubuntu-24.04.3-live-server-amd64.iso` | `<PENDING>` | | NOT RUN |

### 1. emr01 (10.10.70.21, VMnet17 في التصميم)
| الخطوة (B5) | الأمر | المخرجات | الخطأ / الحل | الحالة |
|---|---|---|---|---|
| إنشاء VM: 2 vCPU / 2 GB / 16 GB | - | `<PENDING>` | | NOT RUN |
| تثبيت Ubuntu (LVM، OpenSSH، بدون snaps) | - | | | NOT RUN |
| netplan: `10.10.70.21/24` gw `10.10.70.1` DNS `10.10.70.11,10.10.70.12` | `ip -br a` | `<PENDING>` | | NOT RUN |
| timezone + chrony (مصدر `10.10.70.11`) | `chronyc sources` | `<PENDING>` | | NOT RUN |
| حزم أساسية | `apt install ...` | `<PENDING>` | | NOT RUN |
| lynis baseline قبل الـhardening | `lynis audit system --quick` | hardening index `<PENDING>` | | NOT RUN |
| nginx + PHP + MariaDB (§2.1) | | | | NOT RUN |
| OpenEMR + TLS (§2.2) | | `fig-5.1-openemr-login-https.png` | | NOT RUN |
| Audit log (§2.3) | | | | NOT RUN |
| Synthea import (§2.4) | | manifest `team/data/data-manifest.md` جاهز | | NOT RUN |
| Replication source (§2.5) | `SHOW BINARY LOG STATUS` | File/Position `<PENDING>` | | NOT RUN |

### 2. pacs01 (10.10.30.21, VMnet13)
نفس القالب. منفذ DICOM محسوم: **TCP 4242** (`D-01`، 2026-12-11). المعيار 104، والتنفيذ على 4242، وB5 اتحدث فيه `orthanc.json` ومثال `storescu`.

### 3. portal01 (10.10.40.10, VMnet14)
نفس القالب.

### 4. lin-client
Ubuntu minimal، NIC واحدة. عنوانه حسب الـhoming: VLAN 30 = `10.10.30.60`، VLAN 50 = `10.10.50.60`، VLAN 60 = `10.10.60.150`. حدّث `host_vars/lin-client.yml` قبل كل re-homing.

### 5. Ansible (من siem01)
| الخطوة | الأمر | المخرجات | الخطأ / الحل | الحالة |
|---|---|---|---|---|
| تثبيت collections | `ansible-galaxy collection install -r requirements.yml` | `<PENDING>` | | NOT RUN |
| `ansible all -m ping` | | `<PENDING>` | | NOT RUN |
| syntax-check لكل playbook | `ansible-playbook playbooks/<name>.yml --syntax-check` | `<PENDING>` | | NOT RUN |
| تشغيل فعلي | `ansible-playbook ...` | `ansible-<name>.log` | | NOT RUN |

## نتائج الـ staging (تقرير الـ owner، 2026-12-10)

| الاختبار | النتيجة | المخرجات / الدليل |
|---|---|---|
| بناء emr01 وpacs01 وportal01 وlin-client على staging | تم (مُبلَّغ من الـ owner) | `<PENDING>` أوامر `ip -br a` و`systemctl is-active` و`curl` |
| DICOM C-ECHO من lin-client إلى pacs01 | نجح (منفذ 4242) | `<PENDING>` مخرجات `echoscu` |
| DICOM C-FIND | نجح | `<PENDING>` مخرجات `findscu` |
| DICOM C-STORE | نجح | `<PENDING>` مخرجات `storescu` |
| قراءة الـ study بعد التخزين | نجح | `<PENDING>` |
| إصدارات الحزم | `<PENDING>` | تُملأ من `apt policy` |

لا يُعتبر أي بند `REPRODUCED` قبل إعادة تنفيذه على لاب Mahmoud.

## الأخطاء وحلولها

| التاريخ | الهوست | الخطأ (بعد إخفاء الأسرار) | السبب | الحل |
|---|---|---|---|---|
| | | | | |

## الفروقات بين لاب Youssef ولاب Mahmoud

| البند | لاب Youssef | لاب Mahmoud | الأثر على إعادة التنفيذ |
|---|---|---|---|
| برنامج الـVMs | `<PENDING>` | VMware | أسماء الـNICs قد تختلف (`ens160` مقابل غيره). تحقق بـ `ip -br link` |
| الشبكات | staging معزولة، بدون VMnets المشروع | VMnet10-17 | VMnets لا تنتقل مع الـVMs. تُعاد عند Mahmoud |
| RAM | 8 GB، VM واحدة في كل مرة | 16 GB، حد 10.5 GB | لا يمكن اختبار السيناريوهات المتزامنة عندي |
| الوصول للإنترنت أثناء البناء | `<PENDING>` | عبر fw01 | قد أحتاج NAT مؤقتة للـapt |

## الباك أب (B8 §1/§3) - يُملأ بعد التنفيذ
| العنصر | الأمر | الناتج | زمن الـrestore المقاس | الحالة |
|---|---|---|---|---|
| MariaDB dump + gzip + GPG | `<PENDING>` | | `<PENDING>` | NOT RUN |
| restic للـconfigs | `<PENDING>` | | `<PENDING>` | NOT RUN |
| Ansible config backup | `<PENDING>` | | `<PENDING>` | NOT RUN |


---

## Decisions applied 2026-12-11

Recorded in [`report/DECISIONS.md`](../report/DECISIONS.md); the runbooks were updated in the same change.

- `D-01` DICOM port: **TCP 4242** on pacs01. The IANA-standard port is 104; this deployment uses
  4242 because it is unprivileged and because the executed lab and its evidence already use it.
  `report/B-runbooks/B5-linux.md` §3 and its `storescu` example now both use 4242, and
  `team/youssef-linux/ansible/host_vars/pacs01.yml` enables the VLAN 30 rules for 4242 and 445.
- `D-02` Patient portal: served at **`/portal/`** only. `/interface` and `/adminer` return 403 at the
  proxy and are never reachable through the WAN forward. `report/B-runbooks/B5-linux.md` §4 now
  carries the matching nginx configuration.
- `D-03` Radiology identity: the AD group **`GRP-Radiology`**, not a local account. The Samba share
  waits until the group exists and pacs01 is joined (`report/B-runbooks/B5-linux.md` §6).
