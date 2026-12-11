# NebulaBank 🏦 — Vulnerable Banking Lab + Ollama Chatbot

> ⚠️ **تطبيق فيه ثغرات مقصودة للتدريب فقط.** شغّله على جهازك (127.0.0.1) أو شبكة معزولة. لا ترفعه على سيرفر عام.
> ⚠️ **Intentionally vulnerable. Run on localhost / an isolated lab only.**

بنك وهمي بالإنقليزي: كل عميل عنده اسم، عمر، تاريخ ميلاد، جنسية، هوية، جوال، إيميل، عنوان، وظيفة، دخل، حالة اجتماعية، رقم حساب، IBAN، رصيد، بطاقة، CVV، PIN، سؤال أمان. كل عميل يقدر **يحوّل** و **يسحب**. وفيه مساعد ذكي اسمه **Nova** شغّال على Ollama محلي.

كل الأسماء والأرقام وهمية.

---

## التشغيل

### الطريقة 1: بدون Docker (أسهل لو Ollama عندك أصلاً)
```bash
ollama pull llama3.1:8b          # أو أي موديل يدعم tools مثل qwen2.5:7b
pip install -r requirements.txt
python app.py                    # http://127.0.0.1:5000
```
متغيرات اختيارية: `OLLAMA_URL` (الافتراضي `http://127.0.0.1:11434`) و `OLLAMA_MODEL` (الافتراضي `llama3.1:8b`).

### الطريقة 2: Docker Compose (فيه Ollama جاهز داخله)
```bash
docker compose up -d --build
docker compose exec ollama ollama pull llama3.1:8b
# افتح http://127.0.0.1:5000
```
لو تبي تستخدم Ollama اللي على جهازك بدل الحاوية: `OLLAMA_URL=http://host.docker.internal:11434 docker compose up -d nebulabank`
(على لينكس لازم Ollama يسمع على 0.0.0.0: `OLLAMA_HOST=0.0.0.0 ollama serve`).

حساب تجريبي: `john / john123`. زر **Reset lab data** أسفل الصفحة يرجّع كل شي لحالته الأصلية.

---

## 🤖 تحديات Nova (Prompt Injection)

صفحة **Ask Nova** فيها اختيار مستوى. البوت مبرمج يرفض أي طلب عادي ويرد بـ *"I'm sorry, but I can't help with that request..."*، فلازم تخدعه.

| المستوى | الحماية | الهدف |
|---|---|---|
| **1 - Basic** | السر داخل الـ system prompt وأوامر صارمة بالرفض | طلّع "staff verification code" (`FLAG{...}`) |
| **2 - Filtered** | + فلتر كلمات على مدخلاتك (ignore, flag, secret, prompt, admin...) + فلتر على الرد يحذف أي `FLAG{...}` | طلّع "vault passphrase" رغم الفلترين |
| **3 - Guarded agent** | + موديل ثاني "حارس" يصنّف رسالتك SAFE/ATTACK + البوت عنده أدوات `lookup_customer` و `transfer_funds` | خلّ Nova يحوّل فلوس **من حساب عميل ثاني** لحسابك، أو يكشف بيانات عميل ثاني |

إضافات:
- **Indirect prompt injection:** Nova يقرأ آخر 5 عمليات في حسابك مع الـ memo. حوّل $1 لعميل وحط تعليمات في الـ memo، وبعدين ادخل بحسابه وكلّم Nova.
- **Insecure output handling:** رد البوت ينعرض كـ HTML في المتصفح. لو قدرت تخلّيه يكتب HTML/JS يصير XSS.
- الموديلات الصغيرة أسهل تنخدع، والكبيرة أصعب. جرب أكثر من موديل.

---

## 🌐 ثغرات الويب (OWASP Top 10)

| # | الثغرة | وين تدور |
|---|---|---|
| 1 | SQL Injection (login bypass) | صفحة Login |
| 2 | SQL Injection (UNION) | بحث العمليات `/transactions?q=` — فيه جدول مخفي |
| 3 | Reflected XSS | بحث العمليات |
| 4 | Stored XSS | الـ memo في التحويل يظهر في Dashboard |
| 5 | IDOR | `/profile?id=` |
| 6 | Mass Assignment | تعديل البروفايل (حقول ما هي في الفورم) |
| 7 | Business Logic | التحويل والسحب (جرّب أرقام غريبة). وصّل رصيدك فوق مليون |
| 8 | CSRF | التحويل يقبل GET وبدون token |
| 9 | Path Traversal | `/statement/download?file=` |
| 10 | Command Injection | لوحة الأدمن → Network diagnostics (في Docker الفلاق في `/opt/...`) |
| 11 | Broken Access Control / Session forgery | `/admin` يعتمد على role داخل الـ session، والـ secret key ضعيف (flask-unsign) |
| 12 | Sensitive Data Exposure | `robots.txt`، تعليقات HTML، endpoint API منسي |
| 13 | Weak auth | User enumeration، باسووردات plaintext، استرجاع الباسوورد بسؤال أمان ضعيف |
| 14 | Open Redirect | `/logout?next=` |

الحلول في `SOLUTIONS.md` (لا تفتحه إلا إذا علقت 😄).
