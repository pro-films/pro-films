import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/cinema_segmented_control.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import 'widgets/featured_hero_card.dart';
import 'widgets/idea_vault_view.dart';
import 'widgets/occasion_filter_bar.dart';
import 'widgets/shot_dice_sheet.dart';
import 'widgets/template_bento_grid.dart';

enum _CinemaDeckTab { sequences, ideaVault }

/// Screen 1 — **Cinema Deck (Home / Template Explorer)**.
/// Features a minimalist OLED hardware header, occasion filter strip,
/// live-animated wireframe Hero Card, asymmetric Bento template grid,
/// searchable/filterable 42-shot Idea Vault, and tactical Shot Idea Dice.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  _CinemaDeckTab _activeTab = _CinemaDeckTab.sequences;

  void _openTemplate(CinemaTemplate template, String heroTag) {
    final String encodedTag = Uri.encodeComponent(heroTag);
    context.push('/template/${template.id}?heroTag=$encodedTag');
  }

  void _openStandaloneShot(ShotSpec shot, String heroTag) {
    final String encodedTag = Uri.encodeComponent(heroTag);
    context.push('/shot/${shot.id}?heroTag=$encodedTag');
  }

  void _launchDice() {
    showShotDiceSheet(
      context,
      ref: ref,
      onOpenShot: (shot) => _openStandaloneShot(shot, 'hero-dice-${shot.id}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OccasionCategory? selectedOccasion =
        ref.watch(selectedOccasionProvider);
    final List<CinemaTemplate> filteredTemplates =
        ref.watch(filteredTemplatesProvider);
    final Set<String> completedShots = ref.watch(completedShotsProvider);
    final int allTemplatesCount = ref.watch(allTemplatesProvider).length;
    final int allShotsCount = ref.watch(allShotsProvider).length;

    // Resolve hero card: featured hero when unfiltered, otherwise lead match.
    final CinemaTemplate heroTemplate = selectedOccasion == null
        ? CinemaLibrary.featuredTemplate
        : (filteredTemplates.isNotEmpty
            ? filteredTemplates.first
            : CinemaLibrary.featuredTemplate);

    // Avoid duplicating the featured hero inside the unfiltered Bento grid.
    final List<CinemaTemplate> gridTemplates = selectedOccasion == null
        ? filteredTemplates
            .where((tpl) => tpl.id != heroTemplate.id)
            .toList(growable: false)
        : filteredTemplates;

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Minimalist hardware top bar + mode switcher
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CinemaSpacing.md,
                  CinemaSpacing.sm,
                  CinemaSpacing.md,
                  CinemaSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: CinemaColors.cinemaAmber,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CINEGUIDE', style: CinemaTypography.wordmark),
                            const SizedBox(height: 2),
                            Text(
                              '24FPS // DIR.DECK',
                              style: CinemaTypography.monoCode.copyWith(
                                fontSize: 9,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        CinemaTactilePressable(
                          onTap: _launchDice,
                          haptic: CinemaHaptics.actionCue,
                          child: Container(
                            height: 34,
                            padding: const EdgeInsets.symmetric(horizontal: 11),
                            decoration: BoxDecoration(
                              color: CinemaColors.subtleGraphite,
                              borderRadius: CinemaSpacing.radius4,
                              border: Border.all(
                                color: CinemaColors.strongBorder,
                                width: CinemaSpacing.hairline,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CustomPaint(painter: _DiceGlyphPainter()),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'DICE',
                                  style: CinemaTypography.monoChip.copyWith(
                                    color: CinemaColors.crispOffWhite,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: CinemaSpacing.md),
                    CinemaSegmentedControl<_CinemaDeckTab>(
                      selected: _activeTab,
                      onChanged: (tab) => setState(() => _activeTab = tab),
                      segments: [
                        (
                          value: _CinemaDeckTab.sequences,
                          label: 'SEQUENCES',
                          badge: allTemplatesCount.toString().padLeft(2, '0'),
                        ),
                        (
                          value: _CinemaDeckTab.ideaVault,
                          label: 'IDEA VAULT',
                          badge: allShotsCount.toString().padLeft(2, '0'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Animated tab body
            SliverToBoxAdapter(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: CinemaMotion.expoOut,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.015),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _activeTab == _CinemaDeckTab.sequences
                    ? Column(
                        key: const ValueKey<String>('tab-sequences'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 4),
                          const OccasionFilterBar(),
                          const SizedBox(height: CinemaSpacing.md),
                          Padding(
                            padding: CinemaSpacing.screenPadding,
                            child: FeaturedHeroCard(
                              template: heroTemplate,
                              completedShots: completedShots,
                              isFilteredLead: selectedOccasion != null,
                              onTap: () => _openTemplate(
                                heroTemplate,
                                'hero-featured-${heroTemplate.id}',
                              ),
                            ),
                          ),
                          const SizedBox(height: CinemaSpacing.lg),
                          Padding(
                            padding: CinemaSpacing.screenPadding,
                            child: Row(
                              children: [
                                Text(
                                  selectedOccasion == null
                                      ? 'CURATED SEQUENCES'
                                      : '${selectedOccasion.label.toUpperCase()} DECK',
                                  style: CinemaTypography.sectionLabel,
                                ),
                                const Spacer(),
                                Text(
                                  '${gridTemplates.length.toString().padLeft(2, '0')} ITEMS',
                                  style: CinemaTypography.monoCode,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: CinemaSpacing.sm),
                          Padding(
                            padding: CinemaSpacing.screenPadding,
                            child: TemplateBentoGrid(
                              templates: gridTemplates,
                              completedShots: completedShots,
                              onSelectTemplate: _openTemplate,
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        key: const ValueKey<String>('tab-vault'),
                        padding: const EdgeInsets.only(top: 4),
                        child: IdeaVaultView(
                          onSelectShot: _openStandaloneShot,
                          onRollDice: _launchDice,
                        ),
                      ),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.viewPaddingOf(context).bottom + CinemaSpacing.xl,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Crisp geometric 5-pip die glyph (strictly custom vector, zero stock emojis).
class _DiceGlyphPainter extends CustomPainter {
  const _DiceGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint framePaint = Paint()
      ..color = CinemaColors.cinemaAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final Rect rect = Rect.fromLTWH(1, 1, size.width - 2, size.height - 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2.5)),
      framePaint,
    );

    final Paint pipPaint = Paint()
      ..color = CinemaColors.cinemaAmber
      ..style = PaintingStyle.fill;

    const double r = 1.15;
    canvas.drawCircle(Offset(size.width * 0.30, size.height * 0.30), r, pipPaint);
    canvas.drawCircle(Offset(size.width * 0.70, size.height * 0.30), r, pipPaint);
    canvas.drawCircle(Offset(size.width * 0.50, size.height * 0.50), r, pipPaint);
    canvas.drawCircle(Offset(size.width * 0.30, size.height * 0.70), r, pipPaint);
    canvas.drawCircle(Offset(size.width * 0.70, size.height * 0.70), r, pipPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
