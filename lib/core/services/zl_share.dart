import 'package:flutter/painting.dart';
import 'package:share_plus/share_plus.dart';

abstract final class ZlShare {
  static Future<void> text(String text, {Rect? origin}) {
    return SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
  }
}
