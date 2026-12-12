# دليل التجميع: من VMware Workstation فاضي للـestate كاملة {#top}

صاحب الملف: Mahmoud Khaled. التاريخ: 2026-12-12.

الورقة دي بتاخد لاب واحد من VMware Workstation جديد خالص للـlaboratory كامل، بالترتيب اللي لازم تمشي بيه، وفي آخر كل مرحلة checkpoint. كل checkpoint أمر بتشغله والنتيجة اللي بتقولك إن المرحلة نجحت. متعدّيش مرحلة قبل ما الـcheckpoint يعدّي، لأن تقريباً كل حاجة بتغلط بعد كده بتكون مرحلة اتخطيت.

ولو الـrunbook فيه تفاصيل أكتر، الورقة بتقولك على الملف بدل ما تكرر الكلام.

---

## 0. إزاي تقرا الورقة دي {#s0}

الـestate عبارة عن تسع virtual machines محلية وواحدة على الكلاود:

| الجهاز | بييجي منين | مين عمله |
|---|---|---|
| `fw01` | انت بتبنيه من pfSense installer | انت |
| `dc01` و `dc02` | انت بتبنيهم من Windows Server 2025 Evaluation | انت |
| `win-client` | انت بتبنيه من Windows 11 media | انت |
| `emr01` و `pacs01` و `portal01` و `lin-client` | بيوصلوا OVA files | Linux workstream |
| `siem01` | بيوصل OVA file | SIEM workstream |
| `cloud-dr` | موجود أصلاً على Azure | cloud DR workstream |

فيه تلات كلمات بتتكرر في الورقة، ومعناها بالظبط زي ما هو في الـreport:

- **Built** يعني الجهاز موجود وبيرد على الشبكة.
- **Staged** يعني اتبنى في مكان تاني ولسه ما اتعادش بناه هنا.
- **Accepted** يعني دليل الـcheckpoint موجود على اللاب ده.

مفيش حاجة في الورقة دي بتطلّع نتيجة مقاسة لوحدها. الورقة بتطلّع estate شغالة؛ الاختبارات اللي بتقيسها موجودة في `report/C-test-plan.md`.

---

## 1. إيه اللي لازم يكون في إيدك قبل ما تبدأ {#s1}

| الحاجة | بتجيلك منين | إزاي تتأكد إنها وصلت كاملة |
|---|---|---|
| VMware Workstation Pro 17 | متسطّب على اللاب | `Help → About` بيقول 17.x. ترخيص الاستخدام الشخصي المجاني كفاية؛ الـsnapshots واستيراد الـOVA هما الحاجتين اللي الورقة دي معتمدة عليهم. |
| اللاب نفسه | — | 16 GB RAM على الأقل (الـsizing محسوب على 15.9 GB usable)، وحوالي 200 GB فاضيين على الـdatastores: الـE: SSD شايل الـhot set، والـD: HDD شايل الـcold set والـISOs. |
| pfSense installer | Netgate، `netgate-installer` | الـSHA-256 المنشور بيطابق اللي نزلته قبل ما تسطّب. |
| Windows Server 2025 Evaluation ISO | Microsoft Evaluation Centre | الـISO بيفتح وقايمة الـeditions فيها Standard و Datacenter بـDesktop Experience. |
| Windows 11 media | الـISO اللي اتنزل خلاص | الـsetup بيورّي الـeditions؛ الـclient بيتبني Windows 11 Education (setup index 4). |
| `emr01.ova` و `pacs01.ova` و `portal01.ova` و `lin-client.ova` | Linux workstream | ملف `.ova` واحد لكل واحد، مش `.ovf` ومعاه `.vmdk`. اطلب من اللي باعتهم الـSHA-256 لكل ملف وقارن: `sha256sum emr01.ova`. كل ملف من مئات الميجا لكام جيجا؛ أي ملف أقل من 200 MB يبقى export فاشل. |
| `siem01.ova` | SIEM workstream | نفس التشيك. الـOVA لازم يكون اتعمل export بعد ما الـWazuh manager اتسطّب، فحجمه أكبر من Ubuntu فاضي. |
| الـrepository | `git clone https://github.com/MahmoudKhaled3/nile-care-hospital.git` | `git log --oneline -1` بيورّي آخر commit على الفرع اللي اداك. الـdatasets جواه؛ شوف السطرين اللي بعده. |
| Synthea CSV export | في الـrepository في `team/data/synthea/csv/` | `cd team/data && sha256sum -c hashes-sha256.txt` — الملفات المرفوعة بترجع `OK`. |
| الـDICOM series | مش في الـrepository، 30.5 MB، بتتجاب تاني | يا إما الـzip files الاتنين من `team/data/dicom/` تتبعتلك على طول، يا إما `bash team/data/generate-data.sh /tmp/nile-data` اللي بينزّلهم ويتشيك على كل hash. متكملش مراحل الـimaging من غيرهم. |
| مدخلات الـvault | الـpassword vault بتاعك | باسورد الـOrthanc بتاع `radiology`، والـIPsec pre-shared key بتاع الـtunnel، وباسورد الـdomain administrator. سكريبت الـimport وإعداد الـtunnel بيقروا القيم من الـenvironment؛ مفيش secret بيتكتب في ملف. |
| ناحية الكلاود | cloud DR workstream | جهاز `cloud-dr` شغّال، والـpublic IP بتاعه، وparameters الـtunnel، والـreplica شغالة. الجزء 7 بيقول بالظبط تطلب إيه. |

