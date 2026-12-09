# Nile Care - تقرير تسليم عضو الفريق

| الحقل | القيمة |
|---|---|
| الاسم والـbrief | Youssef Al-Sayed - Linux (emr01, pacs01, portal01, lin-client), Ansible, Linux backup. المرجع: [02-Youssef-Al-Sayed.md](02-Youssef-Al-Sayed.md) و B5 |
| تاريخ التسليم ونسخة الملفات أو commit | 2026-12-01 (مسودة أولى) / commit `<PENDING>` |
| البيئة المستخدمة | لاب Youssef: 8 GB RAM. CPU وfree disk وvirtualization `<PENDING>`. برنامج الـVMs `<PENDING>`. كل النتائج `STAGED` لحد ما محمود يعيدها |
| الوقت المتوقع للباقي | `<PENDING>` |

| البند المطلوب | الحالة | المطلوب يحصل | اللي حصل فعلاً | ملف التسليم أو الدليل | الناقص أو الغلط ومين هيعالجه |
|---|---|---|---|---|---|
| ISO Ubuntu Server 24.04.3 | NOT RUN | تنزيل ISO والتحقق من SHA256 | لم يتم بعد | `evidence/iso-sha256.txt` (`<PENDING>`) | Youssef |
| Stage emr01 (10.10.70.21) | NOT RUN | تثبيت أساسي + netplan + chrony + lynis baseline | لم يتم بعد | `linux-build-notes.md` §emr01، `lynis-before.txt` | Youssef |
| Stage pacs01 (10.10.30.21) | NOT RUN | تثبيت أساسي بعد emr01 | لم يتم بعد | `linux-build-notes.md` §pacs01 | Youssef |
| Stage portal01 (10.10.40.10) | NOT RUN | تثبيت أساسي حسب المساحة | لم يتم بعد | `linux-build-notes.md` §portal01 | Youssef |
| Stage lin-client | NOT RUN | Ubuntu minimal، NIC واحدة، آخر VM | لم يتم بعد | `linux-build-notes.md` §lin-client | Youssef |
| B5 §2 emr01: nginx + PHP-FPM + MariaDB + OpenEMR 7.0.2 + TLS | NOT RUN | OpenEMR يعمل على https://10.10.70.21 | لم يتم بعد | `fig-5.1-openemr-login-https.png` | Youssef |
| B5 §2.4 بيانات Synthea (10 مرضى بينهم PAT-VIP-001) | NOT RUN | استيراد بعد manifest معتمد من Salh | لم يتم بعد | manifest من Salh `<PENDING>` | Salh يسلم الـmanifest، Youssef يستورد |
| B5 §3 pacs01: Orthanc + DICOMweb + nginx TLS | NOT RUN | AET allowlist وTLS يعملان | لم يتم بعد | `orthanc-aet-config.png`، `orthanc-web-https.png` | Youssef. تأكيد منفذ DICOM (4242/104) مع A §3.3 قبل الاختبار |
| B5 §4 portal01: nginx reverse proxy إلى emr01:443 | NOT RUN | `/interface` و`/adminer` محجوبان | لم يتم بعد | مخرجات curl `<PENDING>` | Youssef |
| B5 §5 SSSD / AD join على emr01 | NOT RUN | `realm join` بعد Gate 2 فقط | لم يبدأ. معتمد على dc01 | `fig-5.2-domain-user-login-linux.png`، `realm-sssd-output.png` | Mahmoud يبلغ بنجاح Gate 2 أولاً |
| B5 §6 Samba على pacs01 | NOT RUN | مشاركة radiology داخل VLAN 30 | لم يتم بعد | `smbd` status `<PENDING>` | Youssef |
| B5 §7 Ansible: inventory + host_vars + 4 playbooks | PARTIAL | تشغيل فعلي من siem01 | الملفات مكتوبة كمسودة في `team/youssef-linux/ansible/`، فُحص YAML فقط. `ansible-playbook --syntax-check` وping والتشغيل الفعلي لم تتم | `ansible/` | Youssef يشغلها بعد تسليم siem01 من Shaker |
| Gate 3: `ansible all -m ping` + syntax + تشغيل فعلي | NOT RUN | دليل لكل خطوة | لم يتم | `ansible-playbooks-run.png`، `ansible-<name>.log` | Shaker يسلم siem01 الأساسي أولاً |
| B5 §8 rsyslog forwarding إلى 10.10.60.21:514 | NOT RUN | ملف `90-forward-siem.conf` على 4 هوستات + `logger` test | playbook مسودة `rsyslog.yml` | `ansible/playbooks/rsyslog.yml` | Receipt يتحقق في Gate 5 مع Shaker |
| MariaDB replication source على emr01 | NOT RUN | binlog + مستخدم repl + UFW مقيّد على 172.16.10.10 | لم يتم بعد | `SHOW BINARY LOG STATUS` `<PENDING>` | Youssef يسلم تفاصيل المصدر لـ Iprahim. Gate 4 يحتاج IPsec |
| B8 §1/§3 Linux backup (mysqldump+GPG، restic، Ansible configs) | NOT RUN | تشغيل وقياس restore | لم يتم بعد | `B8-linux-backup-notes.md` `<PENDING>` | Youssef. بدون قياسات قبل Gate 6 |
| ملاحظات Wazuh agent لينكس لـ Shaker (Gate 5) | PARTIAL | ملف playbook متوافق مع إعدادات Shaker | `wazuh-agent.yml` مسودة، الإصدار `<PENDING>` | `ansible/playbooks/wazuh-agent.yml` | Shaker يؤكد إصدار الـmanager قبل التثبيت |
| قائمة الفروقات بين لاب Youssef ولاب Mahmoud | NOT RUN | تُملأ أثناء البناء | قالب فقط في `linux-build-notes.md` | `linux-build-notes.md` §الفروقات | Youssef |

