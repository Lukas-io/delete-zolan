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
    this.length = 4,
    this.error,
    this.footer,
    this.bottomLeft,
    this.onBack,
    this.showsBack = true,
    this.isLoading = false,
    this.appBarTitle,
  });

  final String title;
  final String? subtitle;
  final int length;
  final String? error;
  final ValueChanged<String> onCompleted;
  final Widget? footer;
  final Widget? bottomLeft;
  final VoidCallback? onBack;
  final bool showsBack;
  final bool isLoading;
  final String? appBarTitle;

  @override
  State<ZlPinScaffold> createState() => ZlPinScaffoldState();
}

class ZlPinScaffoldState extends State<ZlPinScaffold> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);
  String _pin = '';

  void clear() => setState(() => _pin = '');

  @override
  void didUpdateWidget(ZlPinScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error != null && widget.error != oldWidget.error) {
      ZlHaptics.error();
      _pin = '';
      if (!context.reducesMotion) _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _digit(String digit) {
    if (widget.isLoading || _pin.length >= widget.length) return;
    setState(() => _pin += digit);
    if (_pin.length == widget.length) widget.onCompleted(_pin);
  }

  void _delete() {
    if (widget.isLoading || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = widget.error != null;
    return ZlScaffold(
      appBar: ZlAppBar(title: widget.appBarTitle, showsBack: widget.showsBack, onBack: widget.onBack),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                children: [
                  Text(widget.title, textAlign: TextAlign.center, style: context.type.h5),
                  if (widget.subtitle != null) ...[
                    const SizedBox(height: ZlSpace.s1),
                    Text(
                      widget.subtitle!,
                      textAlign: TextAlign.center,
                      style: context.type.body.copyWith(color: c.inkMuted),
                    ),
                  ],
                  const SizedBox(height: ZlSpace.s6),
                  AnimatedBuilder(
                    animation: _shake,
                    builder: (context, child) {
                      final wobble = math.sin(_shake.value * 4 * math.pi) * (1 - _shake.value) * 10;
                      return Transform.translate(offset: Offset(wobble, 0), child: child);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < widget.length; i++) ...[
                          if (i > 0) const SizedBox(width: ZlSpace.s2h),
                          ZlOtpBox(isFilledMark: i < _pin.length, hasError: hasError),
                        ],
                      ],
                    ),
                  ),
                  if (hasError) ...[
                    const SizedBox(height: ZlSpace.s3),
                    ZlFieldHelper(error: widget.error),
                  ],
                  if (widget.footer != null) ...[const SizedBox(height: ZlSpace.s6), widget.footer!],
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: ZlSpace.s4, bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
            child: ZlKeypad(onDigit: _digit, onDelete: _delete, bottomLeft: widget.bottomLeft),
          ),
        ],
      ),
    );
  }
}
