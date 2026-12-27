import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/real_video_preview.dart';

/// Visual-first **Cinema Feed** — full-bleed animated cinema footage hero,
/// effortless pill occasion filters, and a clean 2-column poster gallery.
/// Zero developer boxes, zero wireframes, zero walls of text.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  bool _showSearch = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static String _shortOccasionLabel(OccasionCategory occasion) {
    return switch (occasion) {
      OccasionCategory.streetUrbanNight => 'Night',
      OccasionCategory.coffeeFoodAesthetics => 'Coffee',
      OccasionCategory.soloTravelLandscapes => 'Travel',
      OccasionCategory.couplesPortraits => 'Couples',
      OccasionCategory.carBikeRollers => 'Cars',
      OccasionCategory.eventsCelebrations => 'Events',
    };
  }

  void _openTemplate(BuildContext context, CinemaTemplate template, String tag) {
    final String encoded = Uri.encodeComponent(tag);
    context.push('/template/${template.id}?heroTag=$encoded');
  }

  void _openQuickCamera(BuildContext context, WidgetRef ref) {
    final OccasionCategory? occasion = ref.read(selectedOccasionProvider);
    final CinemaTemplate tpl = occasion == null
        ? CinemaLibrary.featuredTemplate
        : CinemaLibrary.templatesByOccasion(occasion).first;
    CinemaHaptics.actionCue();
    context.push('/camera/video/${tpl.shots.first.id}?templateId=${tpl.id}');
  }

  void _openVisualDiceSheet(BuildContext context, WidgetRef ref) {
    final OccasionCategory? occasion = ref.read(selectedOccasionProvider);
    CinemaHaptics.actionCue();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => _VisualShotDiceSheet(
        initialOccasion: occasion,
        onShoot: (shot) {
          Navigator.of(sheetCtx).pop();
          context.push('/shot/${shot.id}');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OccasionCategory? selected = ref.watch(selectedOccasionProvider);
    final List<CinemaTemplate> baseFiltered =
        ref.watch(filteredTemplatesProvider);
    final String q = _query.trim().toLowerCase();
    final List<CinemaTemplate> filtered = q.isEmpty
        ? baseFiltered
        : baseFiltered
            .where(
              (t) => '${t.title} ${t.subtitle} ${t.occasion.label} ${t.signatureMovement.displayName}'
                  .toLowerCase()
                  .contains(q),
            )
            .toList(growable: false);
    final Set<String> completed = ref.watch(completedShotsProvider);

    final CinemaTemplate? hero = filtered.isEmpty
        ? null
        : (selected == null && q.isEmpty
            ? CinemaLibrary.featuredTemplate
            : filtered.first);

    final List<CinemaTemplate> gridItems = (selected == null && q.isEmpty && hero != null)
        ? filtered.where((t) => t.id != hero.id).toList(growable: false)
        : filtered;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Clean minimalist header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                CinemaSpacing.md,
                CinemaSpacing.sm,
                CinemaSpacing.md,
                CinemaSpacing.sm,
              ),
              child: Row(
                children: [
                  Text('CINEGUIDE', style: CinemaTypography.wordmark),
                  const Spacer(),
                  _CircleActionButton(
                    icon: _showSearch ? LucideIcons.x : LucideIcons.search,
                    tooltip: 'Search sequences',
                    onTap: () {
                      CinemaHaptics.tick();
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          _query = '';
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _CircleActionButton(
                    icon: LucideIcons.dices,
                    tooltip: 'Random shot',
                    onTap: () => _openVisualDiceSheet(context, ref),
                  ),
                  const SizedBox(width: 8),
                  _CircleActionButton(
                    icon: LucideIcons.video,
                    tooltip: 'Quick camera',
                    filled: true,
                    onTap: () => _openQuickCamera(context, ref),
                  ),
                ],
              ),
            ),
          ),

          if (_showSearch)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  style: CinemaTypography.bodyPrimary,
                  decoration: InputDecoration(
                    hintText: 'Search 10 cinema sequences...',
                    prefixIcon: const Icon(
                      LucideIcons.search,
                      size: 16,
                      color: CinemaColors.mutedTitanium,
                    ),
                    filled: true,
                    fillColor: CinemaColors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: CinemaSpacing.radiusPill,
                      borderSide: const BorderSide(
                        color: CinemaColors.glassBorder,
                        width: 0.8,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: CinemaSpacing.radiusPill,
                      borderSide: const BorderSide(
                        color: CinemaColors.glassBorder,
                        width: 0.8,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: CinemaSpacing.radiusPill,
                      borderSide: const BorderSide(
                        color: CinemaColors.cinemaAmber,
                        width: 1.0,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),

          // Effortless rounded occasion pills
          SliverToBoxAdapter(
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
                itemCount: CinemaLibrary.occasions.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _FilterPill(
                      label: 'All',
                      isSelected: selected == null,
                      onTap: () {
                        CinemaHaptics.tick();
                        ref.read(selectedOccasionProvider.notifier).clear();
                      },
                    );
                  }
                  final OccasionCategory occasion =
                      CinemaLibrary.occasions[index - 1];
                  return _FilterPill(
                    label: _shortOccasionLabel(occasion),
                    isSelected: selected == occasion,
                    onTap: () {
                      CinemaHaptics.tick();
                      ref.read(selectedOccasionProvider.notifier).select(occasion);
                    },
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: CinemaSpacing.md)),

          // Full-bleed animated footage Hero Card (hidden when searching)
          if (hero != null && q.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
                child: _VisualHeroCard(
                  template: hero,
                  completedCount:
                      hero.shots.where((s) => completed.contains(s.id)).length,
                  onTap: () =>
                      _openTemplate(context, hero, 'hero-featured-${hero.id}'),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: CinemaSpacing.lg)),

          // Quiet section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
              child: Row(
                children: [
                  Text(
                    selected == null ? 'Sequences' : selected.label,
                    style: CinemaTypography.cardTitle.copyWith(fontSize: 18),
                  ),
                  const Spacer(),
                  Text(
                    '${gridItems.length}',
                    style: CinemaTypography.bodySecondary,
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: CinemaSpacing.sm)),

          // 2-column full-bleed real photography poster grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final CinemaTemplate tpl = gridItems[index];
                  final String tag = 'hero-grid-${tpl.id}';
                  final int done =
                      tpl.shots.where((s) => completed.contains(s.id)).length;
                  return _SequencePosterCard(
                    template: tpl,
                    heroTag: tag,
                    doneCount: done,
                    onTap: () => _openTemplate(context, tpl, tag),
                  );
                },
                childCount: gridItems.length,
              ),
            ),
          ),

          // Clear space above floating bottom dock
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.viewPaddingOf(context).bottom + 104,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return CinemaTactilePressable(
      onTap: onTap,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: filled
                ? CinemaColors.crispOffWhite
                : CinemaColors.surfaceElevated,
            shape: BoxShape.circle,
            border: filled
                ? null
                : Border.all(
                    color: CinemaColors.glassBorder,
                    width: 0.9,
                  ),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 17,
            color: filled
                ? CinemaColors.oledBlack
                : CinemaColors.crispOffWhite,
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? CinemaColors.crispOffWhite
              : CinemaColors.surfaceElevated,
          borderRadius: CinemaSpacing.radiusPill,
          border: Border.all(
            color: isSelected
                ? CinemaColors.crispOffWhite
                : CinemaColors.glassBorder,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.bodyPrimary.copyWith(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? CinemaColors.oledBlack
                : CinemaColors.mutedTitanium,
          ),
        ),
      ),
    );
  }
}

