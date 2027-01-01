import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// A page that a model wrote, in a frame that is closed off from the app (ADR 0011). It
/// takes no touch and gets no answer. [shown] is all it is told: the theme and the choices.
///
/// Without `allow-same-origin` the frame has an origin of its own, so nothing in it reaches the
/// app's page or what the browser keeps for it.
class DrawingFrame extends StatefulWidget {
  const DrawingFrame({
    required this.page,
    required this.shown,
    required this.onBroken,
    super.key,
  });

  final String page;
  final Map<String, String> shown;

  /// Never called here: a browser does not say when a frame ends.
  final VoidCallback onBroken;

  @override
  State<DrawingFrame> createState() => _DrawingFrameState();
}

class _DrawingFrameState extends State<DrawingFrame> {
  web.HTMLIFrameElement? _frame;
  StreamSubscription<web.Event>? _loads;

  void _fill(Object element) {
    final frame = element as web.HTMLIFrameElement;
    _frame = frame;
    frame.sandbox.add('allow-scripts');
    frame.tabIndex = -1;
    frame.ariaHidden = 'true';
    frame.style
      ..border = '0'
      ..width = '100%'
      ..height = '100%'
      ..pointerEvents = 'none'
      // Its first look may not be the one that is chosen.
      ..visibility = 'hidden';
    // It loads again whenever the browser moves it, and then knows no choice.
    _loads = const web.EventStreamProvider<web.Event>('load')
        .forElement(frame)
        .listen((_) {
          _tell();
          frame.style.visibility = 'visible';
        });
    frame.srcdoc = widget.page.toJS;
  }

  void _tell() =>
      _frame?.contentWindow?.postMessage(widget.shown.jsify(), '*'.toJS);

  @override
  void didUpdateWidget(DrawingFrame old) {
    super.didUpdateWidget(old);
    _tell();
  }

  @override
  void dispose() {
    _loads?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'iframe', onElementCreated: _fill);
}
