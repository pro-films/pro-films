import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../data/cinema_providers.dart';

/// Horizontal tactile occasion filter strip with active Cinema Amber dot indicator.
class OccasionFilterBar extends ConsumerWidget {
  const OccasionFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OccasionCategory? selected = ref.watch(selectedOccasionProvider);
    final notifier = ref.read(selectedOccasionProvider.notifier);

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
        physics: const BouncingScrollPhysics(),
        itemCount: CinemaLibrary.occasions.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: CinemaSpacing.xs),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _OccasionChip(
              code: 'ALL',
              label: 'SEQUENCES',
              isSelected: selected == null,
              onTap: () {
                if (selected != null) {
                  CinemaHaptics.tick();
                  notifier.clear();
                }
              },
            );
          }

          final OccasionCategory occasion = CinemaLibrary.occasions[index - 1];
          final bool isSelected = selected == occasion;

          return _OccasionChip(
            code: occasion.code,
            label: occasion.shortLabel.toUpperCase(),
            isSelected: isSelected,
            onTap: () {
              CinemaHaptics.tick();
              notifier.select(occasion);
            },
          );
        },
      ),
    );
  }
}

class _OccasionChip extends StatelessWidget {
  const _OccasionChip({
    required this.code,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String code;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: CinemaMotion.fast,
        curve: CinemaMotion.expoOut,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? CinemaColors.subtleGraphite
              : CinemaColors.matteCharcoal,
          borderRadius: CinemaSpacing.radius4,
          border: Border.all(
            color: isSelected
                ? CinemaColors.cinemaAmber
                : CinemaColors.hairlineBorder,
            width: isSelected ? CinemaSpacing.activeBorder : CinemaSpacing.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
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
            Text(
              code,
              style: CinemaTypography.monoCode.copyWith(
                color: isSelected
                    ? CinemaColors.cinemaAmber
                    : CinemaColors.dimTitanium,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: CinemaTypography.monoChip.copyWith(
                color: isSelected
                    ? CinemaColors.crispOffWhite
                    : CinemaColors.mutedTitanium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
