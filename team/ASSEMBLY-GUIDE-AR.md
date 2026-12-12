# دليل التجميع: من VMware Workstation فاضي للـ estate كاملة {#top}

صاحب الملف: Mahmoud Khaled. التاريخ: 2026-12-12.

الورقة دي بتاخد لاب واحد من VMware Workstation جديد خالص للـ laboratory كامل، بالترتيب اللي لازم تمشي بيه، وفي آخر كل مرحلة checkpoint. كل checkpoint أمر بتشغله والنتيجة اللي بتقولك إن المرحلة نجحت. متعدّيش مرحلة قبل ما الـ checkpoint يعدّي، لأن تقريباً كل حاجة بتغلط بعد كده بتكون مرحلة اتخطيت.

ولو الـ runbook فيه تفاصيل أكتر، الورقة بتقولك على الملف بدل ما تكرر الكلام.

---

## 0. إزاي تقرا الورقة دي {#s0}

الـ estate عبارة عن تسع virtual machines محلية وواحدة على الكلاود:

| الجهاز | بييجي منين | مين عمله |
|---|---|---|
| `fw01` | انت بتبنيه من pfSense installer | انت |
| `dc01` و `dc02` | انت بتبنيهم من Windows Server 2025 Evaluation | انت |
| `win-client` | انت بتبنيه من Windows 11 media | انت |
| `emr01` و `pacs01` و `portal01` و `lin-client` | بيوصلوا OVA files | Linux workstream |
| `siem01` | بيوصل OVA file | SIEM workstream |
| `cloud-dr` | موجود أصلاً على Azure | cloud DR workstream |

فيه تلات كلمات بتتكرر في الورقة، ومعناها بالظبط زي ما هو في الـ report:

- **Built** يعني الجهاز موجود وبيرد على الشبكة.
- **Staged** يعني اتبنى في مكان تاني ولسه ما اتعادش بناه هنا.
- **Accepted** يعني دليل الـ checkpoint موجود على اللاب ده.

مفيش حاجة في الورقة دي بتطلّع نتيجة مقاسة لوحدها. الورقة بتطلّع estate شغالة؛ الاختبارات اللي بتقيسها موجودة في `report/C-test-plan.md`.

---

## 1. إيه اللي لازم يكون في إيدك قبل ما تبدأ {#s1}

