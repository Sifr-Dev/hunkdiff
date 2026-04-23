<div align="center">

<img src="assets/banner.svg" alt="hunkdiff — فروق أسطر محافظة على البايتات" width="100%">

# hunkdiff

```text
█   █ █   █ █   █ █   █ ████  █████ █████ █████
█   █ █   █ ██  █ █  █  █   █   █   █     █
█████ █   █ █ █ █ ███   █   █   █   ████  ████
█   █ █   █ █  ██ █  █  █   █   █   █     █
█   █  ███  █   █ █   █ ████  █████ █     █
```

**فروق أسطر موحّدة (unified diff) محافظة على البايتات، بلا أي اعتماديات، بلغة Rust.**

</div>

<p align="center">
  <strong>العربية</strong> · <a href="README.md">English</a>
</p>

<div dir="rtl" align="right">

أداة مقارنة أسطر تطبع مقاطع موحّدة وتوضّح بدقة كيف تتصرف. تعمل على البايتات
الخام فلا يوجد ترميز تخطئ فيه، وتنتهي بالرمز 0 أو 1 أو 2 مثل `diff -u`، فتصلح
للسكربتات التي تفحص حالة الخروج فقط.

## التثبيت

```sh
git clone https://github.com/Sifr-Dev/hunkdiff.git
cd hunkdiff
cargo build --release --locked
```

الملف التنفيذي هو `./target/release/hunkdiff`، و`cargo install --path .` يضعه في
`PATH`. اسم الحزمة والأمر `hunkdiff`. وهناك وصفة Arch في `packaging/arch/`.
ولا تحتاج Python 3 إلا للمقارنة التفاضلية.

## شغّله

ملفان من ثلاثة أسطر، بينهما كلمة واحدة:

```sh
printf 'same\nold\nend\n' > old.txt
printf 'same\nnew\nend\n' > new.txt
cp new.txt same.txt
```

```console
$ ./target/release/hunkdiff old.txt new.txt
@@ -1,3 +1,3 @@
 same
-old
+new
 end

$ printf 'same\nnew\nend\n' | ./target/release/hunkdiff old.txt -
@@ -1,3 +1,3 @@
 same
-old
+new
 end

$ ./target/release/hunkdiff same.txt same.txt; echo $?
0

$ ./target/release/hunkdiff old.txt missing.txt; echo $?
hunkdiff: cannot read missing.txt: No such file or directory (os error 2)
2
```

## رموز الخروج

| الرمز | المعنى |
|---|---|
| 0 | المدخلان متطابقان |
| 1 | بينهما اختلاف |
| 2 | خطأ، مثل ملف غير قابل للقراءة أو مدخل أكبر من سقف المصفوفة |

## كيف تتصرف الأداة

- تُقسَّم الأسطر عند LF فقط. ملف CRLF يحتفظ بالحرف `\r` ويُقارَن كجزء من السطر.
- ترميز UTF-8 غير الصالح وبايتات NUL تمر دون تغيير.
- الإخراج مقاطع موحّدة بثلاثة أسطر سياق مثل `diff -u`، لكن بلا أسماء ملفات ولا
  طوابع زمنية. التغييرات التي بينها ستة أسطر مشتركة أو أقل تُدمج في مقطع واحد،
  وسبعة أو أكثر تنفصل.
- عند وجود محاذاتين بنفس الطول تختار الأداة المحاذاة نفسها دائمًا (الحذف أولًا)،
  في كل مرة وعلى كل منصة. في بعض حالات الأسطر المتكررة يختلف ذلك عن GNU diff،
  وكلتاهما محاذاة صحيحة بأقل عدد تعديلات.
- الرمز `-` يقرأ الإدخال القياسي مرة واحدة، و`hunkdiff - -` يقارن ذلك التدفق
  بنفسه.

السياسة الكاملة في [docs/verification.md](docs/verification.md).

## الحدود

- يزداد الزمن والذاكرة بحاصل ضرب عدد أسطر الملفين. المصفوفة محدودة بـ
  67,108,864 خلية (256 ميبيبايت)، وفوق ذلك تنتهي الأداة بالرمز 2 بدل تغيير
  الخوارزمية.
- تُقرأ الملفات كاملة في الذاكرة. لا وضع تدفقي.
- لقطة حزمة Arch في `packaging/arch/` من الإصدار 0.1.1 ولا يعيد CI توليدها.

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

12 اختبار Cargo تعمل على Ubuntu وmacOS وWindows. ومهمة المقارنة التفاضلية على
Ubuntu تقارن 1,018 حالة مع `diff -u` من GNU ونموذج Python مستقل، وتتحقق من كل
مخرج مرتين. الفرق بين 1,018 مطابقة دلالية و900 مطابقة دقيقة لجسم المقطع هو
سياسة التعادل الموثّقة، وليس فشلًا. الأزمنة والذاكرة في
[docs/benchmarks.md](docs/benchmarks.md)، وخط المعالجة في
[docs/architecture.md](docs/architecture.md).

## الترخيص

MIT، انظر [LICENSE](LICENSE).

---

<p align="center">
  <img src="assets/negative-mark.svg" alt="علامة Negative" width="40" height="40"><br>
  <a href="README.md">English</a>
</p>

</div>
