import 'package:flutter/widgets.dart';

import '../../services/auth_service.dart';
import '../main_shell.dart';
import 'verify_email_screen.dart';

// وين بنروح بعد الدخول: المتجر، أو تأكيد الإيميل إذا لسا ما تأكد.
// حسابات Google مؤكدة من البداية.
Widget screenAfterSignIn() => AuthService.instance.isVerified
    ? const MainShell()
    : const VerifyEmailScreen();
