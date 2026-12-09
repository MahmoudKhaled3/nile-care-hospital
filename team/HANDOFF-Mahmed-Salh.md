# Nile Care - تقرير تسليم عضو الفريق — Mahmed Salh

| الحقل | القيمة |
|---|---|
| الاسم والـbrief | Mahmed Salh — Synthea/DICOM provenance, Chapters 1-2, references, compliance (`team/04-Mahmed-Salh.md`) |
| تاريخ التسليم ونسخة الملفات أو commit | 2026-12-09 — branch `work/salh-data-sources-chapters` |
| البيئة المستخدمة | Drafting and source review only; no VM, no data generation, no DICOM download yet |
| الوقت المتوقع للباقي | `<PENDING>` |

| البند المطلوب | الحالة | المطلوب يحصل | اللي حصل فعلاً | ملف التسليم أو الدليل | الناقص أو الغلط ومين هيعالجه |
|---|---|---|---|---|---|
| Synthea version, Java, seed, command, hashes | NOT RUN | تسجيل الإصدار والـseed وأمر التوليد وhashes | لم يتم التوليد بعد | `team/salh-data/data-manifest.md` (section 1) | `<PENDING>` — Mahmed Salh |
| Synthea licence and paper citation | PARTIAL | التحقق من الترخيص والـcitation من الـrepository | تم التحقق من الصفحة العامة للـrelease فقط؛ الترخيص لم يتأكد | `team/salh-report/Source-Compliance-Review-Log.md` | `<VERIFY>` — Mahmed Salh |
| LungCT-Diagnosis source, licence, citation, size | DONE | تسجيل المصدر والترخيص والـcitation | تم التحقق من صفحة TCIA: CC BY 3.0، 61 مريض، 4,682 صورة، ولا يوجد قيد head/neck مذكور | `team/salh-data/data-manifest.md` (section 2), `team/salh-report/Chapters-1-2-DRAFT-EN.md` | لا يوجد |
| LungCT download date, tool, IDs, hash | NOT RUN | التنزيل وتسجيل IDs وhashes | لم يتم التنزيل | `team/salh-data/data-manifest.md` (section 2) | `<PENDING>` — Mahmed Salh |
| Expected counts for Youssef | NOT RUN | العدد المتوقع من الملفات الفعلية | لم يتم بعد | `team/salh-data/data-manifest.md` (section 3) | `<PENDING>` — Mahmed Salh، ثم Youssef يسجل الـobserved |
| Chapters 1-2 (English) | PARTIAL | مسودة كاملة بالإنجليزي | مسودة v0.1 مع `<PENDING>` للقيم غير الموثقة | `team/salh-report/Chapters-1-2-DRAFT-EN.md` | مراجعة Mahmoud لقيم الـdesign، ومراجعة Shaker للـreferences |
| Legal references (Law 151/2020 Arts. 14-16) | PARTIAL | التحقق من النص الرسمي في الجريدة الرسمية | تم التحقق من ملخص ثانوي فقط | `team/salh-report/Source-Compliance-Review-Log.md` item 4 | `<VERIFY>` — Mahmed Salh |
| Cross-border exposure (Azure DR replica, offsite backup) | BLOCKED | قرار قانوني قبل Gate 4 وبوابات النسخ | مفتوح ولم يُحسم | `team/salh-report/Source-Compliance-Review-Log.md` item 5 | محامي/المسؤول القانوني + Mahmoud |
| References for Chapter 1-2 (IEEE) | PARTIAL | قائمة مراجع نهائية لشاكر | مسودة فيها بنود `<PENDING>` | `team/salh-report/Chapters-1-2-DRAFT-EN.md` (References) | Shaker يدمجها في التقرير |

- `DONE` نفذت المطلوب والدليل موجود. اعتماد الدمج بيتسجل تحت.
- `STAGED` التجربة تمت على بيئة منفصلة ومستنية إعادة تحقق على لاب محمود.
- `PARTIAL` فيه جزء شغال وجزء ناقص. اكتب الاتنين.
- `BLOCKED` اكتب السبب ونص الخطأ بعد إخفاء القيم الحساسة ومين يقدر يحله.
- `NOT RUN` البند لسه متنفذش. النتائج الرقمية تفضل `<PENDING>`.

## خطوات إعادة التنفيذ

لا توجد خطوات تنفيذ بعد؛ الحالة الحالية مراجعة مصادر وصياغة مسودات فقط. عند توليد Synthea أو تنزيل DICOM، يُضاف هنا الأمر الفعلي والإصدار والـseed.

## نقطة الدمج

| السؤال | الإجابة |
|---|---|
| مين هيستلم ومحتاج يبدأ بإيه؟ | يوسف يحتاج `data-manifest.md` والملفات أو مساراتها الآمنة والعدد المتوقع قبل استيراد `emr01` و`pacs01`. شاكر يحتاج قائمة المراجع النهائية. محمود يحتاج أي تعارض في التصميم (cross-border). |
| أي Gate وفصل أو Figure هيتأثروا؟ | Gate 3 وGate 4 (بيانات الاستيراد وقرار النقل عبر الحدود)، والفصلين 1 و2. |
| فين نلاقي نسخة سابقة لو التحديث فشل؟ | Git history على الفرع `main` قبل الـcommit الخاص بـ`work/salh-data-sources-chapters`. |
| شاكر. هل الأدلة اتفتحت واتطابقت مع البنود؟ | `<PENDING>` |
| محمود. هل المخرجات متوافقة مع التصميم واتجربت في بيئتها المطلوبة؟ | `<PENDING>` — يحتاج قرار محمود على مسألة الـcross-border قبل Gate 4. |
| القرار وتاريخه | `<PENDING>` |