**Checkpoint 1.** كل سطر فوق متعلّم عليه. لو OVA طلع hash غلط، قف واطلبه تاني: الـOVA المقطوع بيتعمله import وبعدها بيفشل بحاجات شكلها إعدادات غلط لساعات.

---

## 2. الشبكة، قبل أي guest ما يقوم {#s2}

VMware Workstation مش بيعرف يمرر 802.1Q tags، فكل VLAN بيبقى virtual network لوحده، والفايروول بيشيل adapter لكل شبكة. اعملهم كلهم الأول؛ أي guest بتقومه على شبكة لسه مش موجودة بيقوم مش موصول، وهتضيع وقتك في الـguest بدل الشبكة.

شغّل Workstation **as administrator**، وبعدين <span dir="ltr">**Edit → Virtual Network Editor → Change Settings**</span>.

| VMnet | Type | VLAN اللي شايلها | Subnet | VMware DHCP | Host virtual adapter |
|---|---|---|---|---|---|
| VMnet8 | NAT (الافتراضي) | WAN، خروج الإنترنت لـ`fw01` | `192.168.x.0/24` زي ما Workstation عمله | on | زي ما Workstation عمله |
| VMnet10 | Host-only | 10 Clinical | 10.10.10.0/24 | **off** | off |
| VMnet12 | Host-only | 20 Admin | 10.10.20.0/24 | **off** | off |
| VMnet13 | Host-only | 30 Medical | 10.10.30.0/24 | **off** | off |
| VMnet14 | Host-only | 40 DMZ | 10.10.40.0/24 | **off** | off |
| VMnet15 | Host-only | 50 Guest | 10.10.50.0/24 | **off** | off |
| VMnet16 | Host-only | 60 MGMT | 10.10.60.0/24 | **off** | **on** |
| VMnet17 | Host-only | 70 Servers | 10.10.70.0/24 | **off** | off |

VMnet11 مش مستخدم عن قصد، وسايبناه spare. Workstation بيدعم من `VMnet0` لـ`VMnet19` بس.

لكل سطر من VMnet10 وانت نازل: اختار الشبكة (أو **Add Network…** لو مش موجودة)، واختار **Host-only**، وشيل علامة <span dir="ltr">**Use local DHCP service to distribute IP address to VMs**</span>، وحط الـsubnet والـmask بالظبط زي الجدول. في **VMnet16** بس، علّم على <span dir="ltr">**Connect a host virtual adapter to this network**</span>. اضغط **Apply** وبعدين **OK**.

بعد كده ادّي الـhost عنوانه على VMnet16، في Windows: <span dir="ltr">**Settings → Network & internet → VMware Network Adapter VMnet16 → Edit IP assignment → Manual**</span>، العنوان `10.10.60.100`، الـmask `255.255.255.0`، والـgateway سايبه فاضي. وضيف الـroute اللي بتخلي الـhost يوصل لكل الـsegments من خلال الفايروول، في Command Prompt as administrator:

```
route -p add 10.10.0.0 mask 255.255.0.0 10.10.60.1
```

**Checkpoint 2.** `ipconfig` بيورّي adapter الـVMnet16 على `10.10.60.100` ومن غير gateway، و`route print` فيه الـroute الـpersistent. الـroute لسه مش بيرد: `fw01` لسه مش موجود. ده متوقع، وهو أول حاجة بتشتغل في المرحلة 3.

