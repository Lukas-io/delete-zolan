abstract final class ZlLinks {
  static const String siteHost = 'usezolan.com';
  static const String terms = 'https://usezolan.com/terms';
  static const String privacy = 'https://usezolan.com/privacy';

  static bool staysInApp(Uri uri) {
    if (uri.scheme != 'https') return false;
    return uri.host == siteHost || uri.host.endsWith('.$siteHost');
  }
}