| الحاجة | بتجيلك منين | إزاي تتأكد إنها وصلت كاملة |
|---|---|---|
| VMware Workstation Pro 17 | متسطّب على اللاب | `Help → About` بيقول 17.x. ترخيص الاستخدام الشخصي المجاني كفاية؛ الـ snapshots واستيراد الـ OVA هما الحاجتين اللي الورقة دي معتمدة عليهم. |
| اللاب نفسه | — | 16 GB RAM على الأقل (الـ sizing محسوب على 15.9 GB usable)، وحوالي 200 GB فاضيين على الـ datastores: الـ E: SSD شايل الـ hot set، والـ D: HDD شايل الـ cold set والـ ISOs. |
| pfSense installer | Netgate، `netgate-installer` | الـ SHA-256 المنشور بيطابق اللي نزلته قبل ما تسطّب. |
| Windows Server 2025 Evaluation ISO | Microsoft Evaluation Centre | الـ ISO بيفتح وقايمة الـ editions فيها Standard و Datacenter بـDesktop Experience. |
| Windows 11 media | الـ ISO اللي اتنزل خلاص | الـ setup بيورّي الـ editions؛ الـ client بيتبني Windows 11 Education (setup index 4). |
| `emr01.ova` و `pacs01.ova` و `portal01.ova` و `lin-client.ova` | Linux workstream | ملف `.ova` واحد لكل واحد، مش `.ovf` ومعاه `.vmdk`. اطلب من اللي باعتهم الـ SHA-256 لكل ملف وقارن: `sha256sum emr01.ova`. كل ملف من مئات الميجا لكام جيجا؛ أي ملف أقل من 200 MB يبقى export فاشل. |
| `siem01.ova` | SIEM workstream | نفس التشيك. الـ OVA لازم يكون اتعمل export بعد ما الـ Wazuh manager اتسطّب، فحجمه أكبر من Ubuntu فاضي. |
| الـ repository | `git clone https://github.com/MahmoudKhaled3/nile-care-hospital.git` | `git log --oneline -1` بيورّي آخر commit على الفرع اللي اداك. الـ datasets جواه؛ شوف السطرين اللي بعده. |
| Synthea CSV export | في الـ repository في `team/data/synthea/csv/` | `cd team/data && sha256sum -c hashes-sha256.txt` — الملفات المرفوعة بترجع `OK`. |
| الـ DICOM series | مش في الـ repository، 30.5 MB، بتتجاب تاني | يا إما الـ zip files الاتنين من `team/data/dicom/` تتبعتلك على طول، يا إما `bash team/data/generate-data.sh /tmp/nile-data` اللي بينزّلهم ويتشيك على كل hash. متكملش مراحل الـ imaging من غيرهم. |
| مدخلات الـ vault | الـ password vault بتاعك | باسورد الـ Orthanc بتاع `radiology`، والـ IPsec pre-shared key بتاع الـ tunnel، وباسورد الـ domain administrator. سكريبت الـ import وإعداد الـ tunnel بيقروا القيم من الـ environment؛ مفيش secret بيتكتب في ملف. |
| ناحية الكلاود | cloud DR workstream | جهاز `cloud-dr` شغّال، والـ public IP بتاعه، وparameters الـ tunnel، والـ replica شغالة. الجزء 7 بيقول بالظبط تطلب إيه. |

**Checkpoint 1.** كل سطر فوق متعلّم عليه. لو OVA طلع hash غلط، قف واطلبه تاني: الـ OVA المقطوع بيتعمله import وبعدها بيفشل بحاجات شكلها إعدادات غلط لساعات.

---

## 2. الشبكة، قبل أي guest ما يقوم {#s2}

VMware Workstation مش بيعرف يمرر 802.1Q tags، فكل VLAN بيبقى virtual network لوحده، والفايروول بيشيل adapter لكل شبكة. اعملهم كلهم الأول؛ أي guest بتقومه على شبكة لسه مش موجودة بيقوم مش موصول، وهتضيع وقتك في الـ guest بدل الشبكة.

شغّل Workstation **as administrator**، وبعدين <span dir="ltr">**Edit → Virtual Network Editor → Change Settings**</span>.

| VMnet | Type | VLAN اللي شايلها | Subnet | VMware DHCP | Host virtual adapter |
|---|---|---|---|---|---|
| VMnet8 | NAT (الافتراضي) | WAN، خروج الإنترنت لـ `fw01` | `192.168.x.0/24` زي ما Workstation عمله | on | زي ما Workstation عمله |
| VMnet10 | Host-only | 10 Clinical | 10.10.10.0/24 | **off** | off |
| VMnet12 | Host-only | 20 Admin | 10.10.20.0/24 | **off** | off |
| VMnet13 | Host-only | 30 Medical | 10.10.30.0/24 | **off** | off |
| VMnet14 | Host-only | 40 DMZ | 10.10.40.0/24 | **off** | off |
| VMnet15 | Host-only | 50 Guest | 10.10.50.0/24 | **off** | off |
| VMnet16 | Host-only | 60 MGMT | 10.10.60.0/24 | **off** | **on** |
| VMnet17 | Host-only | 70 Servers | 10.10.70.0/24 | **off** | off |

VMnet11 مش مستخدم عن قصد، وسايبناه spare. Workstation بيدعم من `VMnet0` لـ `VMnet19` بس.

لكل سطر من VMnet10 وانت نازل: اختار الشبكة (أو **Add Network…** لو مش موجودة)، واختار **Host-only**، وشيل علامة <span dir="ltr">**Use local DHCP service to distribute IP address to VMs**</span>، وحط الـ subnet والـ mask بالظبط زي الجدول. في **VMnet16** بس، علّم على <span dir="ltr">**Connect a host virtual adapter to this network**</span>. اضغط **Apply** وبعدين **OK**.

