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

class AccountPinPad extends StatefulWidget {
  const AccountPinPad({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onCompleted,
    required this.errorCount,
    this.error,
    this.isLoading = false,
    this.length = 4,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final String? error;
  final int errorCount;
  final bool isLoading;
  final int length;
  final ValueChanged<String> onCompleted;
  final VoidCallback? onBack;

  @override
  State<AccountPinPad> createState() => _AccountPinPadState();
}

class _AccountPinPadState extends State<AccountPinPad> with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);
  String _pin = '';

  @override
  void didUpdateWidget(AccountPinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorCount != oldWidget.errorCount && widget.error != null) {
      ZlHaptics.error();
      _pin = '';
      if (!context.reducesMotion) _shake.forward(from: 0);
    }
    if (widget.title != oldWidget.title) _pin = '';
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
    final active = _pin.length.clamp(0, widget.length - 1);
    return ZlScaffold(
      appBar: ZlAppBar(onBack: widget.onBack),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: context.type.h4),
                  const SizedBox(height: ZlSpace.s1),
                  Text(widget.subtitle, style: context.type.body.copyWith(color: c.inkMuted)),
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
                          if (i > 0) const SizedBox(width: ZlSpace.s2),
                          ZlOtpBox(
                            digit: i < _pin.length ? _pin[i] : null,
                            isFocused: i == active,
                            hasError: hasError,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (hasError) ...[
                    const SizedBox(height: ZlSpace.s3),
                    Center(child: ZlFieldHelper(error: widget.error)),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: ZlSpace.s4, bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4),
            child: ZlKeypad(onDigit: _digit, onDelete: _delete),
          ),
        ],
      ),
    );
  }
}
