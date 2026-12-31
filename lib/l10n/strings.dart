import 'package:flutter/widgets.dart';

import '../models/delivery.dart';
import '../models/models.dart';

// كل نصوص التطبيق: [إنجليزي، عربي].
// لإضافة نص جديد: ضيف سطر هون، واستخدمه بـ context.tr('key').
const strings = <String, List<String>>{
  // عام
  'back': ['Back', 'رجوع'],
  'retry': ['Try again', 'حاول مرة أخرى'],
  'undo': ['Undo', 'تراجع'],
  'clear': ['Clear', 'مسح'],
  'load_failed': ['We could not load the shop', 'تعذّر تحميل المتجر'],
  'load_failed_text': [
    'Check your connection and try again.',
    'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.',
  ],
  'network_error': [
    'Something went wrong. Check your connection and try again.',
    'حدث خطأ. تأكد من اتصالك ثم حاول مرة أخرى.',
  ],

  // البداية
  'tagline': [
    'Clothes for the days you actually have.',
    'ملابس تناسب أيامك كما هي.',
  ],
  'get_started': ['Get started', 'ابدأ الآن'],
  'skip': ['Skip', 'تخطي'],
  'next': ['Next', 'التالي'],
  'start_shopping': ['Start shopping', 'ابدأ التسوق'],
  'slide1_title': ['Find your fit', 'اعثر على ما يناسبك'],
  'slide1_text': [
    'Browse dresses, tops, outerwear and more, all in one place.',
    'فساتين وقمصان ومعاطف وغيرها، كلها في مكان واحد.',
  ],
  'slide2_title': ['Add it to your cart', 'أضفه إلى سلتك'],
  'slide2_text': [
    'Pick a size, choose how many, and keep favorites for later.',
    'اختر المقاس والكمية، واحفظ ما يعجبك لوقت لاحق.',
  ],
  'slide3_title': ['Enjoy your order', 'استمتع بطلبك'],
  'slide3_text': [
    'Track every order from checkout to your door.',
    'تابع كل طلب من لحظة الشراء حتى باب بيتك.',
  ],

  // الدخول
  'welcome_back': ['Welcome back', 'أهلًا بعودتك'],
  'sign_in_text': [
    'Sign in to pick up where you left off.',
    'سجّل الدخول لتكمل من حيث توقفت.',
  ],
  'sign_in': ['Sign in', 'تسجيل الدخول'],
  'email': ['Email', 'البريد الإلكتروني'],
  'password': ['Password', 'كلمة المرور'],
  'password_hint': ['At least 6 characters', '6 أحرف على الأقل'],
  'show_password': ['Show password', 'إظهار كلمة المرور'],
  'hide_password': ['Hide password', 'إخفاء كلمة المرور'],
  'forgot_password': ['Forgot password?', 'نسيت كلمة المرور؟'],
  'new_here': ['New here?', 'جديد هنا؟'],
  'create_account': ['Create account', 'إنشاء حساب'],
  'google': ['Continue with Google', 'المتابعة بحساب Google'],
  'sign_up_title': ['Create your account', 'أنشئ حسابك'],
  'sign_up_text': [
    'It takes less than a minute.',
    'لن يستغرق الأمر أكثر من دقيقة.',
  ],
  'full_name': ['Full name', 'الاسم الكامل'],
  'name_hint': ['Your name', 'اسمك'],
  'confirm_password': ['Confirm password', 'تأكيد كلمة المرور'],
  'confirm_hint': ['Type it again', 'اكتبها مرة أخرى'],
  'have_account': ['Already have an account?', 'لديك حساب؟'],
  'verify_title': ['Check your email', 'تحقق من بريدك'],
  'verify_text': [
    'We sent a link to {email}. Open it, then come back here. If you do not see it, check your spam folder.',
    'أرسلنا رابطًا إلى {email}. افتحه ثم عُد إلى هنا. إن لم تجده، فابحث في البريد غير المرغوب.',
  ],
  'verify_done': ['I opened the link', 'فتحت الرابط'],
  'verify_not_yet': [
    'Your email is not confirmed yet. Open the link first.',
    'لم يتم تأكيد بريدك بعد. افتح الرابط أولًا.',
  ],
  'verify_resend': ['Send the link again', 'إعادة إرسال الرابط'],
  'verify_wait': ['Send again in {n}s', 'إعادة الإرسال بعد {n} ث'],
  'verify_sent': ['Link sent.', 'تم إرسال الرابط.'],
  'other_account': ['Use another account', 'استخدام حساب آخر'],
  'reset_title': ['Reset your password', 'استعادة كلمة المرور'],
  'reset_text': [
    'Enter your email and we will send you a reset link.',
    'أدخل بريدك وسنرسل لك رابط الاستعادة.',
  ],
  'send_link': ['Send reset link', 'إرسال الرابط'],
  'link_sent': [
    'If this email has an account, a reset link is on its way.',
    'إن كان لهذا البريد حساب، فسيصلك رابط الاستعادة.',
  ],

  // أخطاء الحقول
  'err_email': [
    'Enter a valid email, like you@example.com',
    'أدخل بريدًا صحيحًا مثل you@example.com',
  ],
  'err_password': ['Use at least 6 characters', 'استخدم 6 أحرف على الأقل'],
  'err_required': ['This field is required', 'هذا الحقل مطلوب'],
  'err_match': [
    'The two passwords do not match',
    'كلمتا المرور غير متطابقتين',
  ],
  'err_login': [
    'Email or password is not correct.',
    'البريد أو كلمة المرور غير صحيحة.',
  ],
  'err_email_used': [
    'This email already has an account.',
    'يوجد حساب بهذا البريد.',
  ],
  'err_weak': ['Choose a stronger password.', 'اختر كلمة مرور أقوى.'],
  'err_many': [
    'Too many tries. Wait a few minutes and try again.',
    'محاولات كثيرة. انتظر بضع دقائق ثم حاول مجددًا.',
  ],
  'err_disabled': ['This account is disabled.', 'هذا الحساب معطّل.'],
  'err_google': [
    'Google sign-in is not set up correctly yet.',
    'لم يكتمل إعداد الدخول بحساب Google بعد.',
  ],
  'err_popup': [
    'Your browser blocked the sign-in window. Allow pop-ups and try again.',
    'منع المتصفح نافذة الدخول. اسمح بالنوافذ المنبثقة ثم حاول مجددًا.',
  ],
  'err_permission': [
    'You do not have access to do this.',
    'ليست لديك صلاحية لهذا الإجراء.',
  ],
  'err_unknown': [
    'Something went wrong. Try again.',
    'حدث خطأ. حاول مرة أخرى.',
  ],
  'err_gone': [
    'An item is no longer sold, so we removed it from your cart.',
    'أحد المنتجات لم يعد متوفرًا، فأزلناه من سلتك.',
  ],
  'err_stock': [
    'We do not have enough of one item. Check the quantities in the cart.',
    'الكمية المتوفرة من أحد المنتجات لا تكفي. راجع الكميات في السلة.',
  ],
  'err_coupon': [
    'This code is not valid or has ended.',
    'هذا الكود غير صالح أو انتهى.',
  ],
  'err_coupon_used': [
    'You have already used this code.',
    'سبق أن استخدمت هذا الكود.',
  ],
  'err_zone': [
    'Delivery areas have changed. Choose yours again.',
    'تغيّرت مناطق التوصيل. اختر منطقتك من جديد.',
  ],
  'err_product_gone': [
    'This product was deleted.',
    'حُذف هذا المنتج.',
  ],
  'err_notifications': [
    'We could not turn on notifications. Check your connection and try again.',
    'تعذّر تشغيل الإشعارات. تأكد من اتصالك ثم حاول مرة أخرى.',
  ],
  'err_on_the_way': [
    'You have an order on its way. You can delete your account after it is delivered.',
    'لديك طلب في الطريق. يمكنك حذف حسابك بعد توصيله.',
  ],
  'err_admin_account': [
    'This account manages the store, so it cannot be deleted here.',
    'هذا الحساب يدير المتجر، فلا يمكن حذفه من هنا.',
  ],
  'err_photo': [
    'We could not use this photo. Try another one.',
    'تعذّر استخدام هذه الصورة. جرّب صورة أخرى.',
  ],
  'err_price': [
    'Some prices changed. Check the new total, then order again.',
    'تغيّرت بعض الأسعار. راجع الإجمالي الجديد ثم أكّد الطلب.',
  ],
  'err_cancel': [
    'This order is already on its way, so it cannot be cancelled.',
    'خرج الطلب للتوصيل، فلا يمكن إلغاؤه.',
  ],

  // التبويبات
  'home': ['Home', 'الرئيسية'],
  'search': ['Search', 'البحث'],
  'favorites': ['Favorites', 'المفضلة'],
  'cart': ['Cart', 'السلة'],
  'profile': ['Profile', 'حسابي'],

  // المتجر
  'banner_title': ['The stitched edit', 'مجموعة التطريز'],
  'banner_text': [
    'Cross-stitch details on everyday basics.',
    'لمسات مطرزة على ملابس كل يوم.',
  ],
  'new_in': ['New in', 'وصل حديثًا'],
  'search_hint': ['Dress, tee, blazer', 'فستان، قميص، سترة'],
  'no_results': ['Nothing found', 'لا توجد نتائج'],
  'no_results_text': [
    'Try another word or change the filters.',
    'جرّب كلمة أخرى أو غيّر الفلاتر.',
  ],
  'reset_filters': ['Reset filters', 'إعادة ضبط الفلاتر'],
  'filter': ['Sort and filter', 'الترتيب والفلترة'],
  'sort_by': ['Sort by', 'الترتيب حسب'],
  'sort_newest': ['Newest', 'الأحدث'],
  'sort_low': ['Price: low to high', 'السعر: من الأقل'],
  'sort_high': ['Price: high to low', 'السعر: من الأعلى'],
  'price_up_to': ['Price up to {price}', 'السعر حتى {price}'],
  'show_results': ['Show results', 'عرض النتائج'],
  'size': ['Size', 'المقاس'],
  'size_value': ['Size {size}', 'المقاس {size}'],
  'quantity': ['Quantity', 'الكمية'],
  'quantity_value': ['Quantity {n}', 'الكمية {n}'],
  'fewer': ['Fewer', 'تقليل'],
  'more': ['More', 'زيادة'],
  'add_to_cart': ['Add to cart, {price}', 'أضف إلى السلة، {price}'],
  'sold_out': ['Sold out', 'نفدت الكمية'],
  'only_left': ['Only {n} left', 'بقي {n} فقط'],
  'also_like': ['You may also like', 'قد يعجبك أيضًا'],
  'fav_add': ['Save to favorites', 'إضافة إلى المفضلة'],
  'fav_remove': ['Remove from favorites', 'إزالة من المفضلة'],
  'no_favorites': ['No favorites yet', 'لا توجد مفضلات بعد'],
  'no_favorites_text': [
    'Tap the heart on anything you like to keep it here.',
    'اضغط على القلب ليبقى ما يعجبك هنا.',
  ],
  'browse': ['Browse new in', 'تصفح الجديد'],
  'cart_empty': ['Your cart is empty', 'سلتك فارغة'],
  'cart_empty_text': [
    'Items you add will show up here.',
    'ستظهر هنا المنتجات التي تضيفها.',
  ],
  'removed': ['{name} removed', 'أُزيل {name}'],
  'remove': ['Remove {name}', 'إزالة {name}'],

  // الدفع
  'subtotal': ['Subtotal', 'المجموع'],
  'shipping': ['Shipping', 'التوصيل'],
  'total': ['Total', 'الإجمالي'],
  'go_to_payment': ['Go to payment', 'متابعة الدفع'],
  'payment': ['Payment', 'الدفع'],
  'deliver_to': ['Deliver to', 'التوصيل إلى'],
  'add_address': ['Add a delivery address', 'أضف عنوان التوصيل'],
  'address_first': [
    'Add a delivery address first.',
    'أضف عنوان التوصيل أولًا.',
  ],
  'zone': ['Delivery area', 'منطقة التوصيل'],
  'zone_first': ['Choose your delivery area.', 'اختر منطقة التوصيل.'],
  'free': ['Free', 'مجاني'],
  'at_checkout': ['Set at payment', 'يُحدد عند الدفع'],
  'free_left': [
    'Add {price} more for free delivery',
    'أضف بقيمة {price} ليصبح التوصيل مجانيًا',
  ],
  'discount': ['Discount', 'الخصم'],
  'coupon': ['Coupon', 'كود الخصم'],
  'coupon_enter': ['Have a code?', 'لديك كود؟'],
  'coupon_apply': ['Apply', 'تطبيق'],
  'coupon_gives': ['{value} off', 'خصم {value}'],
  'coupon_missing': [
    'Add {price} more to use this code',
    'أضف بقيمة {price} لاستخدام هذا الكود',
  ],
  'pay_with': ['Pay with', 'طريقة الدفع'],
  'pay_cash': ['Cash on delivery', 'الدفع عند الاستلام'],
  'pay_cash_text': ['Pay when your order arrives', 'ادفع عند وصول طلبك'],
  'pay_card': ['Card', 'بطاقة'],
  'pay_card_text': ['Demo only, no real charge', 'للعرض فقط، دون سحب أي مبلغ'],
  'summary': ['Summary', 'الملخص'],
  'place_order': ['Place order, {price}', 'تأكيد الطلب، {price}'],
  'order_placed': ['Your order is placed', 'تم تأكيد طلبك'],
  'order_placed_text': [
    'Order {id} is being prepared. You can follow it in Orders.',
    'نجهّز الآن الطلب {id}. يمكنك متابعته من صفحة الطلبات.',
  ],
  'view_order': ['View order', 'عرض الطلب'],
  'keep_shopping': ['Keep shopping', 'متابعة التسوق'],

  // الطلبات
  'orders': ['Orders', 'الطلبات'],
  'order_id': ['Order {id}', 'الطلب {id}'],
  'no_orders': ['No orders yet', 'لا توجد طلبات بعد'],
  'no_orders_text': [
    'Your orders will show up here.',
    'ستظهر طلباتك هنا.',
  ],
  'placed_on': ['Placed {date}', 'بتاريخ {date}'],
  'st_preparing': ['Preparing', 'قيد التجهيز'],
  'st_onTheWay': ['On the way', 'في الطريق'],
  'st_delivered': ['Delivered', 'تم التوصيل'],
  'st_cancelled': ['Cancelled', 'ملغي'],
  'track': ['Track your order', 'تتبع الطلب'],
  'items': ['Items', 'المنتجات'],
  'delivery': ['Delivery', 'التوصيل'],
  'cancel_order': ['Cancel order', 'إلغاء الطلب'],
  'cancel_title': ['Cancel this order?', 'إلغاء هذا الطلب؟'],
  'cancel_text': [
    'Order {id} will not be delivered. You can order the items again any time.',
    'لن يتم توصيل الطلب {id}. يمكنك طلب المنتجات مجددًا في أي وقت.',
  ],
  'cancel_yes': ['Yes, cancel order', 'نعم، إلغاء الطلب'],
  'cancel_no': ['Keep order', 'الإبقاء على الطلب'],
  'cancelled_msg': ['Order {id} is cancelled.', 'أُلغي الطلب {id}.'],
  'rate_order': ['Rate this order', 'تقييم الطلب'],
  'rate_title': ['How was your order?', 'كيف كان طلبك؟'],
  'rate_more': ['Tell us more (optional)', 'أخبرنا المزيد (اختياري)'],
  'rate_hint': ['Fit, fabric, delivery', 'المقاس، القماش، التوصيل'],
  'rate_send': ['Send rating', 'إرسال التقييم'],
  'rate_pick': [
    'Tap a star to rate your order.',
    'اضغط على نجمة لتقييم طلبك.',
  ],
  'rate_saved': ['Your rating is saved.', 'تم حفظ تقييمك.'],
  'your_rating': ['Your rating', 'تقييمك'],
  'stars': ['{n} of 5 stars', '{n} من 5 نجوم'],

  // الحساب
  'edit_profile': ['Edit profile', 'تعديل الحساب'],
  'phone': ['Phone', 'الهاتف'],
  'phone_hint': ['Your phone number', 'رقم هاتفك'],
  'address': ['Delivery address', 'عنوان التوصيل'],
  'address_hint': ['City, street, building', 'المدينة، الشارع، المبنى'],
  'save': ['Save changes', 'حفظ التغييرات'],
  'saved': ['Your profile is saved.', 'تم حفظ حسابك.'],
  'about': ['About Momma', 'عن Momma'],
  'sign_out': ['Sign out', 'تسجيل الخروج'],
  'privacy': ['Privacy policy', 'سياسة الخصوصية'],
  'privacy_accept': [
    'By continuing, you accept our',
    'بالمتابعة أنت توافق على',
  ],
  'delete_account': ['Delete account', 'حذف الحساب'],
  'delete_intro': [
    'This is permanent, and we cannot bring the account back. Here is what happens:',
    'هذا الإجراء نهائي، ولا يمكننا استعادة الحساب بعده. إليك ما سيحدث:',
  ],
  'delete_point1': [
    'We delete your account, name, phone, address, cart, favorites and reviews.',
    'نحذف حسابك واسمك وهاتفك وعنوانك وسلتك ومفضلتك ومراجعاتك.',
  ],
  'delete_point2': [
    'Orders that have not shipped are cancelled.',
    'تُلغى الطلبات التي لم تخرج للتوصيل.',
  ],
  'delete_point3': [
    'The store keeps past orders without your name or contact details.',
    'يحتفظ المتجر بالطلبات السابقة دون اسمك أو بيانات التواصل معك.',
  ],
  'delete_confirm': ['Delete your account?', 'هل تريد حذف حسابك؟'],
  'delete_confirm_text': [
    'The account {email} will be deleted for good.',
    'سيُحذف الحساب {email} نهائيًا.',
  ],
  'delete_keep': ['Keep my account', 'الإبقاء على حسابي'],
  'delete_done': ['Your account is deleted.', 'تم حذف حسابك.'],
  'settings': ['Settings', 'الإعدادات'],
  'language': ['Language', 'اللغة'],
  'notifications': ['Notifications', 'الإشعارات'],
  'notify_text': [
    'Know when your order status changes',
    'لتعرف متى تتغير حالة طلبك',
  ],
  'notify_blocked': [
    'Turned off for this app. Allow them in your device settings.',
    'الإشعارات موقوفة لهذا التطبيق. اسمح بها من إعدادات جهازك.',
  ],
  'notify_unsupported': [
    'On iPhone, add Momma to your home screen first, then open it from there.',
    'على الآيفون، أضف Momma إلى الشاشة الرئيسية أولًا ثم افتحه منها.',
  ],
  'appearance': ['Appearance', 'المظهر'],
  'theme_system': ['Auto', 'تلقائي'],
  'theme_light': ['Light', 'فاتح'],
  'theme_dark': ['Dark', 'ليلي'],
  'about_text1': [
    'Momma Fashions is a small clothing shop: dresses, basics, outerwear and accessories that work together and hold up to real life.',
    'Momma Fashions متجر ملابس صغير: فساتين وأساسيات ومعاطف وإكسسوارات تتناسق معًا وتتحمل الحياة اليومية.',
  ],
  'about_text2': [
    'The cross-stitch diamond runs through everything we make, from our tees to our totes.',
    'ترى معيّن التطريز في كل ما نصنعه، من القمصان إلى الحقائب.',
  ],
  'version': ['Version {v}', 'الإصدار {v}'],

  // الإدارة
  'admin': ['Manage shop', 'إدارة المتجر'],
  'admin_seed': ['Upload sample products', 'رفع المنتجات التجريبية'],
  'admin_products': ['Products and stock', 'المنتجات والمخزون'],
  'admin_empty_text': [
    'Add your first product, or start with 12 samples.',
    'أضف أول منتج، أو ابدأ بـ12 منتجًا تجريبيًا.',
  ],
  'admin_errors': ['Error reports', 'تقارير الأخطاء'],
  'errors_empty': ['No errors', 'لا توجد أخطاء'],
  'errors_empty_text': [
    'If something breaks for a customer, it shows up here.',
    'إن تعطّل شيء عند أحد زبائنك فسيظهر هنا.',
  ],
  'error_count': ['Times: {n}', 'عدد المرات: {n}'],
  'error_last': ['Last: {date}', 'آخر مرة: {date}'],
  'error_copy': ['Copy details', 'نسخ التفاصيل'],
  'error_copied': ['Details copied.', 'تم نسخ التفاصيل.'],
  'error_fixed': ['Fixed, remove', 'تم الحل، إزالة'],
  'error_removed': ['Report removed.', 'تمت إزالة التقرير.'],
  'error_test': ['Send a test report', 'إرسال تقرير تجريبي'],
  'error_test_sent': ['Test report sent.', 'تم إرسال التقرير التجريبي.'],
  'admin_coupons': ['Coupons', 'كوبونات الخصم'],
  'coupons_empty': ['No coupons yet', 'لا توجد كوبونات بعد'],
  'coupons_empty_text': [
    'Add a code and share it with your customers.',
    'أضف كودًا وشاركه مع زبائنك.',
  ],
  'coupon_add': ['Add coupon', 'إضافة كوبون'],
  'coupon_edit': ['Edit coupon', 'تعديل الكوبون'],
  'coupon_saved': ['Coupon saved.', 'تم حفظ الكوبون.'],
  'coupon_deleted': ['Coupon deleted.', 'تم حذف الكوبون.'],
  'coupon_delete': ['Delete coupon', 'حذف الكوبون'],
  'coupon_delete_title': ['Delete this coupon?', 'حذف هذا الكوبون؟'],
  'coupon_delete_text': [
    'Nobody can use {code} again. Past orders keep their discount.',
    'لن يتمكن أحد من استخدام {code}. وتحتفظ الطلبات السابقة بخصمها.',
  ],
  'coupon_code': [
    'Code (English letters and numbers)',
    'الكود (أحرف إنجليزية وأرقام)',
  ],
  'coupon_type': ['Discount type', 'نوع الخصم'],
  'coupon_percent': ['Percent', 'نسبة مئوية'],
  'coupon_amount': ['Fixed amount', 'مبلغ ثابت'],
  'percent_label': ['Percent off (1 to 100)', 'نسبة الخصم (من 1 إلى 100)'],
  'amount_label': ['Dollars off', 'قيمة الخصم بالدولار'],
  'coupon_min': [
    'Smallest order (dollars)',
    'أقل مجموع للطلب (دولار)',
  ],
  'coupon_max': [
    'How many times in total',
    'عدد مرات الاستخدام الكلي',
  ],
  'coupon_expires': ['Ends on', 'ينتهي في'],
  'coupon_forever': ['Never', 'لا ينتهي'],
  'coupon_pick_date': ['Choose a date', 'اختر تاريخًا'],
  'coupon_status': ['Status', 'الحالة'],
  'coupon_used': ['Used: {n}', 'مرات الاستخدام: {n}'],
  'coupon_used_of': ['Used: {n} of {max}', 'مرات الاستخدام: {n} من {max}'],
  'coupon_off': ['Off', 'متوقف'],
  'coupon_expired': ['Expired', 'منتهي'],
  'coupon_full': ['Used up', 'نفدت مرات استخدامه'],
  'err_code': [
    'Use 3 to 20 English letters or numbers',
    'استخدم من 3 إلى 20 حرفًا إنجليزيًا أو رقمًا',
  ],
  'err_percent': ['Enter a number from 1 to 100', 'أدخل رقمًا من 1 إلى 100'],
  'err_coupon_exists': [
    'This code already exists. Choose another one.',
    'هذا الكود موجود. اختر كودًا آخر.',
  ],
  'admin_delivery': ['Delivery', 'التوصيل'],
  'delivery_saved': ['Delivery settings saved.', 'تم حفظ إعدادات التوصيل.'],
  'free_delivery': ['Free delivery', 'التوصيل المجاني'],
  'free_on': ['On', 'مفعّل'],
  'free_off': ['Off', 'متوقف'],
  'free_from': [
    'Free for orders from (dollars)',
    'مجاني للطلبات بدءًا من (دولار)',
  ],
  'zones': ['Areas', 'المناطق'],
  'zones_text': [
    'Customers choose their area when they pay.',
    'يختار الزبون منطقته عند الدفع.',
  ],
  'zones_none': [
    'Without areas, delivery costs {price} for everyone.',
    'بدون مناطق، سعر التوصيل {price} للجميع.',
  ],
  'zone_add': ['Add an area', 'إضافة منطقة'],
  'product_add': ['Add product', 'إضافة منتج'],
  'product_edit': ['Edit product', 'تعديل المنتج'],
  'product_saved': ['Product saved.', 'تم حفظ المنتج.'],
  'product_deleted': ['Product deleted.', 'تم حذف المنتج.'],
  'product_delete': ['Delete product', 'حذف المنتج'],
  'product_delete_title': ['Delete this product?', 'حذف هذا المنتج؟'],
  'product_delete_text': [
    '{name} will leave the shop. Past orders keep it.',
    'سيختفي {name} من المتجر، ويبقى في الطلبات السابقة.',
  ],
  'keep': ['Keep it', 'الإبقاء عليه'],
  'photo_add': ['Choose a photo', 'اختر صورة'],
  'photo_change': ['Change photo', 'تغيير الصورة'],
  'photo_needed': ['Choose a photo first.', 'اختر صورة أولًا.'],
  'name_en': ['Name in English', 'الاسم بالإنجليزية'],
  'name_ar': ['Name in Arabic', 'الاسم بالعربية'],
  'text_en': ['Description in English', 'الوصف بالإنجليزية'],
  'text_ar': ['Description in Arabic', 'الوصف بالعربية'],
  'price_label': ['Price in dollars', 'السعر بالدولار'],
  'err_price_value': ['Enter a price above 0', 'أدخل سعرًا أكبر من 0'],
  'category': ['Category', 'القسم'],
  'sizes': ['Sizes and stock', 'المقاسات والكميات'],
  'sizes_text': [
    'Leave the quantity empty if there is no limit. Write 0 if it is sold out.',
    'اترك الكمية فارغة إن لم يكن لها حد، واكتب 0 إن نفدت.',
  ],
  'has_sizes': ['Different sizes', 'مقاسات مختلفة'],
  'size_add': ['Add a size', 'إضافة مقاس'],
  'no_limit': ['No limit', 'بلا حد'],
  'size_twice': [
    'Size {size} is written twice.',
    'المقاس {size} مكتوب مرتين.',
  ],
  'in_stock': ['{n} in stock', 'المتوفر: {n}'],
  'admin_orders': ['Customer orders', 'طلبات الزبائن'],
  'shop_empty': ['The shop is empty', 'المتجر فارغ'],
  'shop_empty_text': [
    'Products will show up here soon.',
    'ستظهر المنتجات هنا قريبًا.',
  ],

  // الأقسام
  'cat_All': ['All', 'الكل'],
  'cat_Dresses': ['Dresses', 'فساتين'],
  'cat_Tops': ['Tops', 'قمصان'],
  'cat_Outerwear': ['Outerwear', 'معاطف وسترات'],
  'cat_Bottoms': ['Bottoms', 'بناطيل وتنانير'],
  'cat_Accessories': ['Accessories', 'إكسسوارات'],
};

