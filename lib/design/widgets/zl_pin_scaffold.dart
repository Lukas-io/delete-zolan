import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';

class ZlPinScaffold extends StatefulWidget {
  const ZlPinScaffold({
    super.key,
    required this.title,
    required this.onCompleted,
    this.subtitle,
    this.length = 6,
    this.error,
    this.errorSignal = 0,
    this.onChanged,
    this.isLoading = false,
    this.isCentered = false,
    this.keepsPinOnError = false,
    this.accessory,
    this.footer,
    this.onBack,
    this.showsBack = true,
    this.appBarBottom,
  });

  final String title;
  final String? subtitle;
  final int length;
  final String? error;
  final int errorSignal;
  final ValueChanged<String> onCompleted;
  final VoidCallback? onChanged;
  final bool isLoading;
  final bool isCentered;
  final bool keepsPinOnError;
  final Widget? accessory;
  final Widget? footer;
  final VoidCallback? onBack;
  final bool showsBack;
  final Widget? appBarBottom;

  @override
  State<ZlPinScaffold> createState() => ZlPinScaffoldState();
}

class ZlPinScaffoldState extends State<ZlPinScaffold> with SingleTickerProviderStateMixin {
  static const int _wobbleHalfTurns = 4;
  static const double _wobbleReach = 10;

  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);
  String _pin = '';
  bool _isFailed = false;

  void clear() => setState(_reset);

  void _reset() {
    _pin = '';
    _isFailed = false;
  }

  @override
  void didUpdateWidget(ZlPinScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorSignal != oldWidget.errorSignal && widget.error != null) _fail();
    if (widget.title != oldWidget.title) _reset();
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _fail() {
    ZlHaptics.error();
    if (widget.keepsPinOnError) {
      _isFailed = true;
    } else {
      _pin = '';
    }
    if (!context.reducesMotion) _shake.forward(from: 0);
  }

  void _digit(String digit) {
    if (widget.isLoading) return;
    if (_isFailed) _reset();
    if (_pin.length >= widget.length) return;
    widget.onChanged?.call();
    setState(() => _pin += digit);
    if (_pin.length == widget.length) widget.onCompleted(_pin);
  }

  void _delete() {
    if (widget.isLoading || _pin.isEmpty) return;
    widget.onChanged?.call();
    setState(() {
      if (_isFailed) {
        _reset();
      } else {
        _pin = _pin.substring(0, _pin.length - 1);
      }
    });
  }

  bool _isFocused(int index) {
    final active = _pin.length.clamp(0, widget.length - 1);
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
        ).zlEnter(context),
        if (widget.subtitle != null) ...[
          const SizedBox(height: ZlSpace.s1),
          Text(
            widget.subtitle!,
            textAlign: align,
            style: context.type.body.copyWith(color: context.colors.inkMuted),
          ).zlEnter(context, index: 1),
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
        value: '${_pin.length}/${widget.length}',
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < widget.length; i++)
              ZlOtpBox(isFilledMark: i < _pin.length, isFocused: _isFocused(i), hasError: hasError),
          ],
        ),
      ),
    );
  }

  Widget _keypadArea(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).bottom;
    final footer = widget.footer;
    return Padding(
      padding: EdgeInsets.only(top: ZlSpace.s4, bottom: footer == null ? inset + ZlSpace.s4 : math.max(inset, ZlSpace.s4)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZlKeypad(onDigit: _digit, onDelete: _delete),
          if (footer != null) ...[const SizedBox(height: ZlSpace.s6), footer],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(showsBack: widget.showsBack, onBack: widget.onBack, bottom: widget.appBarBottom),
      body: Column(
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
                    Center(child: ZlFieldHelper(error: widget.error)),
                  ],
                  if (widget.accessory != null) ...[
                    const SizedBox(height: ZlSpace.s4),
                    Center(child: widget.accessory),
                  ],
                ],
              ),
            ),
          ),
          _keypadArea(context),
        ],
      ),
    );
  }
}