- `DONE` نفذت المطلوب والدليل موجود. اعتماد الدمج بيتسجل تحت.
- `STAGED` التجربة تمت على بيئة منفصلة ومستنية إعادة تحقق على لاب محمود.
- `PARTIAL` فيه جزء شغال وجزء ناقص. اكتب الاتنين.
- `BLOCKED` اكتب السبب ونص الخطأ بعد إخفاء القيم الحساسة ومين يقدر يحله.
- `NOT RUN` البند لسه متنفذش. النتائج الرقمية تفضل `<PENDING>`.

## خطوات إعادة التنفيذ

ترتيب البناء: emr01 ثم pacs01 ثم portal01 ثم lin-client (VM واحدة في كل مرة). بعدها Ansible من siem01: `users.yml` ثم `hardening.yml` ثم `packages.yml` ثم `rsyslog.yml` ثم `wazuh-agent.yml` (الأخير في Gate 5). تفاصيل الأوامر والإصدارات والأخطاء في `linux-build-notes.md`. كل القيم الحساسة `<SET-IN-VAULT>`.

الإصدارات المسجلة حتى الآن: Ubuntu Server 24.04.3 (ISO `ubuntu-24.04.3-live-server-amd64.iso`، 3,303,444,480 byte). باقي الإصدارات `<PENDING>`.

الفروق عن التصميم (A): لا يوجد حتى الآن. أي تغيير في IP أو port أو حجم VM يتسجل هنا بعد موافقة Mahmoud.

## نقطة الدمج

| السؤال | الإجابة |
|---|---|
| مين هيستلم ومحتاج يبدأ بإيه؟ | Shaker: ملف `wazuh-agent.yml` وقائمة الهوستات قبل Gate 5. Iprahim: تفاصيل مصدر emr01 قبل الـreplica. Mahmoud: inventory وplaybooks وترتيب إعادة البناء |
| أي Gate وفصل أو Figure هيتأثروا؟ | Gate 3 و4 و6. الفصول 5 و7 و8. Figures 5.1 و5.2 |
| فين نلاقي نسخة سابقة لو التحديث فشل؟ | snapshots: `emr01-baseline`، `pacs01-baseline`، `portal01-baseline` `<PENDING>` |
| شاكر. هل الأدلة اتفتحت واتطابقت مع البنود؟ | `<PENDING>` |
| محمود. هل المخرجات متوافقة مع التصميم واتجربت في بيئتها المطلوبة؟ | `<PENDING>` |
| القرار وتاريخه | `<PENDING>` |