التفاصيل الكاملة، ومعاها الأدلة اللي تتصوّر، في `report/B-runbooks/B0-prep-pfsense.md` الجزء 1.

---

## 3. المرحلة 1: الفايروول {#s3}

ابني `fw01` الأول، من الـinstaller، بالظبط زي ما `report/B-runbooks/B0-prep-pfsense.md` بيقول. الـsizing: 1 vCPU و 1 GB و 16 GB على E:، وشايل تمن adapters بالترتيب ده، والترتيب مهم لأن pfSense بيسمّي الـinterfaces بترتيب ظهورها:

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

**Checkpoint 3.** من الـhost: `ping 10.10.60.1` بيرد، وواجهة pfSense بتفتح على `https://10.10.60.1`. و<span dir="ltr">**Diagnostics → Ping**</span> من الفايروول بيوصل `1.1.1.1`. صوّر `network-editor-vmnets.png` وصفحة الـinterface status كدليل Gate 1.

---

## 4. المرحلة 2: الدومين {#s4}

ابني `dc01` (2 vCPU، 2.5 GB، 24 GB على E:، `10.10.70.11`) واعمله promote كأول controller في `nilecare.local` ومعاه DNS و DHCP، وبعد كده ابني `dc02` (2 vCPU، 2 GB، 24 GB على D:، `10.10.70.12`) واعمله promote كتاني controller. خطوات الـpromotion وشغل الـpolicy في `report/B-runbooks/B4-windows.md`.

الـDHCP reservations على `dc01`، والـrelay على `fw01` بيودّي segments الـClinical والـAdmin والـGuest عليه. و`win-client` بياخد الـreservation `10.10.10.110`.

**Checkpoint 4.** على `dc01`:

```
dcdiag /s:dc01
repadmin /replsummary
Resolve-DnsName dc01.nilecare.local
```

`dcdiag` مبيورّيش أي test فاشل، و`repadmin` بيورّي صفر failures على الـnaming contexts، والاسم بيرجع `10.10.70.11`. صوّر `dcdiag-dc01.txt` و`repadmin-replsummary.png`. ده دليل Gate 2.

---

## 5. المرحلة 3: الأربعة Linux والـSIEM، استيراد {#s5}

### 5.1 استيراد الـOVA

لكل OVA، في Workstation:

1. <span dir="ltr">**File → Open…**</span>، اختار الـ`.ova`، واضغط **Open**.
2. هتفتح <span dir="ltr">**Import Virtual Machine**</span>. سمّيه بنفس اسم الـdesign بالظبط (`emr01` و `pacs01` و `portal01` و `lin-client` و `siem01`) وحط مكانه على الـdatastore اللي جدول الـsizing بيقوله: E: لـ`emr01`، و D: لـ`pacs01` و `lin-client`، و E: لـ`portal01` و `siem01`.
3. اضغط **Import** واستنى. الـimport بينسخ الـdisk؛ disk بحجم 16 GB بياخد كام دقيقة على hard disk.
4. لو Workstation سألك انت **copied** ولا **moved** الـvirtual machine، اختار **I Copied It**. ده بيدّي النسخة هوية جديدة؛ لكنه مش بيغيّر الـMAC address، واللي هو الخطوة اللي بعدها.

### 5.2 اللي بتغيّره بعد كل import

افتح <span dir="ltr">**VM → Settings…**</span> (Ctrl+D) وامشي على القايمة دي قبل أول boot:

| Setting | تحط إيه | ليه |
|---|---|---|
| Memory | من الجدول اللي تحت | الـOVA جاي بذاكرة اللي عمله، واللي ممكن تكون أكبر من الـbudget بتاعك |
| Processors | من الجدول اللي تحت | نفس الكلام |
| Hard disk | سيبه؛ بس اتأكد إنه بالحجم اللي في الجدول وthin-provisioned | disk thick ممكن يفضّي الـdatastore وقت الـimport |
| Network adapter | <span dir="ltr">**Custom: Specific virtual network**</span> والـVMnet من الجدول | الـOVA غالباً بييجي على NAT أو bridged |
| MAC address | <span dir="ltr">**Advanced… → Generate**</span> | الـOVA جاي بالـMAC بتاع اللي عمله؛ جهازين بنفس الـMAC على شبكة واحدة بيعملوا أعطال شكلها switch بايظ |
| CD/DVD | حط <span dir="ltr">**Use ISO image**</span> بس لو محتاج ISO، وغير كده <span dir="ltr">**Auto detect**</span> ومن غير علامة <span dir="ltr">**Connect at power on**</span> | CD فاضي وموصول ممكن يعلّق الـboot |
| <span dir="ltr">Options → VMware Tools</span> | علّم على <span dir="ltr">**Synchronize guest time with host**</span> | Kerberos بيفشل لما ساعة الـguest تزنق |

