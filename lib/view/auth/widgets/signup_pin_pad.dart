import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/design/widgets/zl_progress_bar.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/widgets/signup_scaffold.dart';
import 'package:zolan/view/auth/widgets/signup_shake.dart';

class SignupPinPad extends StatefulWidget {
  const SignupPinPad({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.length,
    required this.onCompleted,
    this.onChanged,
    this.error,
    this.errorSignal = 0,
    this.isLoading = false,
  });

  final SignupStep step;
  final String title;
  final String subtitle;
  final int length;
  final ValueChanged<String> onCompleted;
  final VoidCallback? onChanged;
  final String? error;
  final int errorSignal;
  final bool isLoading;

  @override
  State<SignupPinPad> createState() => SignupPinPadState();
}

class SignupPinPadState extends State<SignupPinPad> {
  String _pin = '';

  void clear() => setState(() => _pin = '');

  @override
  void didUpdateWidget(SignupPinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorSignal != oldWidget.errorSignal) _pin = '';
  }

  void _digit(String digit) {
    if (widget.isLoading || _pin.length >= widget.length) return;
    setState(() => _pin += digit);
    widget.onChanged?.call();
    if (_pin.length == widget.length) widget.onCompleted(_pin);
  }

  void _delete() {
    if (widget.isLoading || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    final active = _pin.length.clamp(0, widget.length - 1);
    return ZlScaffold(
      appBar: ZlAppBar(
        onBack: () => SignupScaffold.goBack(context),
        bottom: ZlProgressBar(value: widget.step.progress),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(header: true, child: Text(widget.title, style: context.type.h4)),
                  const SizedBox(height: ZlSpace.s1),
                  Text(widget.subtitle, style: context.type.body.copyWith(color: context.colors.inkMuted)),
                  const SizedBox(height: ZlSpace.s6),
                  SignupShake(
                    signal: widget.errorSignal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < widget.length; i++) ...[
                          if (i > 0) const SizedBox(width: ZlSpace.s2h),
                          ZlOtpBox(
                            isFilledMark: i < _pin.length,
                            isFocused: !widget.isLoading && !hasError && i == active,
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
