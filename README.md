# دستیار شخصی زهرا

اپلیکیشن فارسی و راست‌به‌چپ «دستیار شخصی زهرا» با Flutter برای اندروید (و دسکتاپ/ویندوز):

1. **مقاله** — جست‌وجوی مقاله بر اساس موضوع و بازه تاریخ شمسی + ترجمه/خلاصه فارسی + نشانک‌گذاری
2. **کارها** — مدیریت کارها و یادآوری با اعلان محلی
3. **مالی** — ثبت درآمد/هزینه، نمودار و خلاصه ماهانه
4. **تغذیه** — محاسبه کالری، BMR/TDEE، وزن هدف و پیشنهاد غذاهای ایرانی
5. **تنظیمات** — پشتیبان‌گیری و بازیابی پایگاه داده محلی

همه داده‌ها به‌صورت محلی در SQLite ذخیره می‌شوند و برنامه جز برای جست‌وجوی مقاله/ترجمه به اینترنت نیاز ندارد.

---

## ساختار پروژه

```
hamrah_man/
├── pubspec.yaml
├── analysis_options.yaml
├── .env.example
├── .gitignore
├── README.md
├── assets/
│   └── fonts/
│       └── Vazir.ttf
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── jalali.dart          # تبدیل و قالب‌بندی تاریخ شمسی
│   │   └── theme.dart           # تم، رنگ‌ها و Snackbar سراسری
│   ├── models/
│   │   └── models.dart          # TaskItem, Transaction, FoodEntry, Article, UserProfile
│   ├── services/
│   │   ├── database_service.dart
│   │   ├── notification_service.dart
│   │   ├── config_service.dart
│   │   ├── env_io.dart
│   │   ├── article_service.dart
│   │   └── meal_service.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── tasks_screen.dart
│   │   ├── finance_screen.dart
│   │   ├── nutrition_screen.dart
│   │   ├── articles_screen.dart
│   │   ├── settings_screen.dart
│   │   └── widgets/
│   │       └── date_picker_fa.dart
│   └── widgets/
├── test/
│   └── widget_test.dart
└── android/
    ├── build.gradle
    ├── settings.gradle
    ├── gradle.properties
    ├── local.properties.example
    ├── gradle/wrapper/gradle-wrapper.properties
    └── app/
        ├── build.gradle
        └── src/main/
            ├── AndroidManifest.xml
            ├── kotlin/com/example/hamrah_man/MainActivity.kt
            └── res/
                ├── values/{styles.xml,colors.xml}
                ├── xml/
                └── mipmap-*/ic_launcher.png
```

---

## پیش‌نیازها

- Flutter **3.22 یا بالاتر** (Dart 3.3+) — نصب از <https://docs.flutter.dev/get-started/install>
- Android Studio + Android SDK (API 34 توصیه می‌شود) + JDK 17
- برای ویندوز: Visual Studio 2022 با «Desktop development with C++» (اختیاری)

بررسی نصب:

```bash
flutter doctor
flutter --version
```

---

## ۱) نصب و اجرا

```bash
cd hamrah_man
flutter pub get
```

### اجرا روی اندروید (شبیه‌ساز یا گوشی واقعی)

```bash
# دیدن دستگاه‌ها
flutter devices

# اجرا
flutter run
```

- **شبیه‌ساز:** Android Studio → Device Manager → Create Device → اجرا از طریق `flutter run`.
- **گوشی واقعی:** حالت Developer Options و USB Debugging را روشن کنید، با کابل وصل کنید و `flutter run` بزنید.
- اگر خطای مجوز اعلان دیدید، در اندروید ۱۳+ اولین بار اجازه اعلان خواسته می‌شود؛ در تنظیمات گوشی هم می‌توانید فعال کنید.

### ساخت APK

```bash
flutter build apk --release
# خروجی: build/app/outputs/flutter-apk/app-release.apk
```

برای نصب مستقیم روی گوشی، فایل APK را کپی و نصب کنید (نصب از منابع ناشناس را اجازه دهید).
برای تقسیم بر اساس معماری:

```bash
flutter build apk --split-per-abi
```

### اجرا روی ویندوز / دسکتاپ

```bash
flutter config --enable-windows-desktop
flutter create --platforms=windows .
flutter pub get
flutter run -d windows
```

> نکته: پوشه‌های `windows/` و `linux/` به‌صورت پیش‌فرض در این پروژه نیستند؛ دستور `flutter create --platforms=windows .` آن‌ها را می‌سازد. اگر پکیج‌های بومی مثل `sqflite` روی دسکتاپ نیاز به پیاده‌سازی داشتند، `sqflite_common_ffi` را اضافه کنید (برای اندروید لازم نیست).

---

## ۲) تنظیم کلیدهای API (بدون هاردکد)

هیچ کلیدی در کد نیست. دو روش دارید:

### الف) `--dart-define` (پیشنهادی برای موبایل)

```bash
flutter run \
  --dart-define=ARTICLE_SEARCH_PROVIDER=tavily \
  --dart-define=ARTICLE_SEARCH_API_KEY=YOUR_KEY \
  --dart-define=TRANSLATOR_API_KEY=YOUR_KEY \
  --dart-define=TRANSLATOR_BASE_URL=https://api.openai.com/v1 \
  --dart-define=TRANSLATOR_MODEL=gpt-4o-mini
```

برای ساخت APK همین پرچم‌ها را به `flutter build apk --release` اضافه کنید.

### ب) فایل `.env` (برای دسکتاپ/توسعه)

```bash
cp .env.example .env
```

سپس مقادیر را در `.env` پر کنید. فایل `.env` در `.gitignore` است و نباید در گیت قرار بگیرد.

اگر کلید خالی باشد:
- جست‌وجوی مقاله پیام راهنمای فارسی نشان می‌دهد و برنامه کرش نمی‌کند.
- ترجمه به‌صورت محلی (خلاصه فارسی) انجام می‌شود.

سرویس‌های پشتیبانی‌شده برای جست‌وجو: `tavily`، `serpapi`، `newsapi`.

---

## ۳) پایگاه داده و پشتیبان‌گیری/بازیابی

- فایل پایگاه داده: `hamrah_man.db` در پوشه داکیومنت‌های اپ (اندروید: `/data/user/0/com.example.hamrah_man/app_flutter/`).
- مسیر دقیق در صفحه **تنظیمات** نمایش داده می‌شود.

### پشتیبان‌گیری (از داخل برنامه)

1. به بخش **تنظیمات** بروید.
2. روی **«ساخت نسخه پشتیبان»** بزنید.
3. فایل `hamrah_man_backup_YYYY-MM-DD.db` ساخته می‌شود و می‌توانید آن را با Share به فضای ابری/گوشی دیگر بفرستید.

### بازیابی

1. فایل `.db` پشتیبان را روی گوشی داشته باشید.
2. در **تنظیمات** روی **«بازیابی از فایل پشتیبان»** بزنید و فایل را انتخاب کنید.
3. پس از تأیید، پایگاه داده جایگزین و برنامه تازه‌سازی می‌شود.

> هشدار: بازیابی، داده‌های فعلی را کامل جایگزین می‌کند.

### پشتیبان دستی با ADB (اختیاری)

```bash
adb exec-out run-as com.example.hamrah_man cat databases/hamrah_man.db > backup.db
```

---

## ۴) تست و بررسی کد

```bash
flutter analyze
flutter test
```

---

## رفع اشکال‌های رایج

| مشکل | راه‌حل |
|---|---|
| خطای `coreLibraryDesugaring` | مطمئن شوید `android/app/build.gradle` شامل `coreLibraryDesugaringEnabled = true` و وابستگی `desugar_jdk_libs` است. |
| اعلان‌ها در اندروید ۱۳+ نمی‌آیند | مجوز اعلان را در تنظیمات گوشی فعال کنید و `SCHEDULE_EXACT_ALARM` را بررسی کنید. |
| خطای گریدل / نسخه Java | از JDK 17 استفاده کنید و `flutter doctor -v` را بررسی کنید. |
| جست‌وجوی مقاله کار نمی‌کند | کلید API را با `--dart-define` تنظیم کنید یا `.env` بسازید. |
| فونت فارسی درست نمایش داده نمی‌شود | وجود `assets/fonts/Vazir.ttf` و بخش `fonts` در `pubspec.yaml` را بررسی کنید. |

---

## سلب مسئولیت

محاسبات کالری و پیشنهادهای غذایی جنبه راهنمایی عمومی دارند و جایگزین مشاوره پزشک یا متخصص تغذیه نیستند.

---

## ساخت خودکار APK با GitHub Actions (بدون نصب Flutter)

پروژه شامل فایل `.github/workflows/build.yml` است. با هر بار آپلود کد به شاخه `main`:

1. GitHub به‌صورت خودکار APK را می‌سازد.
2. در تب **Actions** → آخرین اجرا → بخش **Artifacts** فایل `Zahra-Personal-Assistant-APK` قابل دانلود است.
3. اگر یک **Release** با تگ بسازید (مثلاً `v1.0.0`)، همان APK به‌صورت خودکار به Releases اضافه می‌شود و لینک مستقیم دارد.

نکته: اگر کلید API می‌خواهید، در GitHub به **Settings → Secrets and variables → Actions → New repository secret** بروید و این‌ها را اضافه کنید:
`ARTICLE_SEARCH_API_KEY`، `TRANSLATOR_API_KEY` (اختیاری: `ARTICLE_SEARCH_PROVIDER`، `TRANSLATOR_BASE_URL`، `TRANSLATOR_MODEL`).