الـsizing والشبكة لكل جهاز، من `report/A-design-package.md` الجزء 5 وجدول 3.3:

| Guest | vCPU | RAM | Disk | Datastore | Network | Address |
|---|---|---|---|---|---|---|
| `emr01` | 2 | 2 GB | 16 GB | E: | VMnet17 (VLAN 70) | `10.10.70.21/24`، gw `10.10.70.1` |
| `pacs01` | 1 | 1 GB | 12 GB | D: | VMnet13 (VLAN 30) | `10.10.30.21/24`، gw `10.10.30.1` |
| `portal01` | 1 | 768 MB | 8 GB | E: | VMnet14 (VLAN 40) | `10.10.40.10/24`، gw `10.10.40.1` |
| `siem01` | 2 | 4 GB | 24 GB | E: | VMnet16 (VLAN 60) | `10.10.60.21/24`، gw `10.10.60.1` |
| `lin-client` | 1 | 512 MB | 8 GB | D: | VMnet15 أو 16 أو 13 حسب الـtest | `10.10.50.60` أو `10.10.60.150` أو `10.10.30.60` |

### 5.3 أول boot لـguest مستورد

شغّل الجهاز وادخل من الـconsole. وبعد كده اتشيك، بالترتيب ده:

1. **اسم الـinterface.** Ubuntu 24.04 على VMware عادةً بيطلّع الـadapter باسم `ens33`. لو الـguest اتبنى على hypervisor تاني ممكن يطلع `ens160` أو `ens192`، وnetplan اللي بيمطابق بالاسم مش بيطبّق حاجة. `ip -br a` بيورّيك الاسم الحقيقي؛ ولو مش مطابق لملف الـnetplan، عدّل `/etc/netplan/*.yaml` على الاسم الحقيقي وشغّل `sudo netplan apply`.
2. **العنوان.** `ip -br a` بيورّي العنوان اللي في الجدول على الـinterface الصح.
3. **الـgateway.** `ip route` بيورّي `default via 10.10.x.1`.
4. **الـDNS.** `resolvectl status` أو `/etc/resolv.conf` بيورّي الـdomain controllers الاتنين، `10.10.70.11` و `10.10.70.12`، على الأجهزة اللي في الدومين. و`pacs01` standalone عن قصد وبيحتفظ بإعداد الـresolver بتاعه.
5. **الوقت.** `timedatectl` بيورّي إن الوقت synchronized وبفرق كام ثانية عن الـhost.
6. **الوصول.** `ping -c 3 10.10.70.11` من `emr01`، و`ping -c 3 10.10.30.21` من `pacs01`، والاتنين عابرين الفايروول.

**Checkpoint 5، لكل جهاز.** العنوان والـgateway والـDNS والوقت مظبوطين، والـdomain controllers بترد. لو الـDNS مش بيرد، قف: الـdomain join وأسماء الشهادات واتصال الداتابيز بتاع نظام السجلات كلهم معتمدين عليه.

### 5.4 الأمر الواحد اللي يثبت كل جهاز

