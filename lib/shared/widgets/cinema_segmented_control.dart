import 'package:flutter/widgets.dart';

import '../../core/theme/theme.dart';

/// Descriptor for a single keycap inside [CinemaSegmentedControl].
typedef CinemaSegment<T> = ({T value, String label, String? badge});

/// Machined hardware segmented toggle with a sliding active keycap and amber LED dot.
/// Reused across Cinema Deck (`SEQUENCES` / `IDEA VAULT`) and Director's Shot Brief
/// (`TOP VIEW` / `SIDE VIEW`, `OPERATOR` / `SUBJECT`).
class CinemaSegmentedControl<T> extends StatelessWidget {
  const CinemaSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.height = 40.0,
    this.showActiveDot = true,
  }) : assert(segments.length >= 2, 'Segmented control requires >= 2 segments.');

  final List<CinemaSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;
  final bool showActiveDot;

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = segments.indexWhere((s) => s.value == selected);
    final int safeIndex = selectedIndex < 0 ? 0 : selectedIndex;

    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CinemaColors.matteCharcoal,
        borderRadius: CinemaSpacing.radius6,
        border: Border.all(
          color: CinemaColors.hairlineBorder,
          width: CinemaSpacing.border,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double segmentWidth = constraints.maxWidth / segments.length;

          return Stack(
            children: [
              AnimatedPositioned(
                duration: CinemaMotion.normal,
                curve: CinemaMotion.expoOut,
                left: segmentWidth * safeIndex,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: CinemaColors.subtleGraphite,
                    borderRadius: CinemaSpacing.radius4,
                    border: Border.all(
                      color: CinemaColors.strongBorder,
                      width: CinemaSpacing.hairline,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (int i = 0; i < segments.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (segments[i].value != selected) {
                            CinemaHaptics.tick();
                            onChanged(segments[i].value);
                          }
                        },
                        child: Center(
                          child: _SegmentLabel(
                            label: segments[i].label,
                            badge: segments[i].badge,
                            isSelected: i == safeIndex,
                            showActiveDot: showActiveDot,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel({
    required this.label,
    required this.badge,
    required this.isSelected,
    required this.showActiveDot,
  });

  final String label;
  final String? badge;
  final bool isSelected;
  final bool showActiveDot;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showActiveDot)
          AnimatedContainer(
            duration: CinemaMotion.fast,
            curve: CinemaMotion.expoOut,
            width: isSelected ? 5 : 0,
            height: 5,
            margin: EdgeInsets.only(right: isSelected ? 6 : 0),
            decoration: const BoxDecoration(
              color: CinemaColors.cinemaAmber,
              shape: BoxShape.circle,
            ),
          ),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CinemaTypography.monoSpec.copyWith(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 1.0,
              color: isSelected
                  ? CinemaColors.crispOffWhite
                  : CinemaColors.mutedTitanium,
            ),
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 6),
          Text(
            badge!,
            style: CinemaTypography.monoCode.copyWith(
              color: isSelected
                  ? CinemaColors.cinemaAmber
                  : CinemaColors.dimTitanium,
            ),
          ),
        ],
      ],
    );
  }
}
