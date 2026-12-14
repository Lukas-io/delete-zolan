import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

abstract final class ZlWidgetCapture {
  static const double _parkedOffsetFactor = 2;

  static Future<Uint8List> png(
    BuildContext context, {
    required Widget child,
    required double width,
    double pixelRatio = 3,
  }) async {
    final overlay = Overlay.of(context, rootOverlay: true);
    final boundaryKey = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -width * _parkedOffsetFactor,
        top: 0,
        width: width,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: Material(
            type: MaterialType.transparency,
            child: RepaintBoundary(key: boundaryKey, child: child),
          ),
        ),
      ),
    );
    overlay.insert(entry);
    try {
      await SchedulerBinding.instance.endOfFrame;
      final boundary = boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return data!.buffer.asUint8List();
    } finally {
      entry.remove();
      entry.dispose();
    }
  }
}