بعد كده ادّي الـ host عنوانه على VMnet16، في Windows: <span dir="ltr">**Settings → Network & internet → VMware Network Adapter VMnet16 → Edit IP assignment → Manual**</span>، العنوان `10.10.60.100`، الـ mask `255.255.255.0`، والـ gateway سايبه فاضي. وضيف الـ route اللي بتخلي الـ host يوصل لكل الـ segments من خلال الفايروول، في Command Prompt as administrator:

```
route -p add 10.10.0.0 mask 255.255.0.0 10.10.60.1
```

**Checkpoint 2.** `ipconfig` بيورّي adapter الـ VMnet16 على `10.10.60.100` ومن غير gateway، و`route print` فيه الـ route الـ persistent. الـ route لسه مش بيرد: `fw01` لسه مش موجود. ده متوقع، وهو أول حاجة بتشتغل في المرحلة 3.

التفاصيل الكاملة، ومعاها الأدلة اللي تتصوّر، في `report/B-runbooks/B0-prep-pfsense.md` الجزء 1.

---

## 3. المرحلة 1: الفايروول {#s3}

ابني `fw01` الأول، من الـ installer، بالظبط زي ما `report/B-runbooks/B0-prep-pfsense.md` بيقول. الـ sizing: 1 vCPU و 1 GB و 16 GB على E:، وشايل تمن adapters بالترتيب ده، والترتيب مهم لأن pfSense بيسمّي الـ interfaces بترتيب ظهورها:

| Adapter | Network | Interface name في pfSense | Address |
|---|---|---|---|
| 1 | VMnet8 | WAN | من VMware NAT |
| 2 | VMnet10 | CLINICAL | 10.10.10.1/24 |
| 3 | VMnet12 | ADMIN | 10.10.20.1/24 |
| 4 | VMnet13 | MEDICAL | 10.10.30.1/24 |
| 5 | VMnet14 | DMZ | 10.10.40.1/24 |
| 6 | VMnet15 | GUEST | 10.10.50.1/24 |
| 7 | VMnet16 | MGMT | 10.10.60.1/24 |
| 8 | VMnet17 | SERVERS | 10.10.70.1/24 |

**Checkpoint 3.** من الـ host: `ping 10.10.60.1` بيرد، وواجهة pfSense بتفتح على `https://10.10.60.1`. و<span dir="ltr">**Diagnostics → Ping**</span> من الفايروول بيوصل `1.1.1.1`. صوّر `network-editor-vmnets.png` وصفحة الـ interface status كدليل Gate 1.

---

## 4. المرحلة 2: الدومين {#s4}

ابني `dc01` (2 vCPU، 2.5 GB، 24 GB على E:، `10.10.70.11`) واعمله promote كأول controller في `nilecare.local` ومعاه DNS و DHCP، وبعد كده ابني `dc02` (2 vCPU، 2 GB، 24 GB على D:، `10.10.70.12`) واعمله promote كتاني controller. خطوات الـ promotion وشغل الـ policy في `report/B-runbooks/B4-windows.md`.

الـ DHCP reservations على `dc01`، والـ relay على `fw01` بيودّي segments الـ Clinical والـ Admin والـ Guest عليه. الـ reservation `10.10.10.110` بتاعت `win-client` بتتعمل بعد ما الـ MAC بتاع الـ NIC يتسجل؛ لحد ما يحصل ده الجهاز بياخد lease ديناميكي، واللي اتشاف فعلاً `10.10.10.150`.

**Checkpoint 4.** على `dc01`:

```
dcdiag /s:dc01
repadmin /replsummary
Resolve-DnsName dc01.nilecare.local
```

