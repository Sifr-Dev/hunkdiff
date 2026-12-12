<div align="center">

<p align="center"><img src="assets/brand/product.svg" alt="hunkdiff" width="64" height="64"></p>

# hunkdiff

```text
█   █ █   █ █   █ █   █ ████  █████ █████ █████
█   █ █   █ ██  █ █  █  █   █   █   █     █
█████ █   █ █ █ █ ███   █   █   █   ████  ████
█   █ █   █ █  ██ █  █  █   █   █   █     █
█   █  ███  █   █ █   █ ████  █████ █     █
```

**فروق أسطر موحّدة تحافظ على البايتات، بلا اعتماديات، مكتوبة بلغة Rust.**

</div>

<p align="center">
  <strong>العربية</strong> · <a href="README.md">English</a>
</p>

<div dir="rtl" align="right">

يقارن `hunkdiff` ملفين سطرًا بسطر ويطبع فروقًا موحّدة. يقرأ الملفات كبايتات
خام، فلا يعيد ترميزها، ويستخدم رموز الخروج نفسها التي يستخدمها `diff -u`: صفر
عند التطابق، وواحد عند الاختلاف، واثنان عند الخطأ. لذلك يمكن تضمينه في
السكربتات وفحوص التكامل المستمر دون تحليل المخرجات. تعتمد المحاذاة على
التتابع المشترك الأطول (LCS) عبر مصفوفة برمجة ديناميكية، مع قاعدة تعادل
ثابتة، فينتج عن الزوج نفسه المقاطع نفسها في كل تشغيل وعلى كل منصة.

## التثبيت

من crates.io:

```sh
cargo install hunkdiff --locked
```

من المصدر:

```sh
git clone https://github.com/Sifr-Dev/hunkdiff.git
cd hunkdiff
cargo build --release --locked
```

الملف التنفيذي بعد البناء من المصدر هو `target/release/hunkdiff`، و
`cargo install --path .` يضعه في `PATH`. اسم الحزمة والأمر `hunkdiff`. توجد وصفة AUR وتعبير Nix في
`packaging/`، وكلاهما يبني الحزمة المنشورة 0.1.2. لا تحتاج Python 3 إلا
للمقارنة التفاضلية.

## مثال

ملفا إعداد لبوابة، أربعة عشر سطرًا لكل منهما، مع تغيير عدد العمال وحد
الاتصالات:

```sh
printf 'listen = "0.0.0.0:8443"\nworkers = 4\nkeepalive_s = 75\ntimeout_ms = 30000\ntls_min = "1.2"\n\n[logging]\naccess_log = "/var/log/gateway/access.log"\nerror_log = "/var/log/gateway/error.log"\nformat = "text"\n\n[limits]\nmax_body = 1048576\nmax_connections = 512\n' > before.conf
printf 'listen = "0.0.0.0:8443"\nworkers = 16\nkeepalive_s = 75\ntimeout_ms = 30000\ntls_min = "1.2"\n\n[logging]\naccess_log = "/var/log/gateway/access.log"\nerror_log = "/var/log/gateway/error.log"\nformat = "text"\n\n[limits]\nmax_body = 1048576\nmax_connections = 1024\n' > after.conf
```

```console
$ hunkdiff before.conf after.conf; echo $?
@@ -1,5 +1,5 @@
 listen = "0.0.0.0:8443"
-workers = 4
+workers = 16
 keepalive_s = 75
 timeout_ms = 30000
 tls_min = "1.2"
@@ -11,4 +11,4 @@
 
 [limits]
 max_body = 1048576
-max_connections = 512
+max_connections = 1024
1

$ hunkdiff before.conf before.conf; echo $?
0

$ hunkdiff before.conf missing.conf; echo $?
hunkdiff: cannot read missing.conf: No such file or directory (os error 2)
2
```

لا يطبع المخرج ترويسات `---`/`+++` لأنه يقارن المحتوى لا المسارات. يقرأ
الرمز `-` الإدخال القياسي مرة واحدة، و`hunkdiff - -` يقارن ذلك التدفق بنفسه.

