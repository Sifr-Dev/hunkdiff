<div dir="rtl" align="right">

# قياسات الأداء

[English](../benchmarks.md) | **العربية**

فروق بين ملفين نصيين من 4,000 سطر مع 100 سطر متغير، بناء الإصدار، ومخزن صفحات
دافئ. مصفوفة DP لهذا الزوج 4001 × 4001، أي نحو 16.0 مليون خلية.

- **الجهاز:** AMD Ryzen 7 7435HS (8 أنوية، 16 خيطًا)، 15 GiB RAM، Linux
  7.3.6-zen1-1-zen. Rust 1.100.0، ملف الإصدار.
- **المدخل:** ملفان بحجم 76 KiB و77 KiB، مولّدان مرة واحدة؛ كل سطر رقم 40 في
  الملف الثاني أُضيفت إليه كلمة.
- **الطريقة:** `/usr/bin/time -f "%e s %M KB"` حول استدعاء واحد، والمخرج مُهمَل،
  وثلاث تشغيلات. تخرج الأداتان بـ 1 لأن الملفين مختلفان.

| الأداة | الزمن | ذروة RSS |
|---|---|---|
| `hunkdiff` | 0.05 s | 65 MB |
| GNU `diff -u` | أقل من 0.01 s | 4.7 MB |

المصفوفة وحدها `4 bytes × 16.0 M = 64 MB`، وهذا هو التصميم كله: تقايض DP الذاكرة
بـ LCS بسيط ومثبَت الأمثلية. يستخدم GNU diff خوارزمية Myers بذاكرة أصغر بكثير.
هذا ليس ادعاء إنتاجية للمدخلات الكبيرة، لأن DP تربيعي `O(n·m)` بالبناء ويتوقف عند
67,108,864 خلية.

لتكراره:

```sh
python3 - <<'PY'
lines = [f"line {i:05d} content" for i in range(4000)]
open("a.txt", "w").write("\n".join(lines) + "\n")
changed = list(lines)
for i in range(0, 4000, 40):
    changed[i] = changed[i] + " changed"
open("b.txt", "w").write("\n".join(changed) + "\n")
PY
/usr/bin/time -f "%e s %M KB" ./target/release/hunkdiff a.txt b.txt > /dev/null
/usr/bin/time -f "%e s %M KB" diff -u a.txt b.txt > /dev/null
```

</div>
