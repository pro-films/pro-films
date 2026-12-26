import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';

/// Tactile machined button wrapper providing a crisp micro-scale detent
/// (`Curves.easeOutExpo`) and hardware haptic feedback with zero Material ripple.
class CinemaTactilePressable extends StatefulWidget {
  const CinemaTactilePressable({
    super.key,
    required this.child,
    required this.onTap,
    this.haptic = CinemaHaptics.tick,
    this.pressedScale = 0.986,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Future<void> Function()? haptic;
  final double pressedScale;
  final bool enabled;

  @override
  State<CinemaTactilePressable> createState() => _CinemaTactilePressableState();
}

class _CinemaTactilePressableState extends State<CinemaTactilePressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool active = widget.enabled && widget.onTap != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _setPressed(true) : null,
      onTapUp: active ? (_) => _setPressed(false) : null,
      onTapCancel: active ? () => _setPressed(false) : null,
      onTap: active
          ? () {
              widget.haptic?.call();
              widget.onTap?.call();
            }
          : null,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: CinemaMotion.fast,
        curve: CinemaMotion.expoOut,
        child: AnimatedOpacity(
          opacity: active ? (_pressed ? 0.88 : 1.0) : 0.45,
          duration: CinemaMotion.fast,
          curve: CinemaMotion.expoOut,
          child: widget.child,
        ),
      ),
    );
  }
}
