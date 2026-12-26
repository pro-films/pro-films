import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/models/models.dart';
import 'core/theme/theme.dart';
import 'data/cinema_library.dart';
import 'data/cinema_providers.dart';
import 'shared/widgets/cinema_spec_pill.dart';
import 'shared/widgets/hairline_container.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(CinemaTheme.overlayStyle);
  runApp(
    const ProviderScope(
      child: CineGuideApp(),
    ),
  );
}

class CineGuideApp extends StatelessWidget {
  const CineGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CINEGUIDE',
      debugShowCheckedModeBanner: false,
      theme: CinemaTheme.dark,
      home: const _StepOneTelemetryShell(),
    );
  }
}

/// Step 1 bootable diagnostic deck confirming the Cinema Hardware Minimalism
/// design system, Riverpod 3 providers, LUT matrices, and offline library.
/// Replaced by the full Cinema Deck & GoRouter navigation tree in Steps 2–5.
class _StepOneTelemetryShell extends ConsumerWidget {
  const _StepOneTelemetryShell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(allTemplatesProvider);
    final shots = ref.watch(allShotsProvider);
    final moods = ref.watch(colorMoodsProvider);

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(CinemaSpacing.md),
          children: [
            // Header bar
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
                const SizedBox(width: CinemaSpacing.xs),
                Text('CINEGUIDE', style: CinemaTypography.wordmark),
                const Spacer(),
                const CinemaSpecPill(
                  label: 'STEP 01 / 05',
                  isActive: true,
                  showDot: true,
                ),
              ],
            ),
            const SizedBox(height: CinemaSpacing.lg),
            Text(
              'Foundation & Library Online',
              style: CinemaTypography.heroTitle,
            ),
            const SizedBox(height: CinemaSpacing.xs),
            Text(
              'Design tokens, Dart 3 Bezier kinematics, 6 live LUT matrices, and offline directing guides initialized.',
              style: CinemaTypography.bodySecondary,
            ),
            const SizedBox(height: CinemaSpacing.lg),

            // Telemetry grid
            Row(
              children: [
                Expanded(
                  child: _StatCell(
                    label: 'OCCASIONS',
                    value: CinemaLibrary.occasions.length.toString().padLeft(2, '0'),
                  ),
                ),
                const SizedBox(width: CinemaSpacing.xs),
                Expanded(
                  child: _StatCell(
                    label: 'TEMPLATES',
                    value: templates.length.toString().padLeft(2, '0'),
                  ),
                ),
                const SizedBox(width: CinemaSpacing.xs),
                Expanded(
                  child: _StatCell(
                    label: 'SHOTS',
                    value: shots.length.toString().padLeft(2, '0'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: CinemaSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: _StatCell(
                    label: 'MOVEMENTS',
                    value: CinemaLibrary.movements.length.toString().padLeft(2, '0'),
                  ),
                ),
                const SizedBox(width: CinemaSpacing.xs),
                Expanded(
                  child: _StatCell(
                    label: 'LUT PRESETS',
                    value: moods.length.toString().padLeft(2, '0'),
                  ),
                ),
                const SizedBox(width: CinemaSpacing.xs),
                const Expanded(
                  child: _StatCell(
                    label: 'STATUS',
                    value: 'RDY',
                    highlight: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: CinemaSpacing.xl),
            Text('COLOR MOOD LUT PRESETS', style: CinemaTypography.sectionLabel),
            const SizedBox(height: CinemaSpacing.xs),
            Wrap(
              spacing: CinemaSpacing.xs,
              runSpacing: CinemaSpacing.xs,
              children: moods
                  .map(
                    (mood) => HairlineContainer(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CinemaSpacing.sm,
                        vertical: CinemaSpacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...mood.swatchColors.map(
                            (swatch) => Container(
                              width: 8,
                              height: 14,
                              color: swatch,
                            ),
                          ),
                          const SizedBox(width: CinemaSpacing.xs),
                          Text(
                            '${mood.shortCode} · ${mood.kelvinLabel}',
                            style: CinemaTypography.monoSpec,
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),

            const SizedBox(height: CinemaSpacing.xl),
            Text('CURATED TEMPLATES', style: CinemaTypography.sectionLabel),
            const SizedBox(height: CinemaSpacing.xs),
            ...templates.map(
              (CinemaTemplate tpl) => Padding(
                padding: const EdgeInsets.only(bottom: CinemaSpacing.xs),
                child: HairlineContainer(
                  padding: const EdgeInsets.all(CinemaSpacing.sm),
                  borderColor: tpl.isFeaturedHero
                      ? CinemaColors.cinemaAmber
                      : CinemaColors.hairlineBorder,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tpl.title, style: CinemaTypography.cardTitle),
                            const SizedBox(height: 4),
                            Text(
                              tpl.metadataLine,
                              style: CinemaTypography.monoChip,
                            ),
                          ],
                        ),
                      ),
                      CinemaSpecPill(
                        label: tpl.signatureMovement.shortTag,
                        isActive: tpl.isFeaturedHero,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return HairlineContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: CinemaSpacing.sm,
        vertical: CinemaSpacing.sm,
      ),
      borderColor:
          highlight ? CinemaColors.cinemaAmber : CinemaColors.hairlineBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: CinemaTypography.monoCode),
          const SizedBox(height: 6),
          Text(
            value,
            style: CinemaTypography.monoStatValue.copyWith(
              color: highlight
                  ? CinemaColors.cinemaAmber
                  : CinemaColors.crispOffWhite,
            ),
          ),
        ],
      ),
    );
  }
}
