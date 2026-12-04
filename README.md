<div dir="rtl">

# MoOnZzz AI — تطبيق أندرويد أصلي (Flutter)

**فكّر أبعد. ابتكر بلا حدود.**

تطبيق MoOnZzz AI مبني بـ Flutter كتطبيق أندرويد أصلي، وليس موقع ويب. هذا المستودع يحتوي على المرحلة الأولى (Phase 1) كاملة وقابلة للتشغيل.

## ما يعمل فعلاً الآن (المرحلة الأولى)

- **استوديو الصور** — توليد صور حقيقي ومجاني بدون أي مفتاح API، عبر Pollinations (نموذج Flux). تكتب الوصف، تختار المقاس، وتحصل على صورة فعلية مع زر تحميل/مشاركة.
- **الرئيسية** — لوحة حالة صادقة تعرض كل قسم وحالته: يعمل الآن، أو لم يُبنَ بعد.
- **الإعدادات** — الوضع الداكن/الفاتح، تبديل اللغة عربي/إنجليزي (الواجهة عربية أولاً مع دعم RTL)، ومعلومات النسخة.
- **شاشة البداية** — انتقال سينمائي حقيقي (بدون شريط تقدّم وهمي).
- **التنقّل** — شريط سفلي زجاجي + لوحة أقسام قابلة للسحب.
- **المحادثة الذكية** — شات حقيقي مجاني بدون مفتاح (Pollinations). الحد: رد كل ٤٥ ثانية، والتطبيق بيقولك وبيستنى.
- **معمل الصوت** — تحويل النص لصوت على الجهاز نفسه (TTS)، عربي وإنجليزي، بدون سيرفر ولا مفتاح.
- **استوديو الفيديو** — بيشتغل بمفتاحك من fal.ai. من غير مفتاح مفيش توليد، والشاشة بتقول كده.

## ما لم يُبنَ بعد (ويقولها التطبيق بصراحة)

بقية الأقسام موجودة كأقسام مرئية بحالة **«لم يُبنَ بعد»** — لا أزرار ميتة ولا ردود ذكاء اصطناعي مزيفة:

- الفيديو (يحتاج مفتاح API مثل fal أو Replicate — لا توجد واجهة مجانية دائمة)
- الموسيقى، الصوت، المونتاج، الترجمة، ما بعد الإنتاج، تحسين الوجه، الـ Upscale، الأفاتار، القوالب، الماركت بليس، لوحة الإدارة، الحسابات.

## البناء والتشغيل

```bash
flutter pub get
flutter run                 # على جهاز أو محاكي أندرويد
flutter build apk --debug   # ملف APK للتجربة
flutter build apk --release # ملف APK للنشر
```

المتطلبات: Flutter 3.38+، JDK 17، Android SDK 34/36.

## الهوية البصرية

Midnight Navy `#090D1C` · Deep Black `#08090E` · Chrome Silver `#DCE3F2` · Electric Blue `#547CFF` · Cosmic Violet `#9366FF` · Soft White `#F7F8FC`


## التوقيع (مهم للتحديثات)

ملف الـ APK المنشور موقّع بمفتاح إصدار خاص بـ MoOnZzz AI. المفتاح ومساراته مش موجودين في المستودع (لأسباب أمنية)، ومكانهم:

- الملف: `android/app/moonzzz-release.jks`
- الإعدادات: `android/key.properties` (كلمة السر + الاسم المستعار `moonzzz`)

**من غير نفس المفتاح، أي تحديث جديد مش هيتثبت فوق النسخة القديمة على الموبايل.** لازم تحتفظ بالملف والكلمة السر في مكان آمن.

</div>

---

# MoOnZzz AI — native Android app (Flutter)

**Think beyond. Create without limits.**

MoOnZzz AI is a native Android app built with Flutter. This repository is the complete, runnable Phase 1.

## What actually works in Phase 1

- **Image Studio** — real, free, keyless image generation through Pollinations (Flux model). Type a prompt, pick a size, get a real image, download or share it.
- **Home** — an honest status board listing every section and whether it is live or not built yet.
- **Settings** — dark/light theme, Arabic/English switch (Arabic-first UI with RTL), version info.
- **Splash** — a real cinematic entry transition, not a fake progress bar.
- **Navigation** — glass bottom bar plus a draggable sections sheet.
- **AI Chat** — real keyless chat (Pollinations). One reply every 45 seconds; the app says so and waits instead of faking a fast answer.
- **Voice Lab** — on-device text to speech, Arabic and English, no server, no key.
- **Video Studio** — works with your own fal.ai key. Without a key there is no generation, and the screen says exactly that.

## What is not built yet (and says so in the app)

Every remaining section is visible and labelled **"not built yet"**. No dead buttons, no fake progress, no simulated AI responses.

- Video needs a paid key (fal) - the screen is built, the provider is not free
- Music, editing, translation, post-production, face enhance, upscale, avatar, templates, marketplace, admin, agents, research, documents, accounts.


## Signing (required for updates)

The published APK is signed with a MoOnZzz AI release key. The keystore is deliberately not in this repository:

- Keystore: `android/app/moonzzz-release.jks`
- Config: `android/key.properties` (password + alias `moonzzz`)

**Without that exact keystore, a new build will not install over the existing app on the phone.** Keep the file and its password somewhere safe.

## Build

```bash
flutter pub get
flutter run
flutter build apk --debug
flutter build apk --release
```

Requires Flutter 3.38+, JDK 17, Android SDK 34/36.

## Stack

Flutter 3.38 · Dart 3.10 · flutter_animate · http · shared_preferences · share_plus · path_provider

## License

MIT — see [LICENSE](LICENSE).

---

Designed by Mina Monir · صمّمه مينا منير
