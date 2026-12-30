import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../services/settings_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/common.dart';
import 'sign_in_screen.dart';

// صورة ولون خلفية لكل شريحة. النصوص من ملف الترجمة: slide1_title ...
const _slides = [
  ['blazer', 0xFFE3E0EC],
  ['canvas_tote', 0xFFF9DCC4],
  ['wrap_dress', 0xFFF6D9DD],
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    // بنسجل إنه شافها، فما بتظهر مرة ثانية.
    SettingsService.instance.finishOnboarding();
    openAndClear(context, const SignInScreen());
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: _buildSlide,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    for (var i = 0; i < _slides.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsetsDirectional.only(end: 6),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? c.accent : c.line,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                  child: AppButton(
                    label: context.tr(_isLast ? 'start_shopping' : 'next'),
                    onPressed: _next,
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: TextButton(
                  onPressed: _finish,
                  // خلفية الشرائح فاتحة دايمًا، فالنص غامق دايمًا.
                  child: Text(
                    context.tr('skip'),
                    style: buttonTextStyle.copyWith(
                      fontSize: 15,
                      color: AppColors.light.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlide(BuildContext context, int index) {
    final slide = _slides[index];
    final number = index + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            color: Color(slide[1] as int),
            alignment: Alignment.bottomCenter,
            child: Image.asset(
              'assets/images/${slide[0]}.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('slide${number}_title'),
                style: context.text.display,
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('slide${number}_text'),
                style: context.text.body.copyWith(fontSize: 17),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
