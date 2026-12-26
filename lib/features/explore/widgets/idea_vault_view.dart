import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/theme.dart';
import '../../../data/cinema_library.dart';
import '../../../data/cinema_providers.dart';
import '../../../shared/widgets/cinema_spec_pill.dart';
import '../../../shared/widgets/cinema_tactile_pressable.dart';
import '../../../shared/widgets/hairline_container.dart';
import '../../../shared/widgets/mood_swatch_strip.dart';
import 'trajectory_wireframe_preview.dart';

/// Searchable, multi-facet filterable Idea Vault covering all 42 standalone shots
/// by camera movement, angle category, and lighting condition.
class IdeaVaultView extends ConsumerStatefulWidget {
  const IdeaVaultView({
    super.key,
    required this.onSelectShot,
    required this.onRollDice,
  });

  final void Function(ShotSpec shot, String heroTag) onSelectShot;
  final VoidCallback onRollDice;

  @override
  ConsumerState<IdeaVaultView> createState() => _IdeaVaultViewState();
}

class _IdeaVaultViewState extends ConsumerState<IdeaVaultView> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final String initial = ref.read(ideaVaultFilterProvider).query;
    _searchController = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final IdeaVaultFilter filter = ref.watch(ideaVaultFilterProvider);
    final notifier = ref.read(ideaVaultFilterProvider.notifier);
    final List<ShotSpec> shots = ref.watch(filteredVaultShotsProvider);
    final int totalCount = ref.watch(allShotsProvider).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
          child: TextField(
            controller: _searchController,
            onChanged: notifier.setQuery,
            style: CinemaTypography.monoSpec.copyWith(fontSize: 12),
            decoration: InputDecoration(
              hintText: 'SEARCH SHOTS, ANGLES, LENSES...',
              hintStyle: CinemaTypography.monoChip.copyWith(
                color: CinemaColors.dimTitanium,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 12, right: 8),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CustomPaint(painter: _ReticleSearchPainter()),
                ),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              suffixIcon: filter.query.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        CinemaHaptics.tick();
                        _searchController.clear();
                        notifier.setQuery('');
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Center(
                          widthFactor: 1.0,
                          child: Text(
                            'CLEAR',
                            style: CinemaTypography.monoCode.copyWith(
                              color: CinemaColors.cinemaAmber,
                            ),
                          ),
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: CinemaSpacing.sm),

        // Movement filter row
        _FilterChipRow(
          axisLabel: 'MOVE',
          children: MovementType.values
              .map(
                (movement) => _VaultChip(
                  label: movement.shortTag,
                  isSelected: filter.movement == movement,
                  onTap: () {
                    CinemaHaptics.tick();
                    notifier.toggleMovement(movement);
                  },
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: 6),

        // Angle filter row
        _FilterChipRow(
          axisLabel: 'ANGLE',
          children: AngleCategory.values
              .map(
                (angle) => _VaultChip(
                  label: angle.label.toUpperCase(),
                  isSelected: filter.angle == angle,
                  onTap: () {
                    CinemaHaptics.tick();
                    notifier.toggleAngle(angle);
                  },
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: 6),

        // Lighting filter row
        _FilterChipRow(
          axisLabel: 'LIGHT',
          children: LightingCondition.values
              .map(
                (lighting) => _VaultChip(
                  label: lighting.label.toUpperCase(),
                  isSelected: filter.lighting == lighting,
                  onTap: () {
                    CinemaHaptics.tick();
                    notifier.toggleLighting(lighting);
                  },
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: CinemaSpacing.md),

        // Vault telemetry status bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
          child: Row(
            children: [
              Text(
                'VAULT // ${shots.length.toString().padLeft(2, '0')} OF $totalCount SHOTS',
                style: CinemaTypography.monoChip.copyWith(
                  color: CinemaColors.mutedTitanium,
                ),
              ),
              const Spacer(),
              if (filter.hasActiveFilters) ...[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    CinemaHaptics.tick();
                    _searchController.clear();
                    notifier.reset();
                  },
                  child: Text(
                    'RESET',
                    style: CinemaTypography.monoChip.copyWith(
                      color: CinemaColors.cinemaAmber,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              CinemaTactilePressable(
                onTap: widget.onRollDice,
                haptic: CinemaHaptics.actionCue,
                child: const CinemaSpecPill(
                  label: 'ROLL DICE',
                  isActive: true,
                  showDot: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CinemaSpacing.sm),

        // Filtered shot list or empty state
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
          child: shots.isEmpty
              ? HairlineContainer(
                  padding: const EdgeInsets.all(CinemaSpacing.xl),
                  child: Column(
                    children: [
                      Text(
                        'NO MATCHING SHOTS',
                        style: CinemaTypography.monoSpec.copyWith(
                          color: CinemaColors.crispOffWhite,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Relax one of the MOVE, ANGLE, or LIGHT filters to surface setups.',
                        style: CinemaTypography.bodySecondary,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: CinemaSpacing.md),
                      CinemaTactilePressable(
                        onTap: () {
                          _searchController.clear();
                          notifier.reset();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: CinemaColors.subtleGraphite,
                            borderRadius: CinemaSpacing.radius4,
                            border: Border.all(
                              color: CinemaColors.cinemaAmber,
                              width: CinemaSpacing.hairline,
                            ),
                          ),
                          child: Text(
                            'CLEAR ALL FILTERS',
                            style: CinemaTypography.monoChip.copyWith(
                              color: CinemaColors.crispOffWhite,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (int i = 0; i < shots.length; i++) ...[
                      _VaultShotCard(
                        shot: shots[i],
                        onTap: () => widget.onSelectShot(
                          shots[i],
                          'hero-shot-${shots[i].id}',
                        ),
                      ),
                      if (i < shots.length - 1) const SizedBox(height: 8),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow({
    required this.axisLabel,
    required this.children,
  });

  final String axisLabel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          SizedBox(
            width: 58,
            child: Padding(
              padding: const EdgeInsets.only(left: CinemaSpacing.md),
              child: Text(
                axisLabel,
                style: CinemaTypography.monoCode.copyWith(
                  color: CinemaColors.dimTitanium,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: CinemaSpacing.md),
              physics: const BouncingScrollPhysics(),
              itemCount: children.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (_, index) => children[index],
            ),
          ),
        ],
      ),
    );
  }
}

class _VaultChip extends StatelessWidget {
  const _VaultChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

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
        padding: const EdgeInsets.symmetric(horizontal: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? CinemaColors.cinemaAmberSubtle
              : CinemaColors.matteCharcoal,
          borderRadius: CinemaSpacing.radius4,
          border: Border.all(
            color: isSelected
                ? CinemaColors.cinemaAmber
                : CinemaColors.hairlineBorder,
            width: CinemaSpacing.hairline,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.monoCode.copyWith(
            color: isSelected
                ? CinemaColors.crispOffWhite
                : CinemaColors.mutedTitanium,
          ),
        ),
      ),
    );
  }
}

class _VaultShotCard extends StatelessWidget {
  const _VaultShotCard({
    required this.shot,
    required this.onTap,
  });

  final ShotSpec shot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorMoodPreset mood = CinemaLibrary.moodById(shot.recommendedMoodId);
    final String heroTag = 'hero-shot-${shot.id}';

    return CinemaTactilePressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CinemaColors.matteCharcoal,
          borderRadius: CinemaSpacing.radius6,
          border: Border.all(
            color: CinemaColors.hairlineBorder,
            width: CinemaSpacing.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            shot.movementType.shortTag,
                            style: CinemaTypography.monoCode.copyWith(
                              color: CinemaColors.cinemaAmber,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            shot.occasion.code,
                            style: CinemaTypography.monoCode,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Hero(
                        tag: heroTag,
                        child: Material(
                          type: MaterialType.transparency,
                          child: Text(
                            shot.title,
                            style: CinemaTypography.cardTitle.copyWith(fontSize: 15.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        shot.logline,
                        style: CinemaTypography.bodySecondary.copyWith(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 68,
                  height: 56,
                  child: TrajectoryWireframePreview(
                    movementType: shot.movementType,
                    shot: shot,
                    animate: false,
                    isCompact: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: CinemaSpacing.hairline,
              color: CinemaColors.blueprintAxis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        shot.formattedDuration,
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.crispOffWhite,
                        ),
                      ),
                      Text(
                        shot.focalHint.specLabel,
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.mutedTitanium,
                        ),
                      ),
                      Text(
                        shot.aspectRatio.label,
                        style: CinemaTypography.monoCode.copyWith(
                          color: CinemaColors.mutedTitanium,
                        ),
                      ),
                      Text(
                        shot.lightingCondition.label.toUpperCase(),
                        style: CinemaTypography.monoCode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                MoodSwatchStrip(
                  mood: mood,
                  showCode: false,
                  swatchWidth: 6,
                  swatchHeight: 8,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReticleSearchPainter extends CustomPainter {
  const _ReticleSearchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = CinemaColors.mutedTitanium
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final Offset center = Offset(size.width * 0.44, size.height * 0.44);
    canvas.drawCircle(center, 5.2, paint);
    canvas.drawLine(
      Offset(center.dx + 3.8, center.dy + 3.8),
      Offset(size.width * 0.88, size.height * 0.88),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
