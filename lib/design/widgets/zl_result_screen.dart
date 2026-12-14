import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_balanced_text.dart';
import 'package:zolan/design/widgets/zl_button.dart';

enum ZlResultTone { success, failure }

class ZlResultScreen extends StatefulWidget {
  const ZlResultScreen({
    super.key,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.tone = ZlResultTone.success,
    this.art,
    this.onBack,
  });

  final String title;
  final String body;
  final String primaryLabel;
  final ZlTapCallback onPrimary;
  final String? secondaryLabel;
  final ZlTapCallback? onSecondary;
  final ZlResultTone tone;
  final Widget? art;
  final VoidCallback? onBack;

  static const double artSize = 140;

  @override
  State<ZlResultScreen> createState() => _ZlResultScreenState();
}

class _ZlResultScreenState extends State<ZlResultScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this, duration: ZlMotion.elastic);

  @override
  void initState() {
    super.initState();
    widget.tone == ZlResultTone.success ? ZlHaptics.success() : ZlHaptics.error();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.reducesMotion ? _pop.value = 1 : _pop.forward();
    });
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isSuccess = widget.tone == ZlResultTone.success;
    final tint = isSuccess ? c.success : c.dangerAction;
    final soft = isSuccess ? c.successSoft : c.dangerRing;
    final art = ScaleTransition(
      scale: CurvedAnimation(parent: _pop, curve: ZlMotion.springBouncy),
      child:
          widget.art ??
          Container(
            width: ZlResultScreen.artSize,
            height: ZlResultScreen.artSize,
            decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: ZlIcon(isSuccess ? ZlIcons.check : ZlIcons.close, size: 48, color: c.onBrand),
            ),
          ),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        art,
        const SizedBox(height: ZlSpace.s6),
        ZlBalancedText(widget.title, style: context.type.h4),
        const SizedBox(height: ZlSpace.s1),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: ZlBalancedText(widget.body, style: context.type.body.copyWith(color: c.inkSubtle)),
        ),
      ],
    ).zlEnter(context);
    final hasBack = widget.onBack != null;
    return ZlScaffold(
      appBar: hasBack ? ZlAppBar(onBack: widget.onBack) : null,
      body: Align(
        alignment: hasBack ? Alignment.topCenter : Alignment.center,
        child: Padding(
          padding: EdgeInsets.fromLTRB(ZlSpace.gutter, hasBack ? ZlSize.resultTopGap : 0, ZlSpace.gutter, 0),
          child: content,
        ),
      ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ZlButton(label: widget.primaryLabel, onPressed: widget.onPrimary),
          if (widget.secondaryLabel != null) ...[
            const SizedBox(height: ZlSpace.s2h),
            ZlButton(label: widget.secondaryLabel!, onPressed: widget.onSecondary, variant: ZlButtonVariant.secondary),
          ],
        ],
      ),
    );
  }
}