const _monthsEn = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const _monthsAr = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', //
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

extension Translate on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  // بترجع النص باللغة الحالية، وبتبدّل {name} بالقيم اللي بـ args.
  String tr(String key, [Map<String, Object> args = const {}]) {
    final pair = strings[key];
    if (pair == null) return key; // لو نسينا نص، بيظهر اسمه وبننتبه
    var text = pair[isArabic ? 1 : 0];
    args.forEach((name, value) => text = text.replaceAll('{$name}', '$value'));
    return text;
  }

  String productName(Product p) => isArabic ? p.nameAr : p.name;
  String productText(Product p) => isArabic ? p.descriptionAr : p.description;

  String zoneName(DeliveryZone zone) => isArabic ? zone.nameAr : zone.name;

  String sizeName(String size) =>
      size == oneSize ? (isArabic ? 'مقاس واحد' : 'One size') : size;

  // "المقاس M"، أو "مقاس واحد" لحالها.
  String sizeLabel(String size) => size == oneSize
      ? sizeName(size)
      : tr('size_value', {'size': size});

  String date(DateTime d) =>
      '${d.day} ${(isArabic ? _monthsAr : _monthsEn)[d.month - 1]} ${d.year}';

  // العدد والمعدود بالعربي إلهم قواعد خاصة.
  String itemCount(int n) {
    if (!isArabic) return n == 1 ? '1 item' : '$n items';
    if (n == 1) return 'منتج واحد';
    if (n == 2) return 'منتجان';
    if (n >= 3 && n <= 10) return '$n منتجات';
    return '$n منتجًا';
  }
}
