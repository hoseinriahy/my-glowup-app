# راهنمای ساخت APK با GitHub (بدون نصب هیچ نرم‌افزاری)

## ۱) ساخت حساب و مخزن
1. وارد <https://github.com> شوید (اگر حساب ندارید Sign up کنید).
2. روی علامت **+** بالا سمت راست → **New repository**.
3. Repository name: `zahra-assistant`
4. گزینه **Public** را انتخاب کنید (رایگان و Actions رایگان).
5. تیک **Add a README file** را نزنید.
6. **Create repository**.

## ۲) آپلود فایل‌ها
ساده‌ترین راه بدون Git:
1. در صفحه مخزن روی **uploading an existing file** کلیک کنید.
2. کل محتوای پوشه `hamrah_man` را با موس بکشید و رها کنید
   (پوشه‌ها و فایل‌های مخفی مثل `.github` و `.gitignore` هم باید آپلود شوند؛
   در ویندوز اگر پوشه `.github` را نمی‌بینید: View → Show → Hidden items).
3. پایین صفحه **Commit changes** را بزنید.

> نکته: فایل `.env` را آپلود نکنید (در `.gitignore` هست).

## ۳) دیدن ساخت خودکار APK
1. بالای مخزن روی تب **Actions** کلیک کنید.
2. اجرای «ساخت APK دستیار شخصی زهرا» را باز کنید.
3. منتظر بمانید تا تیک سبز بخورد (حدود ۵ تا ۱۰ دقیقه).
4. پایین صفحه در بخش **Artifacts** روی `Zahra-Personal-Assistant-APK` کلیک کنید؛ فایل ZIP دانلود می‌شود که داخلش `Zahra-Personal-Assistant.apk` است.

## ۴) ساخت لینک مستقیم دانلود (Releases)
1. در صفحه اصلی مخزن روی **Releases** (سمت راست) → **Create a new release**.
2. در **Choose a tag** عبارت `v1.0.0` را تایپ و **Create new tag** را بزنید.
3. عنوان: `نسخه 1.0.0` — توضیح دلخواه.
4. **Publish release**.
5. چند دقیقه بعد، در همان صفحه Release فایل `Zahra-Personal-Assistant.apk` اضافه می‌شود و لینک مستقیم دارد.

## ۵) نصب روی گوشی
1. لینک APK را در مرورگر گوشی باز کنید و دانلود کنید.
2. فایل را باز کنید؛ اگر پیام «نصب از منابع ناشناس» آمد، اجازه دهید.
3. **Install** → **Open**.

## ۶) (اختیاری) کلیدهای API
در GitHub: **Settings → Secrets and variables → Actions → New repository secret**
و این‌ها را اضافه کنید:
- `ARTICLE_SEARCH_API_KEY`
- `TRANSLATOR_API_KEY`
- (اختیاری) `ARTICLE_SEARCH_PROVIDER`، `TRANSLATOR_BASE_URL`، `TRANSLATOR_MODEL`

بعد از افزودن Secret، به تب **Actions** بروید و اجرای قبلی را با **Re-run all jobs** دوباره اجرا کنید.
