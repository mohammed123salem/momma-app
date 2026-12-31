import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../models/models.dart';
import 'api_client.dart';
import 'app_exception.dart';
import 'notification_service.dart';
import 'settings_service.dart';

// الحسابات بـ Firebase Auth.
//
// Firebase بيحفظ كلمة السر والجلسة، وإحنا بنحفظ باقي بيانات المستخدم
// (الاسم، الهاتف، العنوان) بمستند خاص فيه: users/{uid}
class AuthService {
  AuthService._();
  static final instance = AuthService._();

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  AppUser? currentUser;
  bool isAdmin = false;
  bool _googleReady = false;

  bool get isSignedIn => _auth.currentUser != null;
  bool get isVerified => _auth.currentUser?.emailVerified ?? false;
  String get email => _auth.currentUser?.email ?? '';

  // uid: رقم مميز لكل مستخدم، وعليه بتعتمد قواعد الحماية.
  String get uid {
    final user = _auth.currentUser;
    if (user == null) throw const AppException('err_permission');
    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> get userDoc =>
      _db.collection('users').doc(uid);

  // عند فتح التطبيق: بنستنى Firebase يقرأ الجلسة المحفوظة.
  Future<void> restoreSession() async {
    await _auth.authStateChanges().first;
  }

  // بتجيب مستند المستخدم، وبتعمله إذا هاي أول مرة يدخل.
  Future<Map<String, dynamic>> loadProfile() => guard(() async {
        final user = _auth.currentUser!;
        final doc = await userDoc.get();
        var data = doc.data();
        if (data == null) {
          data = {
            'name': user.displayName ?? user.email?.split('@').first ?? '',
            'phone': '',
            'address': '',
            'favorites': <String>[],
            'cart': <Map<String, dynamic>>[],
          };
          // transaction: لو صار تسجيل من جهازين، ما بنمسح بيانات بعض.
          final fresh = data;
          await _db.runTransaction((tx) async {
            final current = await tx.get(userDoc);
            if (!current.exists) tx.set(userDoc, fresh);
          });
        }
        currentUser = AppUser(
          name: data['name'] as String? ?? '',
          email: email,
          phone: data['phone'] as String? ?? '',
          address: data['address'] as String? ?? '',
        );
        isAdmin = await _checkAdmin();
        return data;
      });

  // المدير هو أي مستخدم إله مستند بـ admins/{uid}.
  Future<bool> _checkAdmin() async {
    try {
      return (await _db.collection('admins').doc(uid).get()).exists;
    } on FirebaseException {
      return false; // بدون نت: بنعتبره مستخدم عادي
    }
  }

  // ---------- الإيميل وكلمة السر ----------

  Future<void> signUp(String name, String email, String password) =>
      guard(() async {
        final result = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        await result.user!.updateDisplayName(name.trim());
        try {
          await sendVerification();
        } on AppException {
          // الحساب انعمل. إذا الإيميل ما انبعت، بيقدر يعيد الإرسال من الشاشة.
        }
      });

  Future<void> signIn(String email, String password) => guard(() async {
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      });

  Future<void> sendVerification() => guard(() async {
        await _auth.setLanguageCode(SettingsService.instance.language);
        await _auth.currentUser!.sendEmailVerification();
      });

  // بنسأل السيرفر إذا المستخدم فتح الرابط.
  Future<bool> checkVerified() => guard(() async {
        await _auth.currentUser!.reload();
        if (!isVerified) return false;
        // بنجدد التوكن، عشان قواعد الحماية تعرف إن الإيميل تأكد.
        await _auth.currentUser!.getIdToken(true);
        return true;
      });

  Future<void> sendPasswordReset(String email) => guard(() async {
        await _auth.setLanguageCode(SettingsService.instance.language);
        try {
          await _auth.sendPasswordResetEmail(email: email.trim());
        } on FirebaseAuthException catch (e) {
          // نفس الرسالة سواء الحساب موجود أو لا.
          if (e.code != 'user-not-found') rethrow;
        }
      });

  // ---------- Google ----------

  // بترجع false إذا المستخدم سكّر النافذة بدون ما يختار حساب.
  Future<bool> signInWithGoogle() {
    // الويب إله طريقته: نافذة صغيرة من المتصفح بيديرها Firebase.
    return kIsWeb ? _googleOnWeb() : _googleOnMobile();
  }

  Future<bool> _googleOnWeb() => guard(() async {
        try {
          await _auth.signInWithPopup(GoogleAuthProvider());
          return true;
        } on FirebaseAuthException catch (e) {
          switch (e.code) {
            case 'popup-closed-by-user':
            case 'cancelled-popup-request':
              return false; // المستخدم سكّر النافذة
            case 'popup-blocked':
              throw const AppException('err_popup');
            default:
              rethrow;
          }
        }
      });

  Future<bool> _googleOnMobile() => guard(() async {
        try {
          if (!_googleReady) {
            await GoogleSignIn.instance.initialize();
            _googleReady = true;
          }
          final account = await GoogleSignIn.instance.authenticate();
          // Google بيعطينا idToken، و Firebase بيتأكد منه وبيعمل الجلسة.
          final credential = GoogleAuthProvider.credential(
            idToken: account.authentication.idToken,
          );
          await _auth.signInWithCredential(credential);
          return true;
        } on GoogleSignInException catch (e) {
          if (e.code == GoogleSignInExceptionCode.canceled) return false;
          throw const AppException('err_google');
        }
      });

  // ---------- الحساب ----------

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) =>
      guard(() async {
        final data = {
          'name': name.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
        };
        // transaction بدل update: بدون نت بترجع خطأ بدل ما تضل معلّقة.
        await _db.runTransaction((tx) async => tx.update(userDoc, data));
        currentUser
          ?..name = data['name']!
          ..phone = data['phone']!
          ..address = data['address']!;
      });

  Future<void> signOut() async {
    await NotificationService.instance.signOut(); // قبل ما نفقد الصلاحية
    await _endSession();
  }

  // السيرفر بيمسح البيانات والحساب، وبعدها بننهي الجلسة على الجهاز.
  Future<void> deleteAccount() => guard(() async {
        await ApiClient.instance.post('/account/delete');
        await _endSession();
      });

  Future<void> _endSession() async {
    currentUser = null;
    isAdmin = false;
    if (_googleReady) await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }
}
