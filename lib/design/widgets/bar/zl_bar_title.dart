import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_bar_motion.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';

class ZlInlineBarTitle extends StatefulWidget {
  const ZlInlineBarTitle({super.key, required this.controller, this.text});

  final ZlBarController controller;
  final String? text;

  @override
  State<ZlInlineBarTitle> createState() => _ZlInlineBarTitleState();
}

class _ZlInlineBarTitleState extends State<ZlInlineBarTitle> with TickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: ZlBarMotion.titleIn,
    reverseDuration: ZlBarMotion.titleOut,
    value: _target,
  );
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: ZlBarMotion.titleRiseDuration,
    value: _target,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _fade,
    curve: ZlMotion.fadeCurve,
    reverseCurve: ZlMotion.fadeExitCurve,
  );
  late final CurvedAnimation _travel = CurvedAnimation(parent: _rise, curve: ZlMotion.springSmooth);

  double get _target => widget.controller.isInline.value ? 1 : 0;

  @override
  void initState() {
    super.initState();
    widget.controller.isInline.addListener(_onInlineChanged);
  }

  @override
  void didUpdateWidget(ZlInlineBarTitle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.isInline.removeListener(_onInlineChanged);
    widget.controller.isInline.addListener(_onInlineChanged);
    _fade.value = _target;
    _rise.value = _target;
  }

  @override
  void dispose() {
    widget.controller.isInline.removeListener(_onInlineChanged);
    _opacity.dispose();
    _travel.dispose();
    _fade.dispose();
    _rise.dispose();
    super.dispose();
  }

  void _onInlineChanged() {
    if (!mounted) return;
    final target = _target;
    if (widget.controller.isInlineInstant || context.reducesMotion) {
      _fade.value = target;
      _rise.value = target;
      return;
    }
    if (target == 0) {
      _fade.reverse();
      return;
    }
    if (_fade.value == 0) _rise.value = 0;
    _fade.forward();
    _rise.forward();
  }

  @override
  Widget build(BuildContext context) {
    final style = context.type.h6;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: FadeTransition(
          opacity: _opacity,
          child: AnimatedBuilder(
            animation: _travel,
            builder: (context, child) =>
                Transform.translate(offset: Offset(0, (1 - _travel.value) * ZlBarMotion.titleRise), child: child),
            child: ValueListenableBuilder<String?>(
              valueListenable: widget.controller.inlineText,
              builder: (context, inlineText, _) => Text(
                widget.text ?? inlineText ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ZlCollapsingBarTitle extends StatelessWidget {
  const ZlCollapsingBarTitle({super.key, required this.controller, required this.child});

  final ZlBarController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = context.reducesMotion;
    return AnimatedBuilder(
      animation: Listenable.merge([controller.pixels, controller.isInline]),
      child: child,
      builder: (context, child) {
        final progress = reduced
            ? (controller.isInline.value ? 1.0 : 0.0)
            : ZlBarMotion.collapseFor(controller.pixels.value);
        return IgnorePointer(
          ignoring: progress >= 1,
          child: Opacity(
            opacity: 1 - progress,
            child: Transform.translate(
              offset: Offset(0, reduced ? 0 : -progress * ZlBarMotion.collapseRise),
              child: Transform.scale(
                scale: reduced ? 1 : 1 - progress * (1 - ZlBarMotion.collapseScale),
                alignment: Alignment.centerLeft,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class ZlBarFadeOut extends StatefulWidget {
  const ZlBarFadeOut({super.key, required this.controller, required this.child});

  final ZlBarController controller;
  final Widget child;

  @override
  State<ZlBarFadeOut> createState() => _ZlBarFadeOutState();
}

class _ZlBarFadeOutState extends State<ZlBarFadeOut> with SingleTickerProviderStateMixin {
  late final AnimationController _visible = AnimationController(
    vsync: this,
    duration: ZlBarMotion.titleIn,
    reverseDuration: ZlBarMotion.titleOut,
    value: _target,
  );
  late final CurvedAnimation _opacity = CurvedAnimation(
    parent: _visible,
    curve: ZlMotion.fadeCurve,
    reverseCurve: ZlMotion.fadeExitCurve,
  );

  double get _target => widget.controller.isInline.value ? 0 : 1;

  @override
  void initState() {
    super.initState();
    widget.controller.isInline.addListener(_onInlineChanged);
  }

  @override
  void didUpdateWidget(ZlBarFadeOut oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.isInline.removeListener(_onInlineChanged);
    widget.controller.isInline.addListener(_onInlineChanged);
    _visible.value = _target;
  }

  @override
  void dispose() {
    widget.controller.isInline.removeListener(_onInlineChanged);
    _opacity.dispose();
    _visible.dispose();
    super.dispose();
  }

  void _onInlineChanged() {
    if (!mounted) return;
    if (widget.controller.isInlineInstant || context.reducesMotion) {
      _visible.value = _target;
      return;
    }
    if (_target == 0) {
      _visible.reverse();
    } else {
      _visible.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      child: widget.child,
      builder: (context, child) => IgnorePointer(
        ignoring: _opacity.value == 0,
        child: Opacity(opacity: _opacity.value, child: child),
      ),
    );
  }
}
