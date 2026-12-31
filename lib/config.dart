// رقم النسخة، نفس اللي بـ pubspec.yaml. في فحص بيتأكد إنهم متطابقين.
const appVersion = '3.7.0';

// عنوان سيرفر الـ API على الاستضافة.
//
// لتجربة سيرفر شغال على جهازك بدون تعديل الكود، من محاكي أندرويد:
//   flutter run --dart-define=API_URL=http://10.0.2.2:3000
// (10.0.2.2 معناه "الكمبيوتر اللي المحاكي شغال عليه")
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://momma-api.onrender.com',
);

// مفتاح إشعارات الويب، من Firebase Console:
// Project settings ثم Cloud Messaging ثم Web Push certificates.
// هاد المفتاح العام، فعادي يكون بالكود.
const vapidKey =
    'BP9wJ59u4TvRp1DQojEsmcq7V2dAMOey75xQ2Tjr4l-wpGddpCY7QyhsYJgPFs7oYvCj7vtt_b8w1e_Lje6AqrE';

// إيميل التواصل بسياسة الخصوصية. إذا غيّرته، غيّره كمان بـ web/privacy.html.
const supportEmail = 'mh312zz22@gmail.com';
