import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/core/services/zl_pin_rules.dart';

class ZlPinScaffold extends StatefulWidget {
  const ZlPinScaffold({
    super.key,
    required this.title,
    required this.onCompleted,
    this.subtitle,
    this.length,
    this.error,
    this.errorSignal = 0,
    this.onChanged,
    this.isLoading = false,
    this.isCentered = false,
    this.keepsPinOnError = false,
    this.accessory,
    this.footer,
    this.keypadLeading,
    this.onBack,
    this.showsBack = true,
    this.appBarBottom,
    this.isEmbedded = false,
    this.showsKeypad = true,
  });

  final String title;
  final String? subtitle;
  final int? length;
  final String? error;
  final int errorSignal;
  final ValueChanged<String> onCompleted;
  final VoidCallback? onChanged;
  final bool isLoading;
  final bool isCentered;
  final bool keepsPinOnError;
  final Widget? accessory;
  final Widget? footer;
  final Widget? keypadLeading;
  final VoidCallback? onBack;
  final bool showsBack;
  final Widget? appBarBottom;
  final bool isEmbedded;
  final bool showsKeypad;

  @override
  State<ZlPinScaffold> createState() => ZlPinScaffoldState();
}

class ZlPinScaffoldState extends State<ZlPinScaffold> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const int _wobbleHalfTurns = 4;
  static const double _wobbleReach = 10;

  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);
  String _pin = '';
  int _filled = 0;
  int get _length => widget.length ?? ZlPinRules.to.length;
  bool _isFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void clear() => setState(_reset);

  void enterDigit(String digit) => _digit(digit);

  void deleteDigit() => _delete();

  void _reset() {
    _pin = '';
    _filled = 0;
    _isFailed = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isHidden = state == AppLifecycleState.hidden || state == AppLifecycleState.paused;
    if (isHidden && _filled > 0) setState(_reset);
  }

  @override
  void didUpdateWidget(ZlPinScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorSignal != oldWidget.errorSignal && widget.error != null) _fail();
    if (widget.title != oldWidget.title) _reset();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pin = '';
    _shake.dispose();
    super.dispose();
  }

  void _fail() {
    ZlHaptics.error();
    _pin = '';
    if (widget.keepsPinOnError) {
      _isFailed = true;
    } else {
      _filled = 0;
    }
    if (!context.reducesMotion) _shake.forward(from: 0);
  }

  void _digit(String digit) {
    if (widget.isLoading) return;
    if (_isFailed) _reset();
    if (_filled >= _length) return;
    widget.onChanged?.call();
    setState(() {
      _pin += digit;
      _filled = _pin.length;
    });
    if (_filled == _length) _submit();
  }

  void _submit() {
    ZlHaptics.landed();
    final pin = _pin;
    _pin = '';
    widget.onCompleted(pin);
  }

  void _delete() {
    if (widget.isLoading || _filled == 0) return;
    widget.onChanged?.call();
    setState(() {
      if (_isFailed || _pin.isEmpty) {
        _reset();
      } else {
        _pin = _pin.substring(0, _pin.length - 1);
        _filled = _pin.length;
      }
    });
  }

  bool _isFocused(int index) {
    final active = _filled.clamp(0, _length - 1);
    return !widget.isLoading && widget.error == null && index == active;
  }

  Widget _header(BuildContext context) {
    final align = widget.isCentered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(widget.title, textAlign: align, style: widget.isCentered ? context.type.h5 : context.type.h4),
        ).zlEnter(context, isActive: !widget.isEmbedded),
        if (widget.subtitle != null) ...[
          const SizedBox(height: ZlSpace.s1),
          Text(
            widget.subtitle!,
            textAlign: align,
            style: context.type.body.copyWith(color: context.colors.inkMuted),
          ).zlEnter(context, index: 1, isActive: !widget.isEmbedded),
        ],
      ],
    );
  }

  Widget _cells() {
    final hasError = widget.error != null;
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final wobble = math.sin(_shake.value * _wobbleHalfTurns * math.pi) * (1 - _shake.value) * _wobbleReach;
        return Transform.translate(offset: Offset(wobble, 0), child: child);
      },
      child: Semantics(
        container: true,
        value: '$_filled/$_length',
        child: Row(
          mainAxisAlignment: widget.isCentered ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            for (var i = 0; i < _length; i++) ...[
              if (i > 0) const SizedBox(width: ZlSpace.s2),
              ZlOtpBox(isFilledMark: i < _filled, isFocused: _isFocused(i), hasError: hasError),
            ],
          ],
        ),
      ),
    );
  }

  Widget _aligned(Widget child) =>
      Align(alignment: widget.isCentered ? Alignment.center : AlignmentDirectional.centerStart, child: child);

  Widget _keypadArea(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final footer = widget.footer;
    return Padding(
      padding: EdgeInsets.only(
        top: ZlSpace.s4,
        bottom: footer == null ? inset + ZlSpace.s6 : math.max(inset, ZlSpace.s4) + ZlSpace.s6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZlKeypad(onDigit: _digit, onDelete: _delete, bottomLeft: widget.keypadLeading),
          if (footer != null) ...[const SizedBox(height: ZlSpace.s6), footer],
        ],
      ),
    );
  }

  Widget _body(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context),
                const SizedBox(height: ZlSpace.s6),
                _cells(),
                if (widget.error != null) ...[
                  const SizedBox(height: ZlSpace.s3),
                  _aligned(ZlFieldHelper(error: widget.error)),
                ],
                if (widget.accessory != null) ...[const SizedBox(height: ZlSpace.s4), _aligned(widget.accessory!)],
              ],
            ),
          ),
        ),
        if (widget.showsKeypad) _keypadArea(context),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEmbedded) return ZlCaptureShield(debugLabel: 'pin', child: _body(context));
    return ZlCaptureShield(
      debugLabel: 'pin',
      child: ZlScaffold(
        appBar: ZlAppBar(showsBack: widget.showsBack, onBack: widget.onBack, bottom: widget.appBarBottom),
        body: _body(context),
      ),
    );
  }
}