`dcdiag` مبيورّيش أي test فاشل، و`repadmin` بيورّي صفر failures على الـ naming contexts، والاسم بيرجع `10.10.70.11`. صوّر `dcdiag-dc01.txt` و`repadmin-replsummary.png`. ده دليل Gate 2.

---

## 5. المرحلة 3: الأربعة Linux والـ SIEM، استيراد {#s5}

### 5.1 استيراد الـ OVA

لكل OVA، في Workstation:

1. <span dir="ltr">**File → Open…**</span>، اختار الـ `.ova`، واضغط **Open**.
2. هتفتح <span dir="ltr">**Import Virtual Machine**</span>. سمّيه بنفس اسم الـ design بالظبط (`emr01` و `pacs01` و `portal01` و `lin-client` و `siem01`) وحط مكانه على الـ datastore اللي جدول الـ sizing بيقوله: E: لـ `emr01`، و D: لـ `pacs01` و `lin-client`، و E: لـ `portal01` و `siem01`.
3. اضغط **Import** واستنى. الـ import بينسخ الـ disk؛ disk بحجم 16 GB بياخد كام دقيقة على hard disk.
4. لو Workstation سألك انت **copied** ولا **moved** الـ virtual machine، اختار **I Copied It**. ده بيدّي النسخة هوية جديدة؛ لكنه مش بيغيّر الـ MAC address، واللي هو الخطوة اللي بعدها.

### 5.2 اللي بتغيّره بعد كل import

افتح <span dir="ltr">**VM → Settings…**</span> (Ctrl+D) وامشي على القايمة دي قبل أول boot:

| Setting | تحط إيه | ليه |
|---|---|---|
| Memory | من الجدول اللي تحت | الـ OVA جاي بذاكرة اللي عمله، واللي ممكن تكون أكبر من الـ budget بتاعك |
| Processors | من الجدول اللي تحت | نفس الكلام |
| Hard disk | سيبه؛ بس اتأكد إنه بالحجم اللي في الجدول وthin-provisioned | disk thick ممكن يفضّي الـ datastore وقت الـ import |
| Network adapter | <span dir="ltr">**Custom: Specific virtual network**</span> والـ VMnet من الجدول | الـ OVA غالباً بييجي على NAT أو bridged |
| MAC address | <span dir="ltr">**Advanced… → Generate**</span> | الـ OVA جاي بالـ MAC بتاع اللي عمله؛ جهازين بنفس الـ MAC على شبكة واحدة بيعملوا أعطال شكلها switch بايظ |
| CD/DVD | حط <span dir="ltr">**Use ISO image**</span> بس لو محتاج ISO، وغير كده <span dir="ltr">**Auto detect**</span> ومن غير علامة <span dir="ltr">**Connect at power on**</span> | CD فاضي وموصول ممكن يعلّق الـ boot |
| <span dir="ltr">Options → VMware Tools</span> | علّم على <span dir="ltr">**Synchronize guest time with host**</span> | Kerberos بيفشل لما ساعة الـ guest تزنق |

الـ sizing والشبكة لكل جهاز، من `report/A-design-package.md` الجزء 5 وجدول 3.3:

| Guest | vCPU | RAM | Disk | Datastore | Network | Address |
|---|---|---|---|---|---|---|
| `emr01` | 2 | 2 GB | 16 GB | E: | VMnet17 (VLAN 70) | `10.10.70.21/24`، gw `10.10.70.1` |
| `pacs01` | 1 | 1 GB | 12 GB | D: | VMnet13 (VLAN 30) | `10.10.30.21/24`، gw `10.10.30.1` |
| `portal01` | 1 | 768 MB | 8 GB | E: | VMnet14 (VLAN 40) | `10.10.40.10/24`، gw `10.10.40.1` |
| `siem01` | 2 | 4 GB | 24 GB | E: | VMnet16 (VLAN 60) | `10.10.60.21/24`، gw `10.10.60.1` |
| `lin-client` | 1 | 512 MB | 8 GB | D: | VMnet15 أو 16 أو 13 حسب الـ test | `10.10.50.60` أو `10.10.60.150` أو `10.10.30.60` |

