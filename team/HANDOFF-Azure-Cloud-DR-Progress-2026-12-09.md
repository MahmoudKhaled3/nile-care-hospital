# HANDOFF-cloud DR workstream-Said — Progress Update

**Date:** 2026-12-09  
**Branch:** `work/cloud-dr-progress-update-2026-12-09`  
**Project:** Nile Care Hospital  
**Previous merged PRs:** PR #6 (`work/cloud-dr-azure-preflight`, `59124a7`) and PR #7 (`work/cloud-dr-azure-resources`, `5b5ca4c`, approved by Mahmoud for `spaincentral` + `Standard_D2s_v4` testing with VM kept deallocated and `$10` budget active).

---

## 1. اللي خلص وجاهز بالكامل على Azure (`DONE` / `MEASURED`)

| البند | الحالة | التفاصيل الموثقة | الدليل في الريبو |
|---|---|---|---|
| اشتراك `Azure for Students` وPre-flight | `DONE` | رصيد `$100` شغال؛ توثيق قيود `uaenorth` و`swedencentral` (`sys.regionrestriction` + `NotAvailableForSubscription`) واعتماد `spaincentral` + `Standard_D2s_v4` في PR #7 | `team/azure-preflight.md` |
| مجموعة الموارد والشبكة والحماية | `DONE` | `nilecare-dr` في `spaincentral`، `vnet-dr` (`172.16.0.0/16`)، `snet-dr` (`172.16.10.0/24`)، `nsg-dr` (SSH محصور على `10.10.60.0/24` + IPsec UDP `500/4500` + `DenyAll`) | `team/azure-resources.txt` |
| سيرفر `cloud-dr` وتجهيزه المبدئي | `DONE` (base) | Ubuntu 24.04، Public IP ثابت `158.158.106.107`، Private IP `172.16.10.10`، `30 GB` OS disk، `2 GB` swap؛ متثبت جواه `strongSwan 5.9.13` و`MariaDB 10.11.14` (`active` + قاعدة `openemr` + `60-replica.cnf`) و`restic 0.16.4` مع placeholders (`<HOME_PUBLIC_IP>`, `<SET-IN-VAULT>`) | `team/azure-resources.txt`, `team/strongswan-cloud.conf` |
| مخزن النسخ الاحتياطي المحمي (Blob) | `DONE` | `nilecarebkup561983` (`Standard_LRS`, HTTPS, `TLS1_2`, Versioning مفعّل) + container `backups` بسياسة **Immutability 365 يوم** (`Unlocked`) + `DefaultManagementPolicy` | `team/azure-blob-evidence.md` |
| المراقبة والميزانية وإغلاق السيرفر | `DONE` | تنبيهات `cloud-dr-cpu` و`blob-capacity`، وميزانية `nilecare-budget` (`$10.00/شهر` — الصرف الحالي `$2.59` حتى `2026-12-09`)، والسيرفر **`VM deallocated`** للحفاظ على الرصيد | `team/azure-monitor-evidence.md` |

---

## 2. اللي فاضل في الجزء السحابي (ومستني مين من التيم)

كل البنود المتبقية في دور `cloud DR workstream` مرتبطة بـ **Gate 4 / 5 / 6** ولا يمكن تنفيذها قبل جاهزية الأجهزة المحلية (`fw01`, `emr01`, `siem01`):

| البند المتبقي | Gate | مستني مين؟ | المطلوب عشان نبدأ فيه فورًا |
|---|---|---|---|
| 1. ربط نفق **IPsec VPN** بين `fw01` و`cloud-dr` | Gate 4 | **محمود** | يخلّص Gate 1/2 ويهيّئ Phase 1/2 على `fw01` باستخدام `158.158.106.107`، ويبعت الـ Home WAN IP بتاعه + تنسيق الـ PSK عبر الـ Vault (مش في الشات)، وقتها نشغّل `cloud-dr` ونشغّل النفق |
| 2. تشغيل **MariaDB Replica** (`emr01` -> `cloud-dr`) واختبار التزامن | Gate 4 | **فريق Linux** (+ **محمود**) | بعد Gate 3 وبناء `emr01` (مع بيانات **صالح**)، فريق Linux يجهّز مستخدم `repl` ويدينا `File` و`Position` من `SHOW BINARY LOG STATUS` (والسماح لـ `172.16.10.10` على TCP `3306`) لتشغيل `START REPLICA` وقياس `Seconds_Behind_Source` |
| 3. تهيئة **`restic`** على `nilecarebkup561983` وتجربة الاستعادة وقفل الـ Immutability | Gate 6 | **فريق Linux** + **محمود** | تفعيل مهام النسخ `B8` على `emr01`/`dc02`/`pacs01` مع `RESTIC_PASSWORD` من الـ Vault، وإثبات الاستعادة قبل قفل سياسة الـ 365 يوم |
| 4. توصيل **Wazuh Agent** على `cloud-dr` إلى `siem01` | Gate 5 | **فريق SIEM** + **فريق Linux** | استلام `siem01` الأساسي وتأكيد إعدادات Wazuh manager بعد فتح النفق |
| 5. لقطات شاشة Portal والتحقق في الفولدر المحلي (`blob-immutability-policy.png`, `azure-monitor-alerts.png`, `fig-6.2`, `replica-status.png`) | Gate 4 / 6 | **فريق Cloud DR** + **فريق SIEM** | أخذ لقطات شاشة الـ Portal الآن/لاحقًا خارج GitHub، وأخذ لقطات النفق والـ replica وقت اختبارات Gate 4، ومراجعة نصوص Ch. 6 & 8 مع فريق SIEM |

---

## ملاحظة تشغيل وتكلفة مهمة للتيم

- السيرفر `cloud-dr` حاليًا **`VM deallocated`** (`$0/hr` compute) بناءً على موافقة محمود في PR #7، ولن يتم تشغيله إلا عند التنسيق الفعلي لاختبارات **Gate 4 / 5 / 6** وبروفة العرض النهائي.
