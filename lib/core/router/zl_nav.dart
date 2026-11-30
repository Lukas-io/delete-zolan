import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_motion.dart';

abstract final class ZlNav {
  static bool _isGoPending = false;

  static bool get isGoPending => _isGoPending;

  static void markGo() {
    if (_isGoPending) return;
    _isGoPending = true;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) => _isGoPending = false);
    binding.scheduleFrame();
  }

  static void go(BuildContext context, String location, {Object? extra}) {
    markGo();
    context.go(location, extra: extra);
  }
}

// TODO(suggest): ZlNav relies on a static go-pending flag and frame timing, replace with route transitions
class ZlRoute extends GoRoute {
  ZlRoute({
    required super.path,
    required Widget Function(BuildContext context, GoRouterState state) builder,
    super.parentNavigatorKey,
  }) : super(
         pageBuilder: (context, state) => ZlPage<void>(
           key: state.pageKey,
           name: state.name ?? state.path,
           arguments: state.extra,
           restorationId: state.pageKey.value,
           child: builder(context, state),
         ),
       );
}

class ZlPage<T> extends Page<T> {
  const ZlPage({
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    required this.child,
    this.fullscreenDialog = false,
  });

  final Widget child;
  final bool fullscreenDialog;

  @override
  Route<T> createRoute(BuildContext context) {
    return _ZlPageRoute<T>(
      page: this,
      fades: ZlNav.isGoPending,
      reducesMotion: MediaQuery.disableAnimationsOf(context),
    );
  }
}

class _ZlPageRoute<T> extends PageRoute<T> with MaterialRouteTransitionMixin<T> {
  _ZlPageRoute({required ZlPage<T> page, required this._fades, required this.reducesMotion}) : super(settings: page);

  final bool reducesMotion;
  bool _fades;

  ZlPage<T> get _page => settings as ZlPage<T>;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => true;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  Duration get transitionDuration => _fades ? _fadeDuration : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _fades ? _fadeDuration : super.reverseTransitionDuration;

  Duration get _fadeDuration => reducesMotion ? Duration.zero : ZlMotion.goFade;

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => !_fades && super.canTransitionFrom(previousRoute);

  @override
  bool didPop(T? result) {
    if (!_fades && ZlNav.isGoPending) {
      _fades = true;
      controller?.reverseDuration = _fadeDuration;
    }
    return super.didPop(result);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final platform = super.buildTransitions(
      context,
      _fades ? kAlwaysCompleteAnimation : animation,
      secondaryAnimation,
      child,
    );
    final opacity = _fades ? animation.drive(CurveTween(curve: ZlMotion.fadeCurve)) : kAlwaysCompleteAnimation;
    return FadeTransition(opacity: opacity, child: platform);
  }
}
