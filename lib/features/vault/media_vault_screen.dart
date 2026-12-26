import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/services/media_vault_service.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';

enum _VaultFilter { all, videos, photos }

/// In-app mirror of the phone's **`CINEGUIDE`** album/folder showing every
/// recorded cinema take and captured pose photo saved during your session.
class MediaVaultScreen extends ConsumerStatefulWidget {
  const MediaVaultScreen({super.key});

  @override
  ConsumerState<MediaVaultScreen> createState() => _MediaVaultScreenState();
}

class _MediaVaultScreenState extends ConsumerState<MediaVaultScreen> {
  _VaultFilter _filter = _VaultFilter.all;

  @override
  Widget build(BuildContext context) {
    final List<SavedMediaItem> allItems = ref.watch(capturedMediaProvider);
    final List<SavedMediaItem> items = switch (_filter) {
      _VaultFilter.all => allItems,
      _VaultFilter.videos =>
        allItems.where((i) => i.kind == SavedMediaKind.video).toList(),
      _VaultFilter.photos =>
        allItems.where((i) => i.kind == SavedMediaKind.photo).toList(),
    };

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                CinemaSpacing.md,
                CinemaSpacing.sm,
                CinemaSpacing.md,
                CinemaSpacing.xs,
              ),
              child: Row(
                children: [
                  Text('Vault', style: CinemaTypography.heroTitle),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: CinemaColors.surfaceElevated,
                      borderRadius: CinemaSpacing.radiusPill,
                      border: Border.all(
                        color: CinemaColors.glassBorder,
                        width: 0.75,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.folder,
                          size: 13,
                          color: CinemaColors.cinemaAmber,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Album: ${MediaVaultService.albumName}',
                          style: CinemaTypography.bodySecondary.copyWith(
                            fontSize: 11.5,
                            color: CinemaColors.crispOffWhite,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filter pills
          SliverToBoxAdapter(
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
                children: [
                  _VaultPill(
                    label: 'All (${allItems.length})',
                    selected: _filter == _VaultFilter.all,
                    onTap: () => setState(() => _filter = _VaultFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _VaultPill(
                    label: 'Videos',
                    selected: _filter == _VaultFilter.videos,
                    onTap: () => setState(() => _filter = _VaultFilter.videos),
                  ),
                  const SizedBox(width: 8),
                  _VaultPill(
                    label: 'Photos',
                    selected: _filter == _VaultFilter.photos,
                    onTap: () => setState(() => _filter = _VaultFilter.photos),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: CinemaSpacing.md)),

          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 120),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: CinemaColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: CinemaColors.glassBorder,
                          width: 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.film,
                        size: 26,
                        color: CinemaColors.mutedTitanium,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No takes yet',
                      style: CinemaTypography.cardTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Videos and pose photos save directly to your phone’s CINEGUIDE folder.',
                      style: CinemaTypography.bodySecondary,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    CinemaTactilePressable(
                      onTap: () {
                        final tpl = CinemaLibrary.featuredTemplate;
                        context.push(
                          '/camera/video/${tpl.shots.first.id}?templateId=${tpl.id}',
                        );
                      },
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: const BoxDecoration(
                          color: CinemaColors.crispOffWhite,
                          borderRadius: CinemaSpacing.radiusPill,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.video,
                              size: 16,
                              color: CinemaColors.oledBlack,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Open Camera',
                              style: CinemaTypography.bodyPrimary.copyWith(
                                color: CinemaColors.oledBlack,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _SavedMediaTile(item: items[index]),
                  childCount: items.length,
                ),
              ),
            ),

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

class _VaultPill extends StatelessWidget {
  const _VaultPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        CinemaHaptics.tick();
        onTap();
      },
      child: AnimatedContainer(
        duration: CinemaMotion.fast,
        curve: CinemaMotion.expoOut,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? CinemaColors.crispOffWhite
              : CinemaColors.surfaceElevated,
          borderRadius: CinemaSpacing.radiusPill,
          border: Border.all(
            color: selected
                ? CinemaColors.crispOffWhite
                : CinemaColors.glassBorder,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: CinemaTypography.bodyPrimary.copyWith(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? CinemaColors.oledBlack
                : CinemaColors.mutedTitanium,
          ),
        ),
      ),
    );
  }
}

class _SavedMediaTile extends StatelessWidget {
  const _SavedMediaTile({required this.item});

  final SavedMediaItem item;

  @override
  Widget build(BuildContext context) {
    final Widget thumb = item.hasLocalFile && item.kind == SavedMediaKind.photo
        ? Image.file(
            File(item.filePath),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _fallbackThumb(),
          )
        : _fallbackThumb();

    return Container(
      decoration: BoxDecoration(
        borderRadius: CinemaSpacing.radius18,
        border: Border.all(color: CinemaColors.glassBorder, width: 0.75),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          thumb,
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color(0x00000000),
                  Color(0xD8060608),
                ],
                stops: <double>[0.48, 1.0],
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x99060608),
                borderRadius: CinemaSpacing.radiusPill,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.kind == SavedMediaKind.video
                        ? LucideIcons.video
                        : LucideIcons.image,
                    size: 11,
                    color: CinemaColors.cinemaAmber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    item.durationLabel ?? 'Photo',
                    style: CinemaTypography.bodyPrimary.copyWith(fontSize: 10.5),
                  ),
                ],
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
                Text(
                  item.title,
                  style: CinemaTypography.cardTitle.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.savedToPhoneAlbum
                      ? 'Saved in CINEGUIDE · ${item.formattedTime}'
                      : 'Vault · ${item.formattedTime}',
                  style: CinemaTypography.bodySecondary.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackThumb() {
    if (item.previewAsset != null) {
      return Image.asset(
        item.previewAsset!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const ColoredBox(
          color: CinemaColors.surfaceElevated,
        ),
      );
    }
    return const ColoredBox(color: CinemaColors.surfaceElevated);
  }
}