### 5.3 أول boot لـ guest مستورد

شغّل الجهاز وادخل من الـ console. وبعد كده اتشيك، بالترتيب ده:

1. **اسم الـ interface.** Ubuntu 24.04 على VMware عادةً بيطلّع الـ adapter باسم `ens33`. لو الـ guest اتبنى على hypervisor تاني ممكن يطلع `ens160` أو `ens192`، وnetplan اللي بيمطابق بالاسم مش بيطبّق حاجة. `ip -br a` بيورّيك الاسم الحقيقي؛ ولو مش مطابق لملف الـ netplan، عدّل `/etc/netplan/*.yaml` على الاسم الحقيقي وشغّل `sudo netplan apply`.
2. **العنوان.** `ip -br a` بيورّي العنوان اللي في الجدول على الـ interface الصح.
3. **الـ gateway.** `ip route` بيورّي `default via 10.10.x.1`.
4. **الـ DNS.** `resolvectl status` أو `/etc/resolv.conf` بيورّي الـ domain controllers الاتنين، `10.10.70.11` و `10.10.70.12`، على الأجهزة اللي في الدومين. و`pacs01` standalone عن قصد وبيحتفظ بإعداد الـ resolver بتاعه.
5. **الوقت.** `timedatectl` بيورّي إن الوقت synchronized وبفرق كام ثانية عن الـ host.
6. **الوصول.** `ping -c 3 10.10.70.11` من `emr01`، و`ping -c 3 10.10.30.21` من `pacs01`، والاتنين عابرين الفايروول.

**Checkpoint 5، لكل جهاز.** العنوان والـ gateway والـ DNS والوقت مظبوطين، والـ domain controllers بترد. لو الـ DNS مش بيرد، قف: الـ domain join وأسماء الشهادات واتصال الداتابيز بتاع نظام السجلات كلهم معتمدين عليه.

### 5.4 الأمر الواحد اللي يثبت كل جهاز

| الجهاز | الأمر الواحد اللي يثبته | المفروض تشوف إيه |
|---|---|---|
| `emr01` | `systemctl is-active nginx mariadb php8.3-fpm` | تلات سطور، كل واحد `active` |
| `emr01` | `curl -k -I https://10.10.70.21/` | `HTTP/1.1 200` أو `302` على صفحة الـ login |
| `emr01` | `realm list` (بعد الـ domain join في 5.5) | الـ realm `nilecare.local` و configured |
| `pacs01` | `systemctl is-active orthanc nginx` | سطرين، كل واحد `active` |
| `pacs01` | `curl -k -I https://10.10.30.21/` | `HTTP/1.1 200` |
| `pacs01` | من `lin-client`: `echoscu -aec NILE-PACS 10.10.30.21 4242` | `DICOM C-ECHO ... success` |
| `portal01` | `curl -k -I https://10.10.40.10/portal/` | `HTTP/1.1 200` |
| `portal01` | `curl -k -o /dev/null -s -w '%{http_code}' https://10.10.40.10/interface` | `403` |
| `siem01` | `systemctl is-active wazuh-manager` | `active` |
| `siem01` | `curl -k -I https://10.10.60.21/` | `HTTP/1.1 200` من الـ dashboard |
| `lin-client` | `ip -br a` وبعدها `echoscu -aec NILE-PACS 10.10.30.21 4242` | العنوان اللي اتحطله، وبعدها `success` |

لو service مش `active`، يبقى `systemctl status <name>` و`journalctl -u <name> -n 50` بيقولولك السبب قبل ما تغيّر أي حاجة.

### 5.5 الـ domain join على `emr01`

`emr01` هو الـ Linux الوحيد اللي بيدخل الدومين. محتاج `dc01` سليم الأول، وده المرحلة 2. الـ join وإعداد الـ SSSD في `report/B-runbooks/B5-linux.md` الجزء 5. بعد الـ join، `realm list` بيورّي الـ realm و`id <a domain user>` بيرجع uid.

