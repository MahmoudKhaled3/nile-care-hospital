# Nile Care - تقرير تسليم عضو الفريق (`cloud DR workstream`)

| الحقل | القيمة |
|---|---|
| الاسم والـbrief | Cloud DR — `team/03-Azure-Cloud-DR.md` (Azure Disaster Recovery & Cloud Security / B6) |
| تاريخ التسليم ونسخة الملفات أو commit | 2026-12-09 — Progress & Budget update (`work/cloud-dr-progress-update-2026-12-09`, after merged PR #6 & PR #7) |
| البيئة المستخدمة | Windows + Azure CLI `2.93.0` + `Azure for Students` (`$100` credit) — `spaincentral` (`Standard_D2s_v4`) |
| الوقت المتوقع للباقي | `<PENDING>` (يعتمد على جاهزية Gate 3 مع فريق Linux ومحمود لربط VPN وMariaDB replica وWazuh) |

| البند المطلوب | الحالة | المطلوب يحصل | اللي حصل فعلاً | ملف التسليم أو الدليل | الناقص أو الغلط ومين هيعالجه |
|---|---|---|---|---|---|
| 1. B6 §1 Pre-flight | `DONE` | فحص الاشتراك والمنطقة والـSKU والـQuota والتكلفة | تم الاعتماد في PR #6 (`team/azure-preflight.md`). عند محاولة النشر في `swedencentral` ظهر قيد سياسة الاشتراك `sys.regionrestriction` (`RequestDisallowedByAzure`) الذي يحصر النشر في `austriaeast`, `uaenorth`, `polandcentral`, `francecentral`, `spaincentral`. | `team/azure-preflight.md` | تم اختيار `spaincentral` + `Standard_D2s_v4` كأرخص بديل مسموح؛ مطلوب اعتماد التغيير في مراجعة الـ PR من **محمود** |
| 2. `nilecare-dr`, `vnet-dr`, `snet-dr`, `nsg-dr`, `cloud-dr` | `DONE` | بناء الشبكة (`172.16.0.0/16`) و`nsg-dr` (SSH عبر `10.10.60.0/24` فقط + UDP 500/4500) و`cloud-dr` (`172.16.10.10`) | تم الإنشاء بالكامل في `spaincentral`: Ubuntu 24.04، حجم `Standard_D2s_v4`، Public IP ثابت `158.158.106.107`، Private IP `172.16.10.10`، مفتاح SSH لـ`opsadmin`، و2 GB `/swapfile`. | `team/azure-resources.txt` | مطلوب مراجعة واعتماد **محمود** لتعديل المنطقة والحجم |
| 3. إعداد strongSwan + MariaDB replica + restic + Blob immutability | `PARTIAL` | تثبيت وتجهيز الخدمات على `cloud-dr` وإنشاء Blob محمي 365 يوم | تم تثبيت `strongSwan 5.9.13` و`MariaDB 10.11.14` (`active` + قاعدة `openemr` + `60-replica.cnf`) و`restic 0.16.4` مع placeholders (`<HOME_PUBLIC_IP>`, `<SET-IN-VAULT>`). تم إنشاء `nilecarebkup561983` (`Standard_LRS`, HTTPS/TLS1.2, Versioning, Immutability `365` يوم `Unlocked`, Lifecycle 30 يوم للـ`scratch`). | `team/strongswan-cloud.conf`, `team/azure-blob-evidence.md` | باقي ربط الـVPN الفعلي مع **محمود** (`fw01`) وبدء `CHANGE REPLICATION SOURCE` + `restic init` مع **فريق Linux** (`emr01`) في Gate 4 / 6 |
| 4. Azure Monitor + Budget + Deallocate | `DONE` | تنبيهات Monitor + Budget + إغلاق الـVM خارج الاختبار | تم إنشاء `ag-email` وتنبيهات `cloud-dr-cpu` (>85%) و`blob-capacity` (>4 GB)، وتم إنشاء ميزانية `nilecare-budget` (`$10.00/شهر` — الصرف الحالي `$2.59` في `2026-12-09`)، وتم إغلاق السيرفر (`az vm deallocate`) وتأكيد `VM deallocated`. | `team/azure-monitor-evidence.md` | إضافة لقطات شاشة الـ Portal (`blob-immutability-policy.png`, `azure-monitor-alerts.png`) في الفولدر المحلي عند تجهيز أدلة العرض |
| 5. Gate 4 (IPsec + MariaDB wire test) وGate 5 (Wazuh agent) | `PENDING` | ربط النفق من الطرفين واختبار التزامن وتوصيل Wazuh agent لـ`siem01` | `<PENDING>` — السيرفر جاهز ومقفول لتوفير الرصيد لحين جاهزية Gate 3 | `<PENDING>` | تنسيق وقت التشغيل والاختبار مع **محمود** و**فريق Linux** و**فريق SIEM** |

---

## خطوات إعادة التنفيذ

1. استخدام `Azure CLI 2.93.0` في `spaincentral` بسبب سياسة `sys.regionrestriction` + تقييد `Standard_B*` (`NotAvailableForSubscription`) في `uaenorth` و`polandcentral` و`francecentral`.
2. إنشاء `nilecare-dr`, `vnet-dr` (`172.16.0.0/16`), `snet-dr` (`172.16.10.0/24`), `nsg-dr`, و`cloud-dr` (`Standard_D2s_v4`, `172.16.10.10`, Public IP `158.158.106.107`).
3. تثبيت `strongswan`, `strongswan-pki`, `mariadb-server`, `restic` وتجهيز `/swapfile` و`/etc/ipsec.conf` و`/etc/mysql/mariadb.conf.d/60-replica.cnf` عبر `az vm run-command invoke` بدون فتح SSH للإنترنت.
4. إنشاء حساب `nilecarebkup561983` مع `--enable-alw true` و`--enable-versioning true` وحاوية `backups` بسياسة Immutability `365` يوم (`Unlocked`) + `DefaultManagementPolicy`.
5. إنشاء تنبيهات `cloud-dr-cpu` و`blob-capacity` ثم تنفيذ `az vm deallocate -g nilecare-dr -n cloud-dr`.

**فرق عن التصميم في `A-design-package.md` / `B6-cloud.md`:**
- المنطقة الفعلية: `spaincentral` بدل `uaenorth` (بسبب قيود `sys.regionrestriction` و`NotAvailableForSubscription` على `Azure for Students`).
- حجم السيرفر الفعلي: `Standard_D2s_v4` (2 vCPU, 8 GB RAM, `$0.107/hr` أثناء التشغيل فقط) بدل `Standard_B1s` / `Standard_B2ats_v2`.

---

## نقطة الدمج

| السؤال | الإجابة |
|---|---|
| مين هيستلم ومحتاج يبدأ بإيه؟ | **محمود**: مراجعة واعتماد تغيير المنطقة/الحجم (`spaincentral` / `Standard_D2s_v4`) واستخدام Public IP `158.158.106.107` في `fw01` IPsec Phase 1/2 عند بدء Gate 4. **فريق Linux**: استخدام `172.16.10.10` للـ replica عند بدء Gate 4. **فريق SIEM**: توثيق `spaincentral` و`Standard_D2s_v4` و`nilecarebkup561983` في Ch. 6 / Ch. 8 / PDPL. |
| أي Gate وفصل أو Figure هيتأثروا؟ | **Gate 4**, **Gate 5**, **Gate 6**, Chapter 6 (`§6.1`–`§6.6`), Figure 6.1, وDeliverable D (PDPL — بيانات اصطناعية فقط). |
| فين نلاقي نسخة سابقة لو التحديث فشل؟ | PR #6 مدمج في `main` (`59124a7`)؛ السيرفر في حالة `VM deallocated` ويمكن إعادة تشغيله أو حذفه من `nilecare-dr`. |
| فريق SIEM. هل الأدلة اتفتحت واتطابقت مع البنود؟ | `<PENDING>` |
| محمود. هل المخرجات متوافقة مع التصميم واتجربت في بيئتها المطلوبة؟ | `<PENDING>` |
| القرار وتاريخه | `<PENDING>` |
