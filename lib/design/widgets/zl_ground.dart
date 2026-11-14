import 'package:flutter/material.dart';

class ZlGround extends StatelessWidget {
  const ZlGround({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(color: color, child: child);
}