| الجهاز | الأمر الواحد اللي يثبته | المفروض تشوف إيه |
|---|---|---|
| `emr01` | `systemctl is-active nginx mariadb php8.3-fpm` | تلات سطور، كل واحد `active` |
| `emr01` | `curl -k -I https://10.10.70.21/` | `HTTP/1.1 200` أو `302` على صفحة الـlogin |
| `emr01` | `realm list` (بعد الـdomain join في 5.5) | الـrealm `nilecare.local` و configured |
| `pacs01` | `systemctl is-active orthanc nginx` | سطرين، كل واحد `active` |
| `pacs01` | `curl -k -I https://10.10.30.21/` | `HTTP/1.1 200` |
| `pacs01` | من `lin-client`: `echoscu -aec NILE-PACS 10.10.30.21 4242` | `DICOM C-ECHO ... success` |
| `portal01` | `curl -k -I https://10.10.40.10/portal/` | `HTTP/1.1 200` |
| `portal01` | `curl -k -o /dev/null -s -w '%{http_code}' https://10.10.40.10/interface` | `403` |
| `siem01` | `systemctl is-active wazuh-manager` | `active` |
| `siem01` | `curl -k -I https://10.10.60.21/` | `HTTP/1.1 200` من الـdashboard |
| `lin-client` | `ip -br a` وبعدها `echoscu -aec NILE-PACS 10.10.30.21 4242` | العنوان اللي اتحطله، وبعدها `success` |

لو service مش `active`، يبقى `systemctl status <name>` و`journalctl -u <name> -n 50` بيقولولك السبب قبل ما تغيّر أي حاجة.

### 5.5 الـdomain join على `emr01`

`emr01` هو الـLinux الوحيد اللي بيدخل الدومين. محتاج `dc01` سليم الأول، وده المرحلة 2. الـjoin وإعداد الـSSSD في `report/B-runbooks/B5-linux.md` الجزء 5. بعد الـjoin، `realm list` بيورّي الـrealm و`id <a domain user>` بيرجع uid.

**Checkpoint 6.** الخمسة guests اتعملهم import، وعناوينهم مظبوطة، وعلى الشبكات الصح، وكل أمر إثبات بيرجع اللي الجدول بيقوله.

---

## 6. المرحلة 4: الداتا بتدخل {#s6}

الداتا بتدخل بعد ما `emr01` و`pacs01` يبقوا بيردوا، وقبل أي scenario بيقرا record أو image. الـimport سكريبت واحد بتلات modes، وموصوف في أول `team/data/import-gate3.sh`.

على `emr01`، بعد ما تنقل فولدر الـCSV:

```
scp -r team/data/synthea/csv opsadmin@10.10.70.21:/tmp/synthea-csv
ssh opsadmin@10.10.70.21
sudo bash import-gate3.sh emr /tmp/synthea-csv
```

ده بيعمل schema اسمه `synthea_raw`، ويحمّل التمنتاشر جدول، ويطبع عدد السطور في كل جدول. الأرقام اللي بيطبعها مقاسة من الداتابيز نفسها؛ وهي اللي بتتكتب في الـmanifest.

وللـimaging، من أي جهاز بيوصل `pacs01` على 443، وملفات الـDICOM متفكوكة:

```
ORTHANC_USER=radiology ORTHANC_PASS='<from the vault>' \
  bash import-gate3.sh pacs /path/to/extracted-dicom
```

ولطباعة قايمة التسجيل بتاعة OpenEMR، و`PAT-VIP-001` أول واحد:

```
bash import-gate3.sh patients /tmp/synthea-csv
```

**Checkpoint 7.** import الـEMR بيطبع تمنتاشر جدول كلهم فيهم سطور، والإجمالي مطابق للـmanifest (10 patients و 320 encounters و 4,103 observations). وimport الـimaging بيقول 58 instances accepted. وواجهة Orthanc على `https://10.10.30.21/` فيها دراستين. احفظ مخرجات السكريبت (`gate3-import-results.txt`) كدليل Gate 3.

---

## 7. المرحلة 5: ناحية الكلاود {#s7}

الواحدة دي مش هتقدر تعملها import. `cloud-dr` جهاز على Azure عمله cloud DR workstream، والجزء بتاعك هو الـtunnel والـreplica.

**اللي لازم يكون شغال عندهم قبل ما تبدأ:** جهاز `cloud-dr` شغّال (بيبقى deallocated وهو مش مستخدم، فاطلب منهم يشغلوه)، والـpublic IP بتاعه متسجل، وservice الـstrongSwan شغال، وسيرفر MariaDB شغال، والـstorage account ومعاه الـimmutability policy.

**اللي محتاج تاخده منهم، كقيم:**

| القيمة | بتستخدم في إيه |
|---|---|
| الـpublic IP بتاع `cloud-dr` | عنوان الـtunnel peer على `fw01` |
| أزواج الـlocal والـremote subnets | `10.10.70.0/24` مع `172.16.10.0/24` للـreplication |
| الـpre-shared key | في الـvault، مش في رسالة ولا في ملف |
| user الـreplica وباسورده | حساب الـreplication على `emr01`، وفي الـvault كمان |
| اسم الـstorage account | المكان اللي الـdump الليلي بيتكتب فيه |

