import 'package:flutter/widgets.dart';

abstract final class ZlRouteFocus {
  static void request(BuildContext context, FocusNode node) {
    final animation = ModalRoute.of(context)?.animation;
    void focus() {
      if (node.context != null && node.canRequestFocus) node.requestFocus();
    }

    if (animation == null || animation.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => focus());
      return;
    }
    late final AnimationStatusListener listener;
    listener = (status) {
      if (status != AnimationStatus.completed) return;
      animation.removeStatusListener(listener);
      focus();
    };
    animation.addStatusListener(listener);
  }
}