**Checkpoint 6.** الخمسة guests اتعملهم import، وعناوينهم مظبوطة، وعلى الشبكات الصح، وكل أمر إثبات بيرجع اللي الجدول بيقوله.

---

## 6. المرحلة 4: الداتا بتدخل {#s6}

الداتا بتدخل بعد ما `emr01` و`pacs01` يبقوا بيردوا، وقبل أي scenario بيقرا record أو image. الـ import سكريبت واحد بتلات modes، وموصوف في أول `team/data/import-gate3.sh`.

على `emr01`، بعد ما تنقل فولدر الـ CSV:

```
scp -r team/data/synthea/csv opsadmin@10.10.70.21:/tmp/synthea-csv
ssh opsadmin@10.10.70.21
sudo bash import-gate3.sh emr /tmp/synthea-csv
```

ده بيعمل schema اسمه `synthea_raw`، ويحمّل التمنتاشر جدول، ويطبع عدد السطور في كل جدول. الأرقام اللي بيطبعها مقاسة من الداتابيز نفسها؛ وهي اللي بتتكتب في الـ manifest.

وللـ imaging، من أي جهاز بيوصل `pacs01` على 443، وملفات الـ DICOM متفكوكة:

```
ORTHANC_USER=radiology ORTHANC_PASS='<from the vault>' \
  bash import-gate3.sh pacs /path/to/extracted-dicom
```

ولطباعة قايمة التسجيل بتاعة OpenEMR، و`PAT-VIP-001` أول واحد:

```
bash import-gate3.sh patients /tmp/synthea-csv
```

**Checkpoint 7.** import الـ EMR بيطبع تمنتاشر جدول كلهم فيهم سطور، والإجمالي مطابق للـ manifest (10 patients و 320 encounters و 4,103 observations). وimport الـ imaging بيقول 58 instances accepted. وواجهة Orthanc على `https://10.10.30.21/` فيها دراستين. احفظ مخرجات السكريبت (`gate3-import-results.txt`) كدليل Gate 3.

---

## 7. المرحلة 5: ناحية الكلاود {#s7}

الواحدة دي مش هتقدر تعملها import. `cloud-dr` جهاز على Azure عمله cloud DR workstream، والجزء بتاعك هو الـ tunnel والـ replica.

**اللي لازم يكون شغال عندهم قبل ما تبدأ:** جهاز `cloud-dr` شغّال (بيبقى deallocated وهو مش مستخدم، فاطلب منهم يشغلوه)، والـ public IP بتاعه متسجل، وservice الـ strongSwan شغال، وسيرفر MariaDB شغال، والـ storage account ومعاه الـ immutability policy.

**اللي محتاج تاخده منهم، كقيم:**

| القيمة | بتستخدم في إيه |
|---|---|
| الـ public IP بتاع `cloud-dr` | عنوان الـ tunnel peer على `fw01` |
| أزواج الـ local والـ remote subnets | `10.10.70.0/24` مع `172.16.10.0/24` للـ replication |
| الـ pre-shared key | في الـ vault، مش في رسالة ولا في ملف |
| user الـ replica وباسورده | حساب الـ replication على `emr01`، وفي الـ vault كمان |
| اسم الـ storage account | المكان اللي الـ dump الليلي بيتكتب فيه |

**اللي بتعمله انت:** على `fw01`، ضيف IPsec phase 1 و phase 2 بالقيم دي، واتأكد إن الـ tunnel قام في <span dir="ltr">**Status → IPsec**</span>. وعلى `emr01`، شغّل مصدر الـ replication واتشيك عليه بـ`SHOW BINARY LOG STATUS`. وعلى `cloud-dr`، الـ workstream بيشغّل الـ replica ويثبتها بـ`SHOW REPLICA STATUS`، واللي لازم يورّي `Slave_IO_Running: Yes` و `Slave_SQL_Running: Yes` و `Seconds_Behind_Master` مش صفر وبيقل لحد ما يوصل صفر.

