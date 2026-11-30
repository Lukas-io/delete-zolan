import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';
import 'package:zolan/design/widgets/bar/zl_bar_title.dart';
import 'package:zolan/design/widgets/bar/zl_frosted_surface.dart';
import 'package:zolan/design/widgets/zl_back_button.dart';

class ZlAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ZlAppBar({
    super.key,
    this.title,
    this.onBack,
    this.showsBack = true,
    this.isClose = false,
    this.trailing,
    this.leadingTitle = false,
    this.bottom,
  });

  final String? title;
  final VoidCallback? onBack;
  final bool showsBack;
  final bool isClose;
  final Widget? trailing;
  final bool leadingTitle;
  final Widget? bottom;

  @override
  Size get preferredSize => const Size.fromHeight(ZlSize.topBar);

  bool get _collapses => leadingTitle && bottom == null && title != null;

  bool get _swapsBottom => bottom != null && title == null;

  @override
  Widget build(BuildContext context) {
    final bar = ZlBarScope.maybeOf(context);
    final content = _content(context, bar);
    if (bar == null) return content;
    final page = Scaffold.maybeOf(context)?.widget.backgroundColor ?? context.colors.surface0;
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Positioned(
          top: -MediaQuery.paddingOf(context).top,
          left: 0,
          right: 0,
          bottom: 0,
          child: ZlFrostedSurface(
            tint: page,
            reveal: bar.reveal,
            hairline: ZlHairlineSide.bottom,
            child: const SizedBox.expand(),
          ),
        ),
        content,
      ],
    );
  }

  Widget _content(BuildContext context, ZlBarController? bar) {
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        height: ZlSize.topBar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Row(
                children: [
                  if (showsBack)
                    ZlBackButton(onPressed: onBack ?? () => Navigator.of(context).maybePop(), isClose: isClose)
                  else if (!leadingTitle)
                    const SizedBox(width: ZlSize.leading),
                  Expanded(child: _middle(context, bar)),
                  trailing ?? (leadingTitle ? const SizedBox.shrink() : const SizedBox(width: ZlSize.leading)),
                ],
              ),
            ),
            if ((_collapses || _swapsBottom) && bar != null)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter + ZlSize.leading),
                  child: Center(
                    child: ZlInlineBarTitle(controller: bar, text: title),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _middle(BuildContext context, ZlBarController? bar) {
    final custom = bottom;
    if (custom == null) return _title(context, bar);
    if (bar == null || title != null) return custom;
    return ZlBarFadeOut(controller: bar, child: custom);
  }

  Widget _title(BuildContext context, ZlBarController? bar) {
    final text = title;
    if (text == null) {
      return bar == null ? const SizedBox.shrink() : Center(child: ZlInlineBarTitle(controller: bar));
    }
    final label = Semantics(
      header: true,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: leadingTitle ? TextAlign.start : TextAlign.center,
        style: leadingTitle ? context.type.h4 : context.type.h6,
      ),
    );
    if (!_collapses || bar == null) return label;
    return ZlCollapsingBarTitle(controller: bar, child: label);
  }
}
