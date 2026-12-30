// عنوان سيرفر الـ API على الاستضافة.
//
// لتجربة سيرفر شغال على جهازك بدون تعديل الكود، من محاكي أندرويد:
//   flutter run --dart-define=API_URL=http://10.0.2.2:3000
// (10.0.2.2 معناه "الكمبيوتر اللي المحاكي شغال عليه")
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'https://momma-api.onrender.com',
);
