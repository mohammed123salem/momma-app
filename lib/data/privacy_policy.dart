import '../config.dart';

// نص سياسة الخصوصية: [إنجليزي، عربي].
//
// نفس النص موجود بـ web/privacy.html، لأن متاجر التطبيقات بدها رابط عام.
// عدّل الاثنين مع بعض. في فحص بـ widget_test.dart بيتأكد إنهم متطابقين.
class PolicySection {
  const PolicySection(this.title, this.body);

  final List<String> title;
  final List<String> body;
}

const privacyPolicy = [
  PolicySection(
    ['About this policy', 'عن هذه السياسة'],
    [
      'Momma is a fashion store app made as a portfolio demo. Orders are not real and no payment is taken. This page explains what the app saves about you, why, and how to remove it. Last updated: 31 December 2026.',
      'تطبيق Momma متجر أزياء صُمّم كعرض ضمن معرض أعمال. الطلبات غير حقيقية ولا يُسحب أي مبلغ. توضح هذه الصفحة ما يحفظه التطبيق عنك، ولماذا، وكيف تحذفه. آخر تحديث: 31 ديسمبر 2026.',
    ],
  ),
  PolicySection(
    ['What we save', 'ما الذي نحفظه'],
    [
      '• Your name and email, to create your account. If you sign in with Google, we receive them, and your Google profile photo link, from Google.\n'
          '• Your phone and delivery address, if you enter them.\n'
          '• Your cart, favorites, orders, ratings and reviews, and the discount codes you used.\n'
          '• If you turn on notifications: an identifier for your device, and your language.\n'
          '• If the app runs into an error: what went wrong, the type of device and the app version, without your name or account.',
      '• اسمك وبريدك الإلكتروني لإنشاء حسابك. وإن سجّلت الدخول عبر Google فنحصل عليهما، مع رابط صورة حسابك، من Google.\n'
          '• هاتفك وعنوان التوصيل إن أدخلتهما.\n'
          '• سلتك ومفضلتك وطلباتك وتقييماتك ومراجعاتك، وأكواد الخصم التي استخدمتها.\n'
          '• إن فعّلت الإشعارات: معرّف لجهازك، ولغتك.\n'
          '• إن حدث خطأ في التطبيق: وصف الخطأ ونوع الجهاز ونسخة التطبيق، دون اسمك أو حسابك.',
    ],
  ),
  PolicySection(
    ['What we do not do', 'ما الذي لا نفعله'],
    [
      '• We do not sell your data or show ads.\n'
          '• We do not track your location, and we do not read your contacts.\n'
          '• We never see your password. Google Firebase handles it for us.\n'
          '• We do not ask for card details.',
      '• لا نبيع بياناتك ولا نعرض إعلانات.\n'
          '• لا نتتبع موقعك ولا نقرأ جهات اتصالك.\n'
          '• لا نرى كلمة مرورك أبدًا، فخدمة Google Firebase تتولاها عنا.\n'
          '• لا نطلب بيانات بطاقتك.',
    ],
  ),
  PolicySection(
    ['Why we use it', 'لماذا نستخدمها'],
    [
      'Only to run the store: to sign you in, handle your orders, keep your cart on all your devices, and tell you when an order changes. The store admin can see your name, phone, address and order details for orders you place.',
      'لتشغيل المتجر فقط: لتسجيل دخولك، ومعالجة طلباتك، وحفظ سلتك على كل أجهزتك، وإخبارك عند تغيّر حالة طلبك. ويرى مدير المتجر اسمك وهاتفك وعنوانك وتفاصيل الطلبات التي ترسلها.',
    ],
  ),
  PolicySection(
    ['Who stores it', 'أين تُحفظ'],
    [
      'Two services store or process data for us: Google Firebase (accounts, database, website and notifications) and Render (our server). Their servers may be outside your country, and they may log technical details such as your IP address to keep the service safe.',
      'تحفظ البيانات أو تعالجها خدمتان نيابةً عنا: Google Firebase (الحسابات وقاعدة البيانات والموقع والإشعارات) وRender (خادمنا). قد تكون خوادمهما خارج بلدك، وقد تسجلان بيانات تقنية مثل عنوان IP لحماية الخدمة.',
    ],
  ),
  PolicySection(
    ['Delete your account', 'حذف حسابك'],
    [
      'In the app, open Profile, then Delete account. This removes your account, name, phone, address, cart, favorites, reviews and registered devices right away. Orders that have not shipped are cancelled.\n'
          'We keep past orders without your name, phone, address or review: only the products, prices, date and star rating.\n'
          'If an order is on its way, you can delete your account after it is delivered.\n'
          'If you cannot open the app, email us from the address you signed up with and we will delete it for you.',
      'في التطبيق، افتح «حسابي» ثم «حذف الحساب». يُحذف فورًا حسابك واسمك وهاتفك وعنوانك وسلتك ومفضلتك ومراجعاتك وأجهزتك المسجّلة، وتُلغى الطلبات التي لم تخرج للتوصيل.\n'
          'نحتفظ بالطلبات السابقة دون اسمك أو هاتفك أو عنوانك أو مراجعتك: المنتجات والأسعار والتاريخ وعدد النجوم فقط.\n'
          'إن كان لديك طلب في الطريق، فيمكنك حذف حسابك بعد توصيله.\n'
          'وإن تعذّر عليك فتح التطبيق، فراسلنا من البريد الذي سجّلت به وسنحذفه لك.',
    ],
  ),
  PolicySection(
    ['Your choices', 'خياراتك'],
    [
      'You can change your name, phone and address in Edit profile, and turn notifications off in Profile, at any time. You can also email us to ask for a copy of your data.',
      'يمكنك في أي وقت تغيير اسمك وهاتفك وعنوانك من «تعديل الحساب»، وإيقاف الإشعارات من «حسابي». ويمكنك أيضًا مراسلتنا لطلب نسخة من بياناتك.',
    ],
  ),
  PolicySection(
    ['Children', 'الأطفال'],
    [
      'The app is not meant for children under 13. If you think a child has made an account, email us and we will delete it.',
      'التطبيق غير موجّه للأطفال دون 13 عامًا. إن كنت تظن أن طفلًا أنشأ حسابًا، فراسلنا وسنحذفه.',
    ],
  ),
  PolicySection(
    ['Contact us', 'تواصل معنا'],
    [
      'Questions about your privacy: $supportEmail\n'
          'If this policy changes, we will update it here and change the date at the top.',
      'لأي سؤال عن خصوصيتك: $supportEmail\n'
          'إن تغيّرت هذه السياسة فسنحدّثها هنا ونغيّر التاريخ في أعلاها.',
    ],
  ),
];
