# Momma App

A bilingual (English and Arabic) clothing store app built with Flutter.

- Light and dark themes, full right-to-left layout in Arabic
- Firebase Auth: email with verification link, Google sign-in, password reset
- Search in both languages, categories, price filter and sorting
- Favorites, cart with undo, checkout, order tracking, cancel and rating
- Loading skeleton, error screen with retry, pull to refresh
- Cloud Firestore with security rules, live order updates, and an admin screen
- State handled with `setState` and `StreamBuilder`

This is a portfolio project. Products and card payment are demo data.

---

## التشغيل والربط مع Firebase

بحاجة Flutter 3.29 أو أحدث، و Node.js (من nodejs.org) لأداة Firebase.

### 1. مجلد أندرويد

```bash
flutter create . --org com.mommafashions --project-name momma_app --platforms=android
flutter pub get
```

### 2. ربط المشروع

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --project=momma-app-2cff7 --platforms=android
```

آخر أمر بيعمل ملف `lib/firebase_options.dart`. قبله الكود بيعطي خطأ إن الملف ناقص، وهاد طبيعي.

### 3. قواعد الحماية

افتح Firebase Console ثم Firestore Database ثم Rules. امسح الموجود، والصق محتوى `firestore.rules`، واضغط Publish.

### 4. أول تشغيل

`flutter run`، ثم اعمل حساب بإيميل حقيقي، وافتح رابط التأكيد من بريدك.

### 5. المدير والمنتجات

1. من Console: ‏Authentication ثم Users، انسخ User UID تبع حسابك.
2. من Firestore ثم Data: ‏Start collection باسم `admins`، والـ Document ID هو الـ UID، وحقل واحد `role` قيمته `admin`.
3. بالتطبيق: سجّل خروج ودخول، وبيظهر "إدارة المتجر" بشاشة حسابي. اضغط "رفع المنتجات التجريبية".

### 6. الدخول بحساب Google

بعد أول تشغيل ناجح:

```bash
cd android
.\gradlew signingReport
cd ..
```

انسخ SHA1 من قسم debug، وضيفه بـ Project settings ثم Your apps ثم Add fingerprint. بعدها أعد أمر `configure` من الخطوة 2، ثم `flutter run`.

إذا نافذة Google سكّرت لحالها بدون دخول، فالـ SHA-1 ناقص أو ما انعاد أمر `configure`.

**على ويندوز:** إذا طلعت رسالة `Building with plugins requires symlink support`، اكتب `start ms-settings:developers` وفعّل Developer Mode.

## البيانات بـ Firestore

| المسار | شو فيه | مين بيوصل |
|---|---|---|
| `products/{id}` | المنتجات | المسجلين يقرأوا، المدير يعدّل |
| `users/{uid}` | الاسم والعنوان والمفضلة والسلة | صاحبه فقط |
| `orders/{id}` | الطلبات بأسعارها وقت الشراء | صاحبها والمدير |
| `admins/{uid}` | المدراء | من Console فقط |

**حدود معروفة:** التطبيق بيتأكد من الأسعار الحالية قبل الطلب، بس القواعد ما بتتحقق من سعر كل منتج داخل الطلب. قبل أي بيع حقيقي، لازم سيرفر (Cloud Functions أو API) يحسب السعر.

## الفحوصات

```bash
flutter analyze
flutter test
```

## أيقونة التطبيق (اختياري)

```bash
flutter pub add dev:flutter_launcher_icons
dart run flutter_launcher_icons
```

الإعدادات جاهزة بملف `flutter_launcher_icons.yaml`. ولتغيير الاسم تحت الأيقونة، عدّل `android:label` بملف `android/app/src/main/AndroidManifest.xml`.

## ترتيب الملفات

| المجلد | شو فيه |
|---|---|
| `lib/l10n` | كل النصوص بالإنجليزي والعربي |
| `lib/theme` | ألوان الفاتح والليلي والخطوط |
| `lib/models` | شكل البيانات |
| `lib/data` | المنتجات التجريبية |
| `lib/services` | الحسابات والمتجر مع Firebase، والإعدادات |
| `lib/widgets` | ويدجتس مشتركة |
| `lib/screens` | الشاشات |

## للتعلم: شو الجديد بهاي النسخة

1. `main.dart`: كيف `setState` بأعلى الشجرة بتغيّر اللغة والمظهر لكل التطبيق.
2. `app_theme.dart`: ‏`ThemeExtension` و `extension` على `BuildContext`.
3. `auth_service.dart` و `store_service.dart`: الحسابات و Firestore والـ transaction.
3. `orders_screen.dart`: ‏`Stream` و `StreamBuilder` للتحديث المباشر.
4. `main_shell.dart`: حالات التحميل الثلاث و `IndexedStack`.
5. `stitch_pattern.dart`: الرسم والحركة بـ `CustomPainter` و `AnimationController`.
6. `product_card.dart`: ‏`Hero` و `AnimatedSwitcher`.

## الخطوط

Bricolage Grotesque و Figtree و Cairo، برخصة SIL Open Font License.
