import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class ZlFocusGate extends InheritedWidget {
  const ZlFocusGate({super.key, required this.isOpen, required super.child});

  final ValueListenable<bool> isOpen;

  static ValueListenable<bool>? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<ZlFocusGate>()?.isOpen;
  }

  @override
  bool updateShouldNotify(ZlFocusGate oldWidget) => isOpen != oldWidget.isOpen;
}

abstract final class ZlRouteFocus {
  static void request(BuildContext context, FocusNode node) {
    final gate = ZlFocusGate.maybeOf(context);
    if (gate != null && !gate.value) {
      _focusWhenOpen(gate, context, node);
      return;
    }
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focus(context, node));
      return;
    }
    late final AnimationStatusListener listener;
    listener = (status) {
      if (status != AnimationStatus.completed) return;
      animation.removeStatusListener(listener);
      _focus(context, node);
    };
    animation.addStatusListener(listener);
  }

  static void _focusWhenOpen(ValueListenable<bool> gate, BuildContext context, FocusNode node) {
    late final VoidCallback listener;
    listener = () {
      if (!gate.value) return;
      gate.removeListener(listener);
      _focus(context, node);
    };
    gate.addListener(listener);
  }

  static void _focus(BuildContext context, FocusNode node) {
    if (context.mounted && node.context != null && node.canRequestFocus) node.requestFocus();
  }
}
