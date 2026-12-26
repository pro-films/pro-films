import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';

/// Flat hardware enclosure with a crisp 0.75px–1px machined hairline border.
/// Zero drop shadows by design.
class HairlineContainer extends StatelessWidget {
  const HairlineContainer({
    super.key,
    required this.child,
    this.color = CinemaColors.matteCharcoal,
    this.borderColor = CinemaColors.hairlineBorder,
    this.borderWidth = CinemaSpacing.border,
    this.borderRadius = CinemaSpacing.radius6,
    this.padding,
    this.margin,
    this.width,
    this.height,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: child,
    );
  }
}
