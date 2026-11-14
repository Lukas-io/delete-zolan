import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/core/copy/auth_login_copy.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/view/auth/widgets/login_header.dart';

class LoginPinView extends StatefulWidget {
  const LoginPinView({
    super.key,
    required this.name,
    required this.errorText,
    required this.errorCount,
    required this.isLoading,
    required this.onCompleted,
    required this.onChanged,
    required this.onForgot,
    required this.onLogout,
    this.length = 6,
  });

  final String name;
  final String? errorText;
  final int errorCount;
  final bool isLoading;
  final ValueChanged<String> onCompleted;
  final VoidCallback onChanged;
  final VoidCallback onForgot;
  final VoidCallback onLogout;
  final int length;

  @override
  State<LoginPinView> createState() => _LoginPinViewState();
}

class _LoginPinViewState extends State<LoginPinView> with SingleTickerProviderStateMixin {
  static const int _wobbleHalfTurns = 4;
  static const double _wobbleReach = 10;

  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);
  String _pin = '';
  bool _isFailed = false;

  @override
  void didUpdateWidget(LoginPinView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorCount != oldWidget.errorCount && widget.errorText != null) _fail();
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _fail() {
    ZlHaptics.error();
    _isFailed = true;
    if (!context.reducesMotion) _shake.forward(from: 0);
  }

  void _restart() {
    _pin = '';
    _isFailed = false;
  }

  void _digit(String digit) {
    if (widget.isLoading) return;
    if (_isFailed) _restart();
    if (_pin.length >= widget.length) return;
    widget.onChanged();
    setState(() => _pin += digit);
    if (_pin.length == widget.length) widget.onCompleted(_pin);
  }

  void _delete() {
    if (widget.isLoading || _pin.isEmpty) return;
    widget.onChanged();
    if (_isFailed) {
      setState(_restart);
      return;
    }
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  bool _isFocused(int index) => !widget.isLoading && !_isFailed && _pin.isNotEmpty && index == _pin.length;

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    return ZlScaffold(
      appBar: const ZlAppBar(showsBack: false),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LoginHeader(title: AuthLoginCopy.welcomeBack(widget.name), subtitle: AuthLoginCopy.pinSubtitle),
                  const SizedBox(height: ZlSpace.s6),
                  AnimatedBuilder(
                    animation: _shake,
                    builder: (context, child) {
                      final fade = 1 - _shake.value;
                      final wobble = math.sin(_shake.value * _wobbleHalfTurns * math.pi) * fade * _wobbleReach;
                      return Transform.translate(offset: Offset(wobble, 0), child: child);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < widget.length; i++) ...[
                          if (i > 0) const SizedBox(width: ZlSpace.s2h),
                          ZlOtpBox(isFilledMark: i < _pin.length, isFocused: _isFocused(i), hasError: hasError),
                        ],
                      ],
                    ),
                  ),
                  if (hasError) ...[
                    const SizedBox(height: ZlSpace.s3),
                    Center(child: ZlFieldHelper(error: widget.errorText)),
                  ],
                  const SizedBox(height: ZlSpace.s4),
                  Center(child: ZlTextLink(label: AuthLoginCopy.pinForgotPassword, onTap: widget.onForgot)),
                ],
              ),
            ),
          ),
          const SizedBox(height: ZlSpace.s4),
          ZlKeypad(onDigit: _digit, onDelete: _delete),
          const SizedBox(height: ZlSpace.s6),
          ZlLinkText(text: AuthLoginCopy.notYourAccount, link: AuthLoginCopy.logOut, onTap: widget.onLogout),
          SizedBox(height: math.max(MediaQuery.paddingOf(context).bottom, ZlSpace.s4)),
        ],
      ),
    );
  }
}
