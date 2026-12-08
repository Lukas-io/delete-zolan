import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';

class ZlFieldErrors {
  final RxMap<String, String> _messages = <String, String>{}.obs;

  bool get hasAny => _messages.isNotEmpty;

  String? of(String field) => _messages[field];

  void clear(String field) {
    if (_messages.containsKey(field)) _messages.remove(field);
  }

  void reset() => _messages.clear();

  bool apply(ZlApiException error) {
    if (error.fieldErrors.isEmpty) return false;
    _messages.assignAll({for (final item in error.fieldErrors) item.field: item.message});
    return true;
  }
}
