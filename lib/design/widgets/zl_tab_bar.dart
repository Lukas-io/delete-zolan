import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlTabItem {
  const ZlTabItem({required this.label, required this.icon, required this.activeIcon});

  final String label;
  final ZlIcons icon;
  final ZlIcons activeIcon;
}

class ZlTabBar extends StatelessWidget {
  const ZlTabBar({super.key, required this.items, required this.index, required this.onSelected});

  final List<ZlTabItem> items;
  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface1,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: SizedBox(
          height: ZlSize.tabBar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4, vertical: ZlSpace.s2),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _TabButton(
                      item: items[i],
                      isActive: i == index,
                      onTap: () {
                        if (i != index) ZlHaptics.selectionChanged();
                        onSelected(i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.item, required this.isActive, required this.onTap});

  final ZlTabItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = isActive ? c.brand : c.inkPlaceholder;
    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: onTap,
        pressedScale: 0.92,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ZlSwap(
              value: isActive,
              scaleFrom: 0.8,
              child: ZlIcon(isActive ? item.activeIcon : item.icon, size: ZlSize.iconTab, color: color),
            ),
            const SizedBox(height: ZlSpace.s1),
            AnimatedDefaultTextStyle(
              duration: ZlMotion.of(context, ZlMotion.quick),
              style: context.type.caption.copyWith(color: color),
              child: Text(item.label, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}
