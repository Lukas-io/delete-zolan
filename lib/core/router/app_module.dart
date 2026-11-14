import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/data_module.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/router/zolan_module.dart';

class AppModule implements ZolanModule {
  const AppModule();

  @override
  List<RouteBase> get routes => const [];

  @override
  void bind() {
    ZlData.register();
    Get.put(SessionController(Get.find<SessionRepository>()), permanent: true);
  }
}
