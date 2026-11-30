abstract final class ZlPath {
  static String of(String pattern, Map<String, String> params) {
    var path = pattern;
    params.forEach((name, value) {
      path = path.replaceFirst(':$name', Uri.encodeComponent(value));
    });
    return path;
  }

  static String code(String code) => code.toLowerCase();

  static String withQuery(String path, Map<String, String?> query) {
    final present = {
      for (final entry in query.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
    return Uri(path: path, queryParameters: present.isEmpty ? null : present).toString();
  }
}
