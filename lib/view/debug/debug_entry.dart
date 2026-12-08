import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/debug_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class DebugEntry extends StatefulWidget {
  const DebugEntry({super.key, required this.child});

  static const bool isShown = false;

  static const double size = 28;
  static const double idleOpacity = 0.55;

  final Widget child;

  @override
  State<DebugEntry> createState() => _DebugEntryState();
}

class _DebugEntryState extends State<DebugEntry> {
  Offset _offset = const Offset(ZlSpace.s2, 160);

  void _drag(DragUpdateDetails details, Size bounds) {
    final next = _offset + details.delta;
    setState(() {
      _offset = Offset(
        next.dx.clamp(0, bounds.width - DebugEntry.size),
        next.dy.clamp(0, bounds.height - DebugEntry.size),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode || !DebugEntry.isShown) return widget.child;
    final bounds = MediaQuery.sizeOf(context);
    final c = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        Positioned(
          left: _offset.dx,
          top: _offset.dy,
          child: Semantics(
            button: true,
            label: context.strings.debugEntryLabel,
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => ZolanRouter.router.push(DebugRoutes.security),
              onPanUpdate: (details) => _drag(details, bounds),
              child: Opacity(
                opacity: DebugEntry.idleOpacity,
                child: Container(
                  width: DebugEntry.size,
                  height: DebugEntry.size,
                  decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