**اللي بتعمله انت:** على `fw01`، ضيف IPsec phase 1 و phase 2 بالقيم دي، واتأكد إن الـtunnel قام في <span dir="ltr">**Status → IPsec**</span>. وعلى `emr01`، شغّل مصدر الـreplication واتشيك عليه بـ`SHOW BINARY LOG STATUS`. وعلى `cloud-dr`، الـworkstream بيشغّل الـreplica ويثبتها بـ`SHOW REPLICA STATUS`، واللي لازم يورّي `Slave_IO_Running: Yes` و `Slave_SQL_Running: Yes` و `Seconds_Behind_Master` مش صفر وبيقل لحد ما يوصل صفر.

**Checkpoint 8.** `fw01` بيورّي الـtunnel up، و`cloud-dr` بيوصل `emr01` على TCP 3306 من خلاله. لو أي واحد منهم فشل، التلات أسباب المعتادة: pre-shared key مش مطابق، أو local subnet مش مطابق للـdesign (`10.10.70.0/24`)، أو اتصال البيت الـpublic address بتاعه اتغير فالـpeer address على `fw01` بقى قديم. السبب التالت ده constraint معروف في الـlaboratory ده ومكتوب في Chapter 6.

---

## 8. المرحلة 6: agents الـSIEM، وترتيب العرض {#s8}

الـWazuh manager موجود أصلاً على `siem01` لما الـOVA يوصل. اللي ناقص هو الـagents والـalert الحيّ. `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` فيه الإعداد؛ والجزء بتاع Linux في `team/youssef-linux/ansible/playbooks/wazuh-agent.yml`.

**Checkpoint 9.** الـdashboard على `https://10.10.60.21/` بيعرض الـagents المسجلين `Active`، وlogon فاشل متعمّد على جهاز واحد بيطلّع alert في الـdashboard. الـalert ده هو دليل Gate 5.

### 8.1 أنهي guests بيشتغلوا مع بعض

اللاب فيه 15.9 GB usable والتسع أجهزة المحلية بيحجزوا 17.75 GB، فمستحيل يشتغلوا كلهم. خلّي الـset الشغال على 10.5 GB أو أقل والـhost هيفضله 5.4 GB على الأقل لنفسه.

| جزء العرض | الشغال | العدد | RAM |
|---|---|---:|---:|
| Windows والدومين والـfile shares | `fw01 + dc01 + dc02 + win-client` | 4 | 9.5 GB |
| خدمات Linux، من الـhost | `fw01 + emr01 + pacs01 + portal01` | 4 | 4.75 GB |
| Wazuh ومراجعة الأحداث | `fw01 + dc01 + emr01 + siem01` | 4 | 9.5 GB |
| عرض DR لايف، لو البروفة نجحت | `fw01 + dc01 + emr01 + win-client`، ومعاهم `cloud-dr` على Azure | 4 محلي + 1 كلاود | 9.5 GB، و7.5 GB بعد ما `emr01` يتقفل |

بين الأجزاء، اعمل suspend بدل ما تقفل خالص لو تقدر: Windows Server معلّق بيرجع في ثواني، وcold boot لـ`dc01` و`win-client` بياخد دقايق مش هتلاقيها قدام حد. الـsuspend بياكل disk، فاتشيك على المساحة الفاضية قبل الجلسة.

---

## 9. العشر حاجات اللي غالباً هتغلط {#s9}

