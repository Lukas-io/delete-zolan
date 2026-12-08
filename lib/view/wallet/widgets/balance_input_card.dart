import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_field_frame.dart';

class BalanceInputCard extends StatelessWidget {
  const BalanceInputCard({super.key, required this.balance, required this.input, this.error});

  final String balance;
  final Widget input;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(ZlRadius.card)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: ZlSpace.s1),
                child: Center(
                  child: ZlRoll(text: balance, style: context.type.bodyMedium),
                ),
              ),
              input,
            ],
          ),
        ),
        ZlFieldHelper(error: error, gap: ZlSpace.s1),
      ],
    );
  }
}
