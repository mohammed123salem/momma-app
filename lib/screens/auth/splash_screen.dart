import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/auth_service.dart';
import '../../services/settings_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import '../../widgets/stitch_pattern.dart';
import 'after_sign_in.dart';
import 'onboarding_screen.dart';
import 'sign_in_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showStart = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // بنستنى الاثنين مع بعض: قراءة الجلسة، ووقت يكفي للحركة.
    await Future.wait([
      AuthService.instance.restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 1500)),
    ]);
    if (!mounted) return;
    if (AuthService.instance.isSignedIn) {
      openAndClear(context, screenAfterSignIn());
    } else if (SettingsService.instance.onboardingSeen) {
      openAndClear(context, const SignInScreen());
    } else {
      setState(() => _showStart = true); // أول مرة يفتح التطبيق
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brand,
      body: Stack(
        children: [
          const Positioned.fill(
            child: StitchPattern(
              animate: true,
              center: Alignment(0, -0.45),
              strokeWidth: 9,
              radii: [30, 75, 125, 175, 225, 275],
              colors: [
                Colors.white,
                AppColors.butter,
                Colors.white,
                AppColors.brandLight,
                AppColors.butter,
                AppColors.brandLight,
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    'momma',
                    style: context.text.logo(76, color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    context.tr('tagline'),
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.45,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // المكان محجوز للزر من البداية، فالنص ما بيتحرك لما يظهر.
                  AnimatedOpacity(
                    opacity: _showStart ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: IgnorePointer(
                      ignoring: !_showStart,
                      child: ExcludeSemantics(
                        excluding: !_showStart,
                        child: AppButton(
                          label: context.tr('get_started'),
                          background: Colors.white,
                          foreground: AppColors.brand,
                          onPressed: () => openScreen<void>(
                            context,
                            const OnboardingScreen(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
