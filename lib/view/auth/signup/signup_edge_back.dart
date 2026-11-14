import 'package:flutter/material.dart';

class SignupEdgeBack extends StatefulWidget {
  const SignupEdgeBack({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<SignupEdgeBack> createState() => _SignupEdgeBackState();
}

class _SignupEdgeBackState extends State<SignupEdgeBack> {
  static const double _edgeWidth = 24;
  static const double _travelToBack = 72;
  static const double _flickToBack = 500;

  double _travel = 0;

  void _end(DragEndDetails details) {
    final isFlick = (details.primaryVelocity ?? 0) > _flickToBack;
    if (isFlick || _travel > _travelToBack) widget.onBack();
    _travel = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      width: _edgeWidth,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragStart: (_) => _travel = 0,
        onHorizontalDragUpdate: (details) => _travel += details.delta.dx,
        onHorizontalDragEnd: _end,
        onHorizontalDragCancel: () => _travel = 0,
      ),
    );
  }
}
