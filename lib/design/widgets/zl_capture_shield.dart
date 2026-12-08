import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/security/zl_secure_window.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_frosted_surface.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class ZlCaptureShield extends StatefulWidget {
  const ZlCaptureShield({super.key, required this.child, this.debugLabel = 'screen'});

  final Widget child;
  final String debugLabel;

  @override
  State<ZlCaptureShield> createState() => _ZlCaptureShieldState();
}

class _ZlCaptureShieldState extends State<ZlCaptureShield> with WidgetsBindingObserver {
  ValueListenable<TickerModeData>? _tickers;
  StreamSubscription<void>? _screenshots;
  bool _isForeground = true;
  bool _isHeld = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isForeground = _isForegroundState(WidgetsBinding.instance.lifecycleState);
    _screenshots = ZlSecureWindow.screenshotTaken.listen((_) => _noticeScreenshot());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = TickerMode.getValuesNotifier(context);
    if (!identical(next, _tickers)) {
      _tickers?.removeListener(_sync);
      _tickers = next;
      next.addListener(_sync);
    }
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = _isForegroundState(state);
    if (state == AppLifecycleState.resumed) unawaited(ZlSecureWindow.refreshCaptured());
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tickers?.removeListener(_sync);
    unawaited(_screenshots?.cancel());
    _hold(false);
    super.dispose();
  }

  bool _isForegroundState(AppLifecycleState? state) =>
      state == null || state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;

  void _sync() => _hold((_tickers?.value.enabled ?? true) && _isForeground);

  void _hold(bool shouldHold) {
    if (shouldHold == _isHeld) return;
    _isHeld = shouldHold;
    ZlLog.debug('capture_shield.${shouldHold ? 'visible' : 'hidden'}', {'screen': widget.debugLabel});
    if (shouldHold) {
      ZlSecureWindow.acquire();
    } else {
      ZlSecureWindow.release();
    }
  }

  void _noticeScreenshot() {
    if (_isHeld) ZlToast.error(context.strings.securityScreenshotNotice);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ZlSecureWindow.exposure,
      child: widget.child,
      builder: (context, isExposed, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          ExcludeSemantics(excluding: isExposed, child: child!),
          if (isExposed) const Positioned.fill(child: AbsorbPointer(child: _CaptureCover())),
        ],
      ),
    );
  }
}

class _CaptureCover extends StatelessWidget {
  const _CaptureCover();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlFrostedSurface(
      hairline: ZlHairlineSide.none,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Semantics(
            container: true,
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ZlIcon(ZlIcons.lock, color: c.inkMuted),
                const SizedBox(height: ZlSpace.s3),
                Text(context.strings.securityCaptureTitle, textAlign: TextAlign.center, style: context.type.h6),
                const SizedBox(height: ZlSpace.s1),
                Text(
                  context.strings.securityCaptureBody,
                  textAlign: TextAlign.center,
                  style: context.type.body.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension ZlShieldedWidget on Widget {
  Widget shielded(String debugLabel) => ZlCaptureShield(debugLabel: debugLabel, child: this);
}
