import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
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

  @override
  Widget build(BuildContext context) {
    final style = leadingTitle ? context.type.h4 : context.type.h6;
    return Material(
      color: Colors.transparent,
      child: SizedBox(
        height: ZlSize.topBar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Row(
            children: [
              if (showsBack)
                ZlBackButton(onPressed: onBack ?? () => Navigator.of(context).maybePop(), isClose: isClose)
              else if (!leadingTitle)
                const SizedBox(width: 44),
              Expanded(
                child: bottom ??
                    (title == null
                        ? const SizedBox.shrink()
                        : Semantics(
                            header: true,
                            child: Text(
                              title!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: leadingTitle ? TextAlign.start : TextAlign.center,
                              style: style,
                            ),
                          )),
              ),
              trailing ?? (leadingTitle ? const SizedBox.shrink() : const SizedBox(width: 44)),
            ],
          ),
        ),
      ),
    );
  }
}