| # | اللي هتشوفه | السبب | تعمل إيه |
|---|---|---|---|
| 1 | الجهاز بيقوم ومالوش عنوان، أو عنده link-local بس | اسم الـinterface جوه الـguest مش مطابق لملف الـnetplan (`ens160` والملف بيقول `ens33`) | `ip -br a` للاسم الحقيقي، عدّل ملف الـnetplan، `sudo netplan apply` |
| 2 | جهازين على شبكة واحدة بيردوا بمزاج، أو ARP entries بتتقلب | الـOVA جاي بالـMAC بتاع اللي عمله، وبقى جهازين بنفس الـMAC | <span dir="ltr">Settings → Network Adapter → Advanced → **Generate**</span>، وبعدها اعمل reboot للجهاز واتشيك على الـDHCP reservation بتاعه |
| 3 | الجهاز بياخد عنوان `192.168.x` | الـadapter على **NAT** أو **Bridged** بدل الـVMnet المخصص | Settings → Network Adapter → <span dir="ltr">**Custom: Specific virtual network**</span> |
| 4 | الجهاز بياخد عنوان `10.10.x` مش اللي انت حاططه | DHCP بتاع VMware لسه شغال على الـVMnet ده | <span dir="ltr">Virtual Network Editor</span> → الشبكة دي → شيل علامة **Use local DHCP service** |
| 5 | جهازين بيقولوا إن عندهم نفس العنوان | الـguest المستورد محتفظ بالعنوان الـstatic بتاع اللي عمله، أو reservation متعارض | قارن `ip -br a` بجدول 3.3؛ صلّح الـguest، مش الـdesign |
| 6 | الـdomain join بيفشل بـ"the clock skew is too great"، أو أخطاء Kerberos بتبان بعدين | ساعة الـguest زنقت أكتر من خمس دقايق | <span dir="ltr">Options → VMware Tools → **Synchronize guest time with host**</span>؛ `timedatectl set-ntp true`؛ واعمل join تاني |
| 7 | الـdomain join بيفشل بـ"the domain could not be contacted" | الـDNS بيشاور على controller مقفول، أو الـguest مش بيوصل VLAN 70 | `ping 10.10.70.11`، و`resolvectl status`، واتأكد إن الـgateway `10.10.x.1` على segment الجهاز نفسه |
| 8 | الـimport بيرفض الـOVA، أو الجهاز مش بيقوم | الـOVA اتعمل export على hardware version أحدث من Workstation بتاعك | حدّث Workstation، أو <span dir="ltr">**VM → Manage → Change Hardware Compatibility**</span> بعد الـimport |
| 9 | جهاز بيعمل pause بخطأ disk، أو الـdatastore بيفضى | الـthin disks كبرت: تحديثات Windows على `win-client` بتضيف عشرات الجيجا | فضّي مساحة على الـdatastore ده، وامسح snapshots قديمة، وخلّي الـcold set على D: |
| 10 | الأجهزة مش عايزة تقوم، أو الـhost بقى مش مستخدم وبيـswap | أجهزة كتير شغالة في نفس الوقت | اقفل لحد ما توصل لـset الـ10.5 GB في 8.1؛ الحد ده هو الـdesign مش نصيحة |

وفيه اتنين كمان بيخصوا مراحل معينة مش التجميع كله: service `inactive` بعد الـimport على طول (غالباً أول boot فشل قبل ما الشبكة تظبط؛ `journalctl -u <service> -n 50` بيقولك)، وtunnel مش عايز يقوم (التلات أسباب في الجزء 7).

---

## 10. تفاصيل كل حاجة فين {#s10}

| الموضوع | الملف |
|---|---|
| الشبكات وVM sizing والعناوين وpolicy matrix | `report/A-design-package.md` الأجزاء من 3 لـ6 |
| شبكات VMware وبناء الفايروول | `report/B-runbooks/B0-prep-pfsense.md` |
| بناء Windows والـpromotion والـpolicy | `report/B-runbooks/B4-windows.md` |
| بناء Linux والـdomain join والـservices | `report/B-runbooks/B5-linux.md` |
| الـhardening | `report/B-runbooks/B7-security.md`<br>`report/chapter-7-linux-hardening.md` |
| الـtunnel والـreplica والـstorage | `report/B-runbooks/B6-cloud.md` |
| الـbackup والـrestore | `report/B-runbooks/B8-backup-dr.md` |
| إعداد الـSIEM وrunbook الـGate 5/6 | `team/Shaker-siem/docs/Gate5-Gate6-Runbook.md` |
| الـdatasets والـmanifest بتاعها | `team/data/README.md` و `team/data/data-manifest.md` |
| الاختبارات اللي بتقيس الـestate | `report/C-test-plan.md` |
| إيه اللي built وstaged وaccepted | `team/STATUS.md` |

**آخر حاجة.** الـcheckpoints في الورقة دي بتطلّع أدلة. احفظ مخرجات كل واحد في الملف اللي الـwork package بتاعه بيقول عليه، لأن مرحلة عدّت من غير نتيجة محفوظة بتبقى، في الـproject ده، لسه `PENDING` وقت كتابة الـreport.
