import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A page that a model wrote, in a web view that is closed off from the app (ADR 0011). It takes no
/// touch, goes nowhere and gets no answer. [shown] is all it is told: the theme and the choices.
class DrawingFrame extends StatefulWidget {
  const DrawingFrame({
    required this.page,
    required this.shown,
    required this.onBroken,
    super.key,
  });

  final String page;
  final Map<String, String> shown;

  /// The page ended by itself, such as when the phone has no memory left for it.
  final VoidCallback onBroken;

  @override
  State<DrawingFrame> createState() => _DrawingFrameState();
}

class _DrawingFrameState extends State<DrawingFrame> {
  /// The name that Android's side has for it (DrawingFrames.kt).
  static const _name = 'build.didi.foreman/drawing';

  MethodChannel? _view;
  bool _isLoaded = false;

  void _connect(int id) =>
      _view = MethodChannel('$_name/$id')
        ..setMethodCallHandler((call) async {
          if (!mounted) return;
          switch (call.method) {
            case 'loaded':
              await _tell();
              if (mounted) setState(() => _isLoaded = true);
            case 'broke':
              widget.onBroken();
          }
        });

  Future<void> _tell() async => _view?.invokeMethod('show', widget.shown);

  @override
  void didUpdateWidget(DrawingFrame old) {
    super.didUpdateWidget(old);
    if (_isLoaded) unawaited(_tell());
  }

  @override
  void dispose() {
    _view?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Opacity(
      // Its first look may not be the one that is chosen.
      opacity: _isLoaded ? 1 : 0,
      child: AndroidView(
        viewType: _name,
        creationParams: widget.page,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _connect,
      ),
    ),
  );
}
