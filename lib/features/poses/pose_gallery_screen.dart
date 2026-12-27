import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';
import '../../shared/widgets/pose_photo_image.dart';

/// Primary **Photo Pose Guide** home screen — 100% real, visually verified
/// pose photography with zero 3D clutter, quick favorite saving, instant
/// search, category filtering, and one-tap live camera overlay.
class PoseGalleryScreen extends ConsumerStatefulWidget {
  const PoseGalleryScreen({super.key});

  @override
  ConsumerState<PoseGalleryScreen> createState() => _PoseGalleryScreenState();
}

class _PoseGalleryScreenState extends ConsumerState<PoseGalleryScreen> {
  bool _showSearch = false;
  bool _favoritesOnly = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  final math.Random _rng = math.Random();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openPoseCamera(BuildContext context, PhotoPose pose) {
    CinemaHaptics.actionCue();
    context.push('/camera/pose/${pose.id}');
  }

  @override
  Widget build(BuildContext context) {
    final PoseCategory? selected = ref.watch(selectedPoseCategoryProvider);
    final Set<String> favorites = ref.watch(favoritePoseIdsProvider);
    final List<PhotoPose> basePoses = ref.watch(filteredPosesProvider);
    final String q = _query.trim().toLowerCase();

    final List<PhotoPose> poses = basePoses.where((p) {
      if (_favoritesOnly && !favorites.contains(p.id)) return false;
      if (q.isEmpty) return true;
      return '${p.title} ${p.cueHint} ${p.category.label}'
          .toLowerCase()
          .contains(q);
    }).toList(growable: false);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Friendly two-line photo-first header (spacious on 390px phones)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                CinemaSpacing.md,
                CinemaSpacing.sm,
                CinemaSpacing.md,
                CinemaSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Photos',
                          style: CinemaTypography.heroTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: CinemaColors.surfaceElevated,
                          borderRadius: CinemaSpacing.radiusPill,
                          border: Border.all(
                            color: CinemaColors.glassBorder,
                            width: 0.75,
                          ),
                        ),
                        child: Text(
                          '${poses.length}',
                          style: CinemaTypography.bodySecondary.copyWith(
                            fontSize: 11.5,
                            color: CinemaColors.crispOffWhite,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // One-tap Random Pose Shuffle from current filtered list
                      CinemaTactilePressable(
                        onTap: () {
                          final List<PhotoPose> pool = poses.isNotEmpty
                              ? poses
                              : CinemaLibrary.poses;
                          final PhotoPose picked =
                              pool[_rng.nextInt(pool.length)];
                          _openPoseCamera(context, picked);
                        },
                        child: Semantics(
                          button: true,
                          label: 'Random pose',
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: CinemaColors.surfaceElevated,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: CinemaColors.glassBorder,
                                width: 0.8,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              LucideIcons.shuffle,
                              size: 15,
                              color: CinemaColors.crispOffWhite,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Saved Favorites filter toggle
                      CinemaTactilePressable(
                        onTap: () {
                          CinemaHaptics.tick();
                          setState(() => _favoritesOnly = !_favoritesOnly);
                        },
                        child: Semantics(
                          button: true,
                          label: 'Saved poses',
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _favoritesOnly
                                  ? CinemaColors.cinemaAmber
                                  : CinemaColors.surfaceElevated,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _favoritesOnly
                                    ? CinemaColors.cinemaAmber
                                    : CinemaColors.glassBorder,
                                width: 0.8,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              LucideIcons.heart,
                              size: 16,
                              color: _favoritesOnly
                                  ? CinemaColors.oledBlack
                                  : CinemaColors.crispOffWhite,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Instant search toggle
                      CinemaTactilePressable(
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
                        child: Semantics(
                          button: true,
                          label: 'Search poses',
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: CinemaColors.surfaceElevated,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: CinemaColors.glassBorder,
                                width: 0.8,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              _showSearch ? LucideIcons.x : LucideIcons.search,
                              size: 16,
                              color: CinemaColors.crispOffWhite,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tap any pose to match it in your camera',
                          style: CinemaTypography.bodySecondary.copyWith(
                            fontSize: 12.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Quick one-tap Camera CTA
                      CinemaTactilePressable(
                        onTap: () {
                          final PhotoPose target = poses.isNotEmpty
                              ? poses.first
                              : CinemaLibrary.poses.first;
                          _openPoseCamera(context, target);
                        },
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          decoration: const BoxDecoration(
                            color: CinemaColors.crispOffWhite,
                            borderRadius: CinemaSpacing.radiusPill,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.camera,
                                size: 13.5,
                                color: CinemaColors.oledBlack,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Camera',
                                style: CinemaTypography.bodyPrimary.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: CinemaColors.oledBlack,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (_showSearch)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  style: CinemaTypography.bodyPrimary,
                  decoration: InputDecoration(
                    hintText: 'Search ${CinemaLibrary.poses.length} poses...',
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

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Friendly category chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: CinemaSpacing.md),
                itemCount: PoseCategory.values.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _PosePill(
                      label: 'All',
                      isSelected: selected == null,
                      onTap: () {
                        CinemaHaptics.tick();
                        ref.read(selectedPoseCategoryProvider.notifier).clear();
                      },
                    );
                  }
                  final PoseCategory category = PoseCategory.values[index - 1];
                  return _PosePill(
                    label: category.label,
                    isSelected: selected == category,
                    onTap: () {
                      CinemaHaptics.tick();
                      ref
                          .read(selectedPoseCategoryProvider.notifier)
                          .select(category);
                    },
                  );
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: CinemaSpacing.md)),

          if (poses.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 120),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: CinemaColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: CinemaColors.glassBorder,
                          width: 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        _favoritesOnly ? LucideIcons.heart : LucideIcons.search,
                        size: 24,
                        color: CinemaColors.mutedTitanium,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _favoritesOnly ? 'No saved poses yet' : 'No matching poses',
                      style: CinemaTypography.cardTitle,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _favoritesOnly
                          ? 'Tap the heart on any pose to save it here for fast access.'
                          : 'Try a different keyword or category.',
                      style: CinemaTypography.bodySecondary,
                      textAlign: TextAlign.center,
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
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final PhotoPose pose = poses[index];
                    final bool isFav = favorites.contains(pose.id);
                    return _PoseCard(
                      pose: pose,
                      isFavorite: isFav,
                      onToggleFavorite: () {
                        CinemaHaptics.tick();
                        ref
                            .read(favoritePoseIdsProvider.notifier)
                            .toggle(pose.id);
                      },
                      onTap: () => _openPoseCamera(context, pose),
                    );
                  },
                  childCount: poses.length,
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

class _PosePill extends StatelessWidget {
  const _PosePill({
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
        padding: const EdgeInsets.symmetric(horizontal: 15),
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

class _PoseCard extends StatelessWidget {
  const _PoseCard({
    required this.pose,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onTap,
  });

  final PhotoPose pose;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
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
            PosePhotoImage(
              pose: pose,
              cacheWidth: 520,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x28060608),
                    Color(0x00000000),
                    Color(0x14060608),
                    Color(0xE0060608),
                  ],
                  stops: <double>[0.0, 0.25, 0.55, 1.0],
                ),
              ),
            ),
            // Top-left favorite heart button
            Positioned(
              top: 9,
              left: 9,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggleFavorite,
                child: Semantics(
                  button: true,
                  label: 'Favorite ${pose.title}',
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: isFavorite
                          ? CinemaColors.cinemaAmber
                          : const Color(0x99060608),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isFavorite
                            ? CinemaColors.cinemaAmber
                            : CinemaColors.glassBorder,
                        width: 0.75,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.heart,
                      size: 13.5,
                      color: isFavorite
                          ? CinemaColors.oledBlack
                          : CinemaColors.crispOffWhite,
                    ),
                  ),
                ),
              ),
            ),
            // Top-right subtle category badge
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x99060608),
                  borderRadius: CinemaSpacing.radiusPill,
                  border: Border.all(
                    color: CinemaColors.glassBorder,
                    width: 0.65,
                  ),
                ),
                child: Text(
                  pose.category.label,
                  style: CinemaTypography.bodyPrimary.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            // Bottom title + exact pose cue
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pose.title,
                    style: CinemaTypography.cardTitle.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pose.cueHint,
                    style: CinemaTypography.bodySecondary.copyWith(
                      fontSize: 11.2,
                      color: CinemaColors.crispOffWhite.withValues(alpha: 0.80),
                    ),
                    maxLines: 2,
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
