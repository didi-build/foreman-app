import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// A page that a model wrote, in a web view that is closed off from the app (Foreman's ADR 0142).
/// It takes no touch, goes nowhere and gets no answer. [shown] is all it is told: the theme and
/// the choices.
///
/// The page has no address, so its origin is its own. There is no channel back to the app.
class DrawingFrame extends StatefulWidget {
  const DrawingFrame({required this.page, required this.shown, super.key});

  final String page;
  final Map<String, String> shown;

  @override
  State<DrawingFrame> createState() => _DrawingFrameState();
}

class _DrawingFrameState extends State<DrawingFrame> {
  final _view = WebViewController();
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    // The page's only script is Foreman's own; its policy stops every other one.
    await _view.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _view.setBackgroundColor(const Color(0x00000000));
    await _view.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (_) => NavigationDecision.prevent,
        onPageFinished: (_) async {
          await _tell();
          if (mounted) setState(() => _isLoaded = true);
        },
      ),
    );
    await _view.loadHtmlString(widget.page);
  }

  Future<void> _tell() => _view.runJavaScript(
    'window.postMessage(${jsonEncode(widget.shown)}, "*")',
  );

  @override
  void didUpdateWidget(DrawingFrame old) {
    super.didUpdateWidget(old);
    if (widget.page != old.page) {
      _isLoaded = false;
      unawaited(_view.loadHtmlString(widget.page));
    } else if (_isLoaded) {
      unawaited(_tell());
    }
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Opacity(
      // Its first look may not be the one that is chosen.
      opacity: _isLoaded ? 1 : 0,
      child: WebViewWidget(controller: _view),
    ),
  );
}
