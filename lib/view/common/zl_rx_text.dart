import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class ZlRxText {
  ZlRxText(this.source) : controller = TextEditingController(text: source.value) {
    _follow = ever<String>(source, _pull);
  }

  final RxString source;
  final TextEditingController controller;
  late final Worker _follow;

  void _pull(String value) {
    if (controller.text != value) controller.text = value;
  }

  void dispose() {
    _follow.dispose();
    controller.dispose();
  }
}
