import 'package:foreman_app/design/line_icon.dart';
import 'package:foreman_app/design/tappable.dart';
import 'package:foreman_app/design/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One thing in a [Carousel].
class Slide {
  const Slide(this.title, this.child);

  /// What a screen reader calls it.
  final String title;
  final Widget child;
}

/// A few things side by side, one shown at a time. A swipe or an arrow shows the next. It is as
/// tall as its tallest slide, so that nothing below it moves.
class Carousel extends StatefulWidget {
  const Carousel({required this.label, required this.slides, super.key});

  final String label;
  final List<Slide> slides;

  @override
  State<Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<Carousel> {
  final _scroll = ScrollController();
  double _width = 0;
  int _shown = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_follow);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _follow() {
    final last = widget.slides.length - 1;
    final shown = (_scroll.offset / _width).round().clamp(0, last);
    if (shown != _shown) setState(() => _shown = shown);
  }

  void _show(int index) {
    final offset = index * _width;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(offset);
    } else {
      _scroll.animateTo(offset, duration: Motion.quick, curve: Motion.ease);
    }
  }

  /// The arrow to the slide at [index], or its empty place when there is none.
  Widget _arrow(int index, String way, LineIcons icon) {
    final Carousel(:slides) = widget;
    if (index < 0 || index >= slides.length) {
      return const SizedBox.square(dimension: touchTarget);
    }
    return Tappable(
      onTap: () => _show(index),
      label: '$way: ${slides[index].title}',
      corners: Corners.pill,
      child: SizedBox.square(
        dimension: touchTarget,
        child: Center(child: LineIcon(icon)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Carousel(:label, :slides) = widget;
    final shown = _shown.clamp(0, slides.length - 1);
    final colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s2,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              _width = constraints.maxWidth;
              return SingleChildScrollView(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                physics: const PageScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final Slide(:child) in slides)
                      SizedBox(width: _width, child: child),
                  ],
                ),
              );
            },
          ),
          if (slides.length > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: Space.s2,
              children: [
                _arrow(shown - 1, 'Previous', LineIcons.back),
                for (var index = 0; index < slides.length; index++)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: index == shown ? colors.text : colors.control,
                      shape: BoxShape.circle,
                    ),
                  ),
                _arrow(shown + 1, 'Next', LineIcons.forward),
              ],
            ),
        ],
      ),
    );
  }
}
