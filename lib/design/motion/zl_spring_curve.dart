import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class ZlSpringCurve extends Curve {
  ZlSpringCurve({required double bounce})
    : _simulation = SpringSimulation(SpringDescription.withDurationAndBounce(bounce: bounce), 0, 1, 0) {
    _settle = _settleTime(_simulation);
  }

  static const double _tolerance = 0.005;
  static const double _step = 0.001;

  final SpringSimulation _simulation;
  late final double _settle;

  static double _settleTime(SpringSimulation simulation) {
    var last = 0.0;
    for (var t = 0.0; t < 5; t += _step) {
      if ((simulation.x(t) - 1).abs() > _tolerance) last = t;
    }
    return last + _step;
  }

  @override
  double transformInternal(double t) => _simulation.x(t * _settle);
}