## رموز الخروج

| الرمز | المعنى |
|---|---|
| 0 | المدخلان متطابقان |
| 1 | بينهما اختلاف |
| 2 | خطأ، مثل ملف غير قابل للقراءة أو مدخل أكبر من سقف المصفوفة |

## كيف يعمل

- تُقسَّم الأسطر عند LF فقط. ملف CRLF يحتفظ بالحرف `\r` ويُقارن كجزء من السطر.
- ترميز UTF-8 غير الصالح وبايتات NUL تمر دون تغيير.
- يستخدم المخرج ثلاثة أسطر سياق. التغييرات التي بينها ستة أسطر مشتركة أو أقل
  تُدمج في مقطع واحد، وسبعة أو أكثر تنفصل.
- عند وجود محاذاتين بنفس الطول تختار الأداة المحاذاة نفسها دائمًا، الحذف
  أولًا، في كل مرة وعلى كل منصة. في بعض حالات الأسطر المتكررة يختلف ذلك عن
  GNU diff، وكلتاهما محاذاة صحيحة بأقل عدد تعديلات.
- تُعامَل المسارات غير الصالحة بترميز UTF-8 كسلاسل نظام خام. قد يرفض نظام
  ملفات macOS إنشاء مثل هذه الأسماء، وتستبدل رسالة الخطأ البايت غير الصالح.

السياسة الكاملة في [docs/verification.md](docs/verification.md).

## الحدود

- يزداد الزمن والذاكرة بحاصل ضرب عدد أسطر الملفين. المصفوفة محدودة بـ
  67,108,864 خلية (256 ميبيبايت)، وفوق ذلك تنتهي الأداة بالرمز 2 بدل تغيير
  الخوارزمية.
- تُقرأ الملفات كاملة في الذاكرة. لا يوجد وضع تدفقي.

## ما لا يفعله

- لا `--stat` ولا `-U<n>` ولا `--ignore-space-change`.
- لا كشف للملفات الثنائية، فلا رسالة "Binary files differ".
- لا مقارنة على مستوى الكلمات ولا عرض جنبًا إلى جنب.
- لا يطبّق الرقع.
- لا مسار قليل الذاكرة للمدخلات فوق سقف المصفوفة.

## الاختبار

```sh
cargo fmt --check
cargo test --locked
cargo clippy --locked --all-targets -- -D warnings
python3 tests/differential.py target/debug/hunkdiff --cases 1000 --seed 20261120
```

```console
$ cargo test --locked
running 6 tests
test result: ok. 6 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
running 6 tests
test result: ok. 6 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out

$ python3 tests/differential.py target/debug/hunkdiff --cases 1000 --seed 20261120
PASS: 1018 cases (1000 random, seed 20261120); 182 uniquely aligned; GNU semantic checks 1018, exact hunk-body matches 900; each output validated twice
```

تعمل 12 اختبار Cargo على Ubuntu وmacOS وWindows. وتقارن مهمة الاختبار
التفاضلي على Ubuntu 1,018 حالة مع `diff -u` من GNU ونموذج Python مستقل،
وتتحقق من كل مخرج مرتين. الفرق بين 1,018 مطابقة دلالية و900 مطابقة دقيقة لجسم
المقطع هو سياسة التعادل الموثّقة، وليس فشلًا.

## التوثيق

- [docs/architecture.md](docs/architecture.md): خط المعالجة وبنية البيانات وحد
  الموارد.
- [docs/verification.md](docs/verification.md): سياسة التوافق والمجموعة
  والتحققات.
- [docs/benchmarks.md](docs/benchmarks.md): الأزمنة والذاكرة مقابل GNU diff.
- [docs/ar/](docs/ar/): الوثائق نفسها بالعربية.
- [CHANGELOG.md](CHANGELOG.md): التغييرات الظاهرة للمستخدم بين الإصدارات.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/hunkdiff/">hunkdiff</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## الترخيص

MIT، انظر [LICENSE](LICENSE). حقوق النشر (c) 2026 Mohamed Salahy.

</div>