**Checkpoint 8.** `fw01` بيورّي الـ tunnel up، و`cloud-dr` بيوصل `emr01` على TCP 3306 من خلاله. لو أي واحد منهم فشل، التلات أسباب المعتادة: pre-shared key مش مطابق، أو local subnet مش مطابق للـ design (`10.10.70.0/24`)، أو اتصال البيت الـ public address بتاعه اتغير فالـ peer address على `fw01` بقى قديم. السبب التالت ده constraint معروف في الـ laboratory ده ومكتوب في Chapter 6.

---

## 8. المرحلة 6: agents الـ SIEM، وترتيب العرض {#s8}

الـ Wazuh manager موجود أصلاً على `siem01` لما الـ OVA يوصل. اللي ناقص هو الـ agents والـ alert الحيّ. `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` فيه الإعداد؛ والجزء بتاع Linux في `team/youssef-linux/ansible/playbooks/wazuh-agent.yml`.

**Checkpoint 9.** الـ dashboard على `https://10.10.60.21/` بيعرض الـ agents المسجلين `Active`، وlogon فاشل متعمّد على جهاز واحد بيطلّع alert في الـ dashboard. الـ alert ده هو دليل Gate 5.

### 8.1 أنهي guests بيشتغلوا مع بعض

اللاب فيه 15.9 GB usable والتسع أجهزة المحلية بيحجزوا 17.75 GB، فمستحيل يشتغلوا كلهم. خلّي الـ set الشغال على 10.5 GB أو أقل والـ host هيفضله 5.4 GB على الأقل لنفسه.

| جزء العرض | الشغال | العدد | RAM |
|---|---|---:|---:|
| Windows والدومين والـ file shares | `fw01 + dc01 + dc02 + win-client` | 4 | 9.5 GB |
| خدمات Linux، من الـ host | `fw01 + emr01 + pacs01 + portal01` | 4 | 4.75 GB |
| Wazuh ومراجعة الأحداث | `fw01 + dc01 + emr01 + siem01` | 4 | 9.5 GB |
| عرض DR لايف، لو البروفة نجحت | `fw01 + dc01 + emr01 + win-client`، ومعاهم `cloud-dr` على Azure | 4 محلي + 1 كلاود | 9.5 GB، و7.5 GB بعد ما `emr01` يتقفل |

بين الأجزاء، اعمل suspend بدل ما تقفل خالص لو تقدر: Windows Server معلّق بيرجع في ثواني، وcold boot لـ `dc01` و`win-client` بياخد دقايق مش هتلاقيها قدام حد. الـ suspend بياكل disk، فاتشيك على المساحة الفاضية قبل الجلسة.

---

## 9. العشر حاجات اللي غالباً هتغلط {#s9}

