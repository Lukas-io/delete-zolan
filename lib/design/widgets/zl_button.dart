import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_press_scale.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/theme/zl_palette.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

enum ZlButtonVariant { primary, secondary, gray, outlined, text, destructive, danger }

enum ZlButtonSize {
  regular(ZlSize.button, ZlSpace.s4),
  compact(36, ZlSpace.s4);

  const ZlButtonSize(this.height, this.padding);

  final double height;
  final double padding;
}

@immutable
class ZlButtonColors {
  const ZlButtonColors({required this.background, required this.pressed, required this.foreground, this.border});

  final Color background;
  final Color pressed;
  final Color foreground;
  final Color? border;
}

class ZlButton extends StatelessWidget {
  const ZlButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = ZlButtonVariant.primary,
    this.size = ZlButtonSize.regular,
    this.leading,
    this.leadingWidget,
    this.trailing,
    this.isBlock = true,
    this.isLoading = false,
    this.acceptsPressWhileLoading = false,
    this.swapsLabel = false,
    this.semanticLabel,
  });

  final String label;
  final ZlTapCallback? onPressed;
  final ZlButtonVariant variant;
  final ZlButtonSize size;
  final ZlIcons? leading;
  final Widget? leadingWidget;
  final ZlIcons? trailing;
  final bool isBlock;
  final bool isLoading;
  final bool acceptsPressWhileLoading;
  final bool swapsLabel;
  final String? semanticLabel;

  static ZlButtonColors colorsOf(ZlButtonVariant variant, ZlPalette c) => switch (variant) {
    ZlButtonVariant.primary => ZlButtonColors(background: c.brand, pressed: c.brandPressed, foreground: c.onBrand),
    ZlButtonVariant.secondary => ZlButtonColors(
      background: c.brandSoft,
      pressed: Color.alphaBlend(c.brand.withValues(alpha: 0.08), c.brandSoft),
      foreground: c.brand,
    ),
    ZlButtonVariant.gray => ZlButtonColors(background: c.fill, pressed: c.fillPressed, foreground: c.ink),
    ZlButtonVariant.outlined => ZlButtonColors(
      background: c.surface1,
      pressed: c.fill,
      foreground: c.ink,
      border: c.lineStrong,
    ),
    ZlButtonVariant.text => ZlButtonColors(
      background: c.brand.withValues(alpha: 0),
      pressed: c.brandSoft,
      foreground: c.brand,
    ),
    ZlButtonVariant.destructive => ZlButtonColors(
      background: c.dangerRing,
      pressed: Color.alphaBlend(c.dangerAction.withValues(alpha: 0.08), c.dangerRing),
      foreground: c.dangerStrong,
    ),
    ZlButtonVariant.danger => ZlButtonColors(background: c.danger, pressed: c.dangerStrong, foreground: c.onDanger),
  };

  @override
  Widget build(BuildContext context) {
    return ZlAsyncTap(
      onTap: onPressed,
      builder: (context, isBusy, onTap) =>
          _ZlButtonBody(button: this, isLoading: isLoading || isBusy, onPressed: onTap),
    );
  }
}

class _ZlButtonBody extends StatefulWidget {
  const _ZlButtonBody({required this.button, required this.isLoading, required this.onPressed});

  final ZlButton button;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  State<_ZlButtonBody> createState() => _ZlButtonBodyState();
}

class _ZlButtonBodyState extends State<_ZlButtonBody> with SingleTickerProviderStateMixin {
  late final AnimationController _loading = AnimationController(vsync: this, value: widget.isLoading ? 1 : 0);
  late final Animation<double> _spinnerOpacity = CurvedAnimation(parent: _loading, curve: ZlMotion.fadeCurve);
  late final Animation<double> _labelOpacity = Tween<double>(begin: 1, end: 0).animate(_spinnerOpacity);

  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && (widget.button.acceptsPressWhileLoading || !widget.isLoading);

  @override
  void didUpdateWidget(_ZlButtonBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading == oldWidget.isLoading) return;
    final target = widget.isLoading ? 1.0 : 0.0;
    final duration = ZlMotion.of(context, ZlMotion.quick);
    if (duration == Duration.zero) {
      _loading.value = target;
      return;
    }
    _loading.animateTo(target, duration: duration);
  }

  @override
  void dispose() {
    _loading.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_isPressed != value) setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = ZlButton.colorsOf(widget.button.variant, context.colors);
    final label = Text(
      widget.button.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (widget.button.size == ZlButtonSize.compact ? context.type.bodyBold : context.type.bodyLgBold).copyWith(
        color: palette.foreground,
      ),
    );
    final row = Row(
      mainAxisSize: widget.button.isBlock ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.button.leadingWidget != null)
          Padding(
            padding: const EdgeInsets.only(right: ZlSpace.s1h),
            child: widget.button.leadingWidget,
          )
        else if (widget.button.leading != null)
          Padding(
            padding: const EdgeInsets.only(right: ZlSpace.s1h),
            child: ZlIcon(widget.button.leading!, size: ZlSize.iconBar, color: palette.foreground),
          ),
        Flexible(child: label),
        if (widget.button.trailing != null)
          Padding(
            padding: const EdgeInsets.only(left: ZlSpace.s1h),
            child: ZlIcon(widget.button.trailing!, size: ZlSize.iconBar, color: palette.foreground),
          ),
      ],
    );
    final content = AnimatedBuilder(
      animation: _loading,
      child: FadeTransition(
        opacity: _labelOpacity,
        child: widget.button.swapsLabel ? ZlSwap(value: widget.button.label, child: row) : row,
      ),
      builder: (context, labelled) => Stack(
        alignment: Alignment.center,
        children: [
          labelled!,
          if (_loading.value > 0)
            IgnorePointer(
              child: FadeTransition(
                opacity: _spinnerOpacity,
                child: ZlSpinner(color: palette.foreground, size: 18),
              ),
            ),
        ],
      ),
    );
    final dimmed = widget.onPressed == null && !widget.isLoading;
    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.button.semanticLabel,
      excludeSemantics: widget.button.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _isEnabled ? (_) => _setPressed(true) : null,
        onTapUp: _isEnabled ? (_) => _setPressed(false) : null,
        onTapCancel: () => _setPressed(false),
        onTap: _isEnabled ? widget.onPressed : null,
        child: ZlPressScale(
          isPressed: _isPressed,
          pressedScale: widget.button.isBlock ? 0.98 : 0.97,
          child: AnimatedOpacity(
            duration: ZlMotion.of(context, ZlMotion.quick),
            curve: ZlMotion.fadeCurve,
            opacity: dimmed ? 0.5 : 1,
            child: AnimatedContainer(
              duration: _isPressed ? Duration.zero : ZlMotion.of(context, ZlMotion.quick),
              curve: ZlMotion.fadeCurve,
              height: widget.button.size.height,
              width: widget.button.isBlock ? double.infinity : null,
              padding: EdgeInsets.symmetric(horizontal: widget.button.size.padding),
              decoration: ShapeDecoration(
                color: _isPressed ? palette.pressed : palette.background,
                shape: StadiumBorder(
                  side: palette.border == null ? BorderSide.none : BorderSide(color: palette.border!),
                ),
              ),
              alignment: widget.button.isBlock ? Alignment.center : null,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
