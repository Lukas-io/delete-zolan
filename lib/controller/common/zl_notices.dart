import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/zl_notice.dart';

mixin ZlNotices on GetxController {
  final Rxn<ZlNotice> notice = Rxn<ZlNotice>();

  void notify(ZlNoticeKind kind, {String? detail}) => notice.value = ZlNotice(kind, detail: detail);

  void notifyFailure(ZlApiException error) => notify(ZlNoticeKind.failure, detail: error.message);
}
