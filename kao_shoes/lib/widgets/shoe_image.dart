import 'dart:ui' show ImageFilter;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../data/products.dart';
import '../data/shoe_art.dart';

/// Pictures already shown once in this session. They appear at once with no
/// fade, like an image served from the browser cache.
final Set<String> _shown = {};

/// A product picture with its space reserved up front.
///
/// * The frame has a fixed [aspectRatio], so nothing below it moves when the
///   picture arrives (no layout shift).
/// * The frame is painted in the picture's main colour with a blurred
///   silhouette first, then the sharp picture fades in over it.
class ShoeImage extends StatefulWidget {
  const ShoeImage({
    super.key,
    required this.product,
    this.aspectRatio = 1,
    this.radius = 14,
  });

  final Product product;
  final double aspectRatio;
  final double radius;

  @override
  State<ShoeImage> createState() => _ShoeImageState();
}

class _ShoeImageState extends State<ShoeImage> {
  late final bool _instant = _shown.contains(widget.product.id);
  late final String _svg = shoeSvg(widget.product);

  @override
  void initState() {
    super.initState();
    _shown.add(widget.product.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final picture = SvgPicture.string(
      _svg,
      fit: BoxFit.contain,
      semanticsLabel: p.name,
    );

    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: ColoredBox(
          color: p.tint,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: _instant || reduceMotion
                ? picture
                : TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOut,
                    child: picture,
                    builder: (context, t, child) => Stack(
                      fit: StackFit.expand,
                      children: [
                        // Low-quality placeholder: a blurred blob in the shoe
                        // colour, faded out as the sharp picture comes in.
                        if (t < 1)
                          Opacity(
                            opacity: 1 - t,
                            child: _Blob(color: p.colors.upper),
                          ),
                        Opacity(
                          opacity: t,
                          child: ImageFiltered(
                            imageFilter: ImageFilter.blur(
                              sigmaX: (1 - t) * 8,
                              sigmaY: (1 - t) * 8,
                            ),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: FractionallySizedBox(
        widthFactor: .8,
        heightFactor: .35,
        alignment: const Alignment(0, .35),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