class _VisualHeroCard extends StatelessWidget {
  const _VisualHeroCard({
    required this.template,
    required this.completedCount,
    required this.onTap,
  });

  final CinemaTemplate template;
  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String heroTag = 'hero-featured-${template.id}';

    return CinemaTactilePressable(
      onTap: onTap,
      haptic: CinemaHaptics.latch,
      pressedScale: 0.985,
      child: Container(
        height: 332,
        decoration: BoxDecoration(
          borderRadius: CinemaSpacing.radius24,
          border: Border.all(
            color: CinemaColors.glassBorder,
            width: 0.8,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Live looping HD MP4 preview with real clip thumbnail
            RealVideoPreview(
              videoUrl: template.shots.first.previewVideoUrl,
              posterUrl: template.shots.first.thumbnailUrl,
              posterAsset: template.coverAsset,
              movementType: template.signatureMovement,
              showLiveBadge: true,
            ),

            // Smooth atmospheric gradient scrim for effortless legibility
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x22060608),
                    Color(0x10060608),
                    Color(0xCC060608),
                    Color(0xF5060608),
                  ],
                  stops: <double>[0.0, 0.42, 0.78, 1.0],
                ),
              ),
            ),

            // Top floating duration badge
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0x9908080A),
                  borderRadius: CinemaSpacing.radiusPill,
                  border: Border.all(
                    color: CinemaColors.glassBorder,
                    width: 0.75,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: CinemaColors.cinemaAmber,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${template.shotCount} shots · ${template.formattedTotalDuration}',
                      style: CinemaTypography.bodyPrimary.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom editorial title + clean white pill CTA
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: heroTag,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        template.title,
                        style: CinemaTypography.heroTitle.copyWith(
                          fontSize: 27,
                          height: 1.08,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: const BoxDecoration(
                          color: CinemaColors.crispOffWhite,
                          borderRadius: CinemaSpacing.radiusPill,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.play,
                              size: 14,
                              color: CinemaColors.oledBlack,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'Shoot Sequence',
                              style: CinemaTypography.bodyPrimary.copyWith(
                                color: CinemaColors.oledBlack,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (completedCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: CinemaColors.cinemaAmberDim,
                            borderRadius: CinemaSpacing.radiusPill,
                          ),
                          child: Text(
                            '$completedCount/${template.shotCount} done',
                            style: CinemaTypography.bodyPrimary.copyWith(
                              fontSize: 11.5,
                              color: CinemaColors.cinemaAmber,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SequencePosterCard extends StatelessWidget {
  const _SequencePosterCard({
    required this.template,
    required this.heroTag,
    required this.doneCount,
    required this.onTap,
  });

  final CinemaTemplate template;
  final String heroTag;
  final int doneCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CinemaTactilePressable(
      onTap: onTap,
      haptic: CinemaHaptics.latch,
      pressedScale: 0.975,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: CinemaSpacing.radius18,
          border: Border.all(
            color: CinemaColors.glassBorder,
            width: 0.75,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              template.coverAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: CinemaColors.surfaceElevated,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x00000000),
                    Color(0x11060608),
                    Color(0xD8060608),
                  ],
                  stops: <double>[0.0, 0.45, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x99060608),
                  borderRadius: CinemaSpacing.radiusPill,
                ),
                child: Text(
                  template.formattedTotalDuration,
                  style: CinemaTypography.bodyPrimary.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Hero(
                    tag: heroTag,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        template.title,
                        style: CinemaTypography.cardTitle.copyWith(
                          fontSize: 15,
                          height: 1.15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    doneCount > 0
                        ? '$doneCount/${template.shotCount} filmed'
                        : '${template.shotCount} shots · ${template.aspectRatio.label}',
                    style: CinemaTypography.bodySecondary.copyWith(
                      fontSize: 11.5,
                      color: doneCount > 0
                          ? CinemaColors.cinemaAmber
                          : CinemaColors.crispOffWhite.withValues(alpha: 0.72),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisualShotDiceSheet extends StatefulWidget {
  const _VisualShotDiceSheet({
    required this.initialOccasion,
    required this.onShoot,
  });

  final OccasionCategory? initialOccasion;
  final ValueChanged<ShotSpec> onShoot;

  @override
  State<_VisualShotDiceSheet> createState() => _VisualShotDiceSheetState();
}

class _VisualShotDiceSheetState extends State<_VisualShotDiceSheet> {
  late ShotSpec _shot;

  @override
  void initState() {
    super.initState();
    _shot = CinemaLibrary.rollRandomShot(occasion: widget.initialOccasion);
  }

  void _reroll() {
    CinemaHaptics.actionCue();
    setState(() {
      _shot = CinemaLibrary.rollRandomShot(
        occasion: widget.initialOccasion,
        excludeShotId: _shot.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final String cover = CinemaLibrary.coverAssetForShot(_shot);

    return Container(
      margin: EdgeInsets.fromLTRB(12, 0, 12, bottomInset + 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CinemaColors.matteCharcoal,
        borderRadius: CinemaSpacing.radius24,
        border: Border.all(color: CinemaColors.glassBorder, width: 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 220,
            child: RealVideoPreview(
              key: ValueKey<String>(_shot.id),
              videoUrl: _shot.previewVideoUrl,
              posterUrl: _shot.thumbnailUrl,
              posterAsset: cover,
              movementType: _shot.movementType,
              borderRadius: CinemaSpacing.radius18,
              showLiveBadge: true,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _shot.title,
            style: CinemaTypography.screenTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${_shot.movementType.displayName} · ${_shot.formattedDuration} · ${_shot.focalHint.label}',
            style: CinemaTypography.bodySecondary,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CinemaTactilePressable(
                  onTap: _reroll,
                  haptic: CinemaHaptics.actionCue,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CinemaColors.subtleGraphite,
                      borderRadius: CinemaSpacing.radiusPill,
                      border: Border.all(
                        color: CinemaColors.glassBorder,
                        width: 0.9,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.shuffle,
                          size: 16,
                          color: CinemaColors.crispOffWhite,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'Shuffle',
                          style: CinemaTypography.bodyPrimary.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: CinemaTactilePressable(
                  onTap: () => widget.onShoot(_shot),
                  haptic: CinemaHaptics.latch,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: CinemaColors.crispOffWhite,
                      borderRadius: CinemaSpacing.radiusPill,
                    ),
                    child: Text(
                      'Open Shot',
                      style: CinemaTypography.bodyPrimary.copyWith(
                        color: CinemaColors.oledBlack,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
