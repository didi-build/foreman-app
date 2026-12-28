import 'dart:async';

import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One line of text. When it is too long, it slides to its end and back once, and Didi can swipe
/// it at any time. It fades out on the side where there is more.
class SlidingText extends StatefulWidget {
  const SlidingText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  State<SlidingText> createState() => _SlidingTextState();
}

class _SlidingTextState extends State<SlidingText> {
  /// Long enough to read the start, and then the end.
  static const _pause = Duration(milliseconds: 1500);
  static const double _pixelsPerSecond = 40;
  static const double _fade = 20;

  final _scroll = ScrollController();
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _next = Timer(_pause, _slideThereAndBack);
  }

  @override
  void didUpdateWidget(SlidingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    _next?.cancel();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _next = Timer(_pause, _slideThereAndBack);
  }

  @override
  void dispose() {
    _next?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _slideThereAndBack() {
    if (!mounted || MediaQuery.disableAnimationsOf(context)) return;
    // Didi already swiped it.
    if (_scroll.offset != 0) return;
    final end = _scroll.position.maxScrollExtent;
    if (end == 0) return;
    unawaited(_slideTo(end));
    _next = Timer(_slideTime(end) + _pause, () {
      // Somewhere else by now, Didi swiped it.
      if (mounted && _scroll.offset == end) unawaited(_slideTo(0));
    });
  }

  Duration _slideTime(double distance) =>
      Duration(milliseconds: (distance / _pixelsPerSecond * 1000).round());

  Future<void> _slideTo(double offset) => _scroll.animateTo(
    offset,
    duration: _slideTime((_scroll.offset - offset).abs()),
    curve: Curves.linear,
  );

  Shader _fadeWhereThereIsMore(Rect bounds) {
    const shown = Color(0xFFFFFFFF);
    const hidden = Color(0x00FFFFFF);
    final position = _scroll.hasClients && _scroll.position.hasContentDimensions
        ? _scroll.position
        : null;
    final edge = (_fade / bounds.width).clamp(0.0, 0.5);
    return LinearGradient(
      colors: [
        (position?.extentBefore ?? 0) > 0 ? hidden : shown,
        shown,
        shown,
        (position?.extentAfter ?? 0) > 0 ? hidden : shown,
      ],
      stops: [0, edge, 1 - edge, 1],
    ).createShader(bounds);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scroll,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: _fadeWhereThereIsMore,
        child: child,
      ),
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Text(
          widget.text,
          maxLines: 1,
          softWrap: false,
          style: widget.style ?? context.text.labelMedium,
        ),
      ),
    );
  }
}
