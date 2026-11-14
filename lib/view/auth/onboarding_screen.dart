import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/core/copy/auth_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/theme/zl_theme.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/view/auth/widgets/onboarding_page.dart';
import 'package:zolan/view/auth/widgets/onboarding_slide.dart';
import 'package:zolan/view/auth/widgets/onboarding_terms_line.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const double gradientEnd = 0.34729;
  static const double gradientTopAlpha = 0.65;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final OnboardingController _controller = Get.find<OnboardingController>();
  bool _hasInteracted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.startAutoAdvance(ZlMotion.of(context, OnboardingController.autoAdvanceSlide));
  }

  @override
  void dispose() {
    _controller.stopAutoAdvance();
    super.dispose();
  }

  void _hold() {
    _hasInteracted = true;
    _controller.hold();
  }

  Future<void> _finish(OnboardingExit exit) async {
    final isDone = await _controller.finish(exit);
    if (!isDone || !mounted) return;
    context.push(exit == OnboardingExit.createAccount ? AuthRoutes.signup : AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final media = MediaQuery.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ZlTheme.systemUi(Brightness.dark),
      child: Scaffold(
        backgroundColor: c.surface0,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [c.brand.withValues(alpha: OnboardingScreen.gradientTopAlpha), c.surface0],
              stops: const [0, OnboardingScreen.gradientEnd],
            ),
          ),
          child: Listener(
            onPointerDown: (_) => _hold(),
            onPointerUp: (_) => _controller.release(),
            onPointerCancel: (_) => _controller.release(),
            child: Padding(
              padding: EdgeInsets.only(top: media.padding.top, bottom: media.viewPadding.bottom),
              child: Column(
                children: [
                  Expanded(
                    child: PageView.builder(
                      controller: _controller.pages,
                      onPageChanged: _controller.onPageChanged,
                      itemBuilder: (context, index) => OnboardingPage(
                        slide: OnboardingSlides.all[index % OnboardingSlides.count],
                        index: index,
                        pages: _controller.pages,
                        entersOnOpen: index == OnboardingController.firstPage && !_hasInteracted,
                      ),
                    ),
                  ),
                  const SizedBox(height: ZlSpace.s5),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
                    child: Obx(() {
                      final exit = _controller.exit.value;
                      final isBusy = _controller.isBusy;
                      return Column(
                        children: [
                          ZlButton(
                            label: AuthOnboardingCopy.createAccount,
                            isLoading: isBusy && exit == OnboardingExit.createAccount,
                            onPressed: isBusy ? null : () => _finish(OnboardingExit.createAccount),
                          ),
                          const SizedBox(height: ZlSpace.s4),
                          ZlButton(
                            label: AuthOnboardingCopy.logIn,
                            variant: ZlButtonVariant.gray,
                            isLoading: isBusy && exit == OnboardingExit.logIn,
                            onPressed: isBusy ? null : () => _finish(OnboardingExit.logIn),
                          ),
                        ],
                      );
                    }),
                  ),
                  const SizedBox(height: ZlSpace.s4),
                  const OnboardingTermsLine(),
                  const SizedBox(height: ZlSpace.s4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
