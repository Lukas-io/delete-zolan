import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:zolan/core/config/zl_links.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/services/zl_external_links.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';

enum _WebStatus { loading, ready, failed }

class ZlWebScreen extends StatefulWidget {
  const ZlWebScreen({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<ZlWebScreen> createState() => _ZlWebScreenState();
}

class _ZlWebScreenState extends State<ZlWebScreen> {
  static const Set<String> _externalSchemes = {'https', 'mailto', 'tel'};

  late final WebViewController _controller = WebViewController();
  _WebStatus _status = _WebStatus.loading;
  bool _canGoBack = false;
  bool _isConfigured = false;

  Uri get _home => Uri.parse(widget.url);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isConfigured) return;
    _isConfigured = true;
    _configure(context.colors.surface0);
  }

  Future<void> _configure(Color background) async {
    await _controller.setJavaScriptMode(JavaScriptMode.disabled);
    await _controller.setBackgroundColor(background);
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _onNavigationRequest,
        onPageFinished: _onPageFinished,
        onUrlChange: (_) => _syncCanGoBack(),
        onWebResourceError: _onError,
      ),
    );
    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      await platform.setAllowFileAccess(false);
      await platform.setAllowContentAccess(false);
      await platform.setMixedContentMode(MixedContentMode.neverAllow);
    }
    await _controller.loadRequest(_home);
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;
    if (ZlLinks.staysInApp(uri)) return NavigationDecision.navigate;
    if (request.isMainFrame && _externalSchemes.contains(uri.scheme)) _openExternally(uri);
    return NavigationDecision.prevent;
  }

  Future<void> _openExternally(Uri uri) async {
    await ZlExternalLinks.openUri(uri);
  }

  void _onPageFinished(String url) {
    _syncCanGoBack();
    if (_status == _WebStatus.loading) setState(() => _status = _WebStatus.ready);
  }

  void _onError(WebResourceError error) {
    if (error.isForMainFrame == false || !mounted) return;
    setState(() => _status = _WebStatus.failed);
  }

  Future<void> _syncCanGoBack() async {
    final canGoBack = await _controller.canGoBack();
    if (mounted && canGoBack != _canGoBack) setState(() => _canGoBack = canGoBack);
  }

  void _retry() {
    setState(() => _status = _WebStatus.loading);
    _controller.loadRequest(_home);
  }

  void _onPopInvoked(bool didPop, Object? result) {
    if (!didPop) _controller.goBack();
  }

  bool get _holdsBackInWeb => _canGoBack && Theme.of(context).platform == TargetPlatform.android;

  @override
  Widget build(BuildContext context) {
    final isReady = _status == _WebStatus.ready;
    return PopScope(
      canPop: !_holdsBackInWeb,
      onPopInvokedWithResult: _onPopInvoked,
      child: ZlScaffold(
        appBar: ZlAppBar(title: widget.title),
        body: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              ignoring: !isReady,
              child: AnimatedOpacity(
                opacity: isReady ? 1 : 0,
                duration: ZlMotion.of(context, ZlMotion.standard),
                curve: ZlMotion.fadeCurve,
                child: WebViewWidget(controller: _controller),
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _status == _WebStatus.loading ? 1 : 0,
                duration: ZlMotion.of(context, ZlMotion.handoff),
                curve: Curves.easeInOut,
                child: const ZlContentSpinner(),
              ),
            ),
            if (_status == _WebStatus.failed)
              ZlStateCard(body: context.strings.commonPageLoadFailedBody, onAction: _retry),
          ],
        ),
      ),
    );
  }
}