| # | اللي هتشوفه | السبب | تعمل إيه |
|---|---|---|---|
| 1 | الجهاز بيقوم ومالوش عنوان، أو عنده link-local بس | اسم الـ interface جوه الـ guest مش مطابق لملف الـ netplan (`ens160` والملف بيقول `ens33`) | `ip -br a` للاسم الحقيقي، عدّل ملف الـ netplan، `sudo netplan apply` |
| 2 | جهازين على شبكة واحدة بيردوا بمزاج، أو ARP entries بتتقلب | الـ OVA جاي بالـ MAC بتاع اللي عمله، وبقى جهازين بنفس الـ MAC | <span dir="ltr">Settings → Network Adapter → Advanced → **Generate**</span>، وبعدها اعمل reboot للجهاز واتشيك على الـ DHCP reservation بتاعه |
| 3 | الجهاز بياخد عنوان `192.168.x` | الـ adapter على **NAT** أو **Bridged** بدل الـ VMnet المخصص | Settings → Network Adapter → <span dir="ltr">**Custom: Specific virtual network**</span> |
| 4 | الجهاز بياخد عنوان `10.10.x` مش اللي انت حاططه | DHCP بتاع VMware لسه شغال على الـ VMnet ده | <span dir="ltr">Virtual Network Editor</span> → الشبكة دي → شيل علامة **Use local DHCP service** |
| 5 | جهازين بيقولوا إن عندهم نفس العنوان | الـ guest المستورد محتفظ بالعنوان الـ static بتاع اللي عمله، أو reservation متعارض | قارن `ip -br a` بجدول 3.3؛ صلّح الـ guest، مش الـ design |
| 6 | الـ domain join بيفشل بـ"the clock skew is too great"، أو أخطاء Kerberos بتبان بعدين | ساعة الـ guest زنقت أكتر من خمس دقايق | <span dir="ltr">Options → VMware Tools → **Synchronize guest time with host**</span>؛ `timedatectl set-ntp true`؛ واعمل join تاني |
| 7 | الـ domain join بيفشل بـ"the domain could not be contacted" | الـ DNS بيشاور على controller مقفول، أو الـ guest مش بيوصل VLAN 70 | `ping 10.10.70.11`، و`resolvectl status`، واتأكد إن الـ gateway `10.10.x.1` على segment الجهاز نفسه |
| 8 | الـ import بيرفض الـ OVA، أو الجهاز مش بيقوم | الـ OVA اتعمل export على hardware version أحدث من Workstation بتاعك | حدّث Workstation، أو <span dir="ltr">**VM → Manage → Change Hardware Compatibility**</span> بعد الـ import |
| 9 | جهاز بيعمل pause بخطأ disk، أو الـ datastore بيفضى | الـ thin disks كبرت: تحديثات Windows على `win-client` بتضيف عشرات الجيجا | فضّي مساحة على الـ datastore ده، وامسح snapshots قديمة، وخلّي الـ cold set على D: |
| 10 | الأجهزة مش عايزة تقوم، أو الـ host بقى مش مستخدم وبيـswap | أجهزة كتير شغالة في نفس الوقت | اقفل لحد ما توصل لـ set الـ10.5 GB في 8.1؛ الحد ده هو الـ design مش نصيحة |

وفيه اتنين كمان بيخصوا مراحل معينة مش التجميع كله: service `inactive` بعد الـ import على طول (غالباً أول boot فشل قبل ما الشبكة تظبط؛ `journalctl -u <service> -n 50` بيقولك)، وtunnel مش عايز يقوم (التلات أسباب في الجزء 7).

---

## 10. تفاصيل كل حاجة فين {#s10}

| الموضوع | الملف |
|---|---|
| الشبكات وVM sizing والعناوين وpolicy matrix | `report/A-design-package.md` الأجزاء من 3 لـ6 |
| شبكات VMware وبناء الفايروول | `report/B-runbooks/B0-prep-pfsense.md` |
| بناء Windows والـ promotion والـ policy | `report/B-runbooks/B4-windows.md` |
| بناء Linux والـ domain join والـ services | `report/B-runbooks/B5-linux.md` |
| الـ hardening | `report/B-runbooks/B7-security.md`<br>`report/chapter-7-linux-hardening.md` |
| الـ tunnel والـ replica والـ storage | `report/B-runbooks/B6-cloud.md` |
| الـ backup والـ restore | `report/B-runbooks/B8-backup-dr.md` |
| إعداد الـ SIEM وrunbook الـ Gate 5/6 | `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` |
| الـ datasets والـ manifest بتاعها | `team/data/README.md` و `team/data/data-manifest.md` |
| الاختبارات اللي بتقيس الـ estate | `report/C-test-plan.md` |
| إيه اللي built وstaged وaccepted | `team/STATUS.md` |

**آخر حاجة.** الـ checkpoints في الورقة دي بتطلّع أدلة. احفظ مخرجات كل واحد في الملف اللي الـ work package بتاعه بيقول عليه، لأن مرحلة عدّت من غير نتيجة محفوظة بتبقى، في الـ project ده، لسه `PENDING` وقت كتابة الـ report.
