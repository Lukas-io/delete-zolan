import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/theme/zl_theme.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_segmented.dart';
import 'package:zolan/view/auth/widgets/onboarding_page.dart';
import 'package:zolan/view/auth/widgets/onboarding_slide.dart';
import 'package:zolan/view/auth/widgets/account_entry_sheet.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const double gradientEnd = 0.34729;
  static const double gradientTopAlpha = 0.65;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final OnboardingController _controller = Get.find<OnboardingController>();
  final SessionController _session = Get.find<SessionController>();
  final PageController _pages = PageController(initialPage: OnboardingSlides.firstPage);
  late final Worker _advanceWorker;
  Duration _pageDuration = Duration.zero;
  int _position = OnboardingSlides.firstPage;
  bool _hasInteracted = false;

  @override
  void initState() {
    super.initState();
    _advanceWorker = ever<int>(_controller.autoAdvance.ticks, (_) => _advance());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pageDuration = ZlMotion.of(context, ZlMotion.pageTurn);
    _controller.autoAdvance.start(_pageDuration);
  }

  @override
  void dispose() {
    _advanceWorker.dispose();
    _controller.autoAdvance.stop();
    _pages.dispose();
    super.dispose();
  }

  void _advance() {
    if (!_pages.hasClients) return;
    _pages.animateToPage(_position + 1, duration: _pageDuration, curve: ZlMotion.pageTurnCurve);
  }

  void _onPageChanged(int index) {
    _position = index;
    _controller.onPageChanged(index % OnboardingSlides.pageCount);
  }

  void _selectSide(int index) {
    final side = index == 0 ? AccountType.individual : AccountType.business;
    _controller.selectSide(side);
    _pages.jumpToPage(OnboardingSlides.firstPage);
    setState(() => _hasInteracted = false);
  }

  void _hold() {
    _hasInteracted = true;
    _controller.autoAdvance.hold();
  }

  Future<void> _finish(OnboardingExit exit) async {
    final isDone = await _controller.finish(exit);
    if (!isDone || !mounted) return;
    switch (exit) {
      case OnboardingExit.createAccount:
        await _openEntrySheet(AccountEntryKind.createAccount);
      case OnboardingExit.logIn:
        await _openEntrySheet(AccountEntryKind.logIn);
    }
  }

  Future<void> _openEntrySheet(AccountEntryKind kind) async {
    final isEmail = await showAccountEntrySheet(context, kind);
    if (!isEmail || !mounted) return;
    if (kind == AccountEntryKind.logIn) {
      context.push(AuthRoutes.login);
      return;
    }
    _session.accountType.value = null;
    context.push(AuthRoutes.accountType);
  }

  // TODO(design): N14 Terms and Privacy consent is not drawn on onboarding or sign up, the old terms line is removed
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
              colors: [
                c.brand.withValues(alpha: OnboardingScreen.gradientTopAlpha),
                c.surface0,
              ],
              stops: const [0, OnboardingScreen.gradientEnd],
            ),
          ),
          child: Listener(
            onPointerDown: (_) => _hold(),
            onPointerUp: (_) => _controller.autoAdvance.release(),
            onPointerCancel: (_) => _controller.autoAdvance.release(),
            child: Padding(
              padding: EdgeInsets.only(top: media.padding.top, bottom: media.viewPadding.bottom),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s3, ZlSpace.gutter, 0),
                    child: Obx(
                      () => ZlSegmented(
                        labels: [context.strings.authOnboardingPersonalTab, context.strings.authOnboardingBusinessTab],
                        index: _controller.side.value == AccountType.individual ? 0 : 1,
                        onChanged: _selectSide,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      final side = _controller.side.value;
                      final slides = OnboardingSlides.of(context, side);
                      return PageView.builder(
                        controller: _pages,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) => OnboardingPage(
                          key: ValueKey('${side.name}-$index'),
                          slide: slides[index % slides.length],
                          count: slides.length,
                          index: index,
                          pages: _pages,
                          entersOnOpen: index == OnboardingSlides.firstPage && !_hasInteracted,
                        ),
                      );
                    }),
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
                            label: _controller.side.value == AccountType.business
                                ? context.strings.authOnboardingOpenBusiness
                                : context.strings.authOnboardingCreateAccount,
                            isLoading: isBusy && exit == OnboardingExit.createAccount,
                            onPressed: isBusy ? null : () => _finish(OnboardingExit.createAccount),
                          ),
                          const SizedBox(height: ZlSpace.s4),
                          ZlButton(
                            label: context.strings.authOnboardingLogIn,
                            variant: ZlButtonVariant.gray,
                            isLoading: isBusy && exit == OnboardingExit.logIn,
                            onPressed: isBusy ? null : () => _finish(OnboardingExit.logIn),
                          ),
                        ],
                      );
                    }),
                  ),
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
