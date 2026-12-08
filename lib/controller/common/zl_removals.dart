import 'package:get/get.dart';
import 'package:zolan/design/motion/zl_motion.dart';

mixin ZlRemovals {
  final RxSet<String> removing = <String>{}.obs;

  Future<void> removeCollapsing(
    String id, {
    required Future<void> Function() delete,
    required void Function() drop,
  }) async {
    removing.add(id);
    final collapsed = Future<void>.delayed(ZlMotion.quick);
    try {
      await delete();
      await collapsed;
      drop();
    } finally {
      removing.remove(id);
    }
  }
}
