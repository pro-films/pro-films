import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/models/models.dart';
import '../../core/theme/theme.dart';
import '../../data/cinema_library.dart';
import '../../data/cinema_providers.dart';
import '../../shared/widgets/character_3d_stage.dart';
import '../../shared/widgets/cinema_tactile_pressable.dart';

/// Visual **Photo Pose Studio** — browse curated real-photo poses and tap any
/// shot to open it softly blurred straight inside the live camera viewfinder.
class PoseGalleryScreen extends ConsumerStatefulWidget {
  const PoseGalleryScreen({super.key});

  @override
  ConsumerState<PoseGalleryScreen> createState() => _PoseGalleryScreenState();
}

class _PoseGalleryScreenState extends ConsumerState<PoseGalleryScreen> {
  bool _showSearch = false;
  bool _show3DModels = false;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openPoseCamera(BuildContext context, PhotoPose pose) {
    CinemaHaptics.actionCue();
    final String styleQuery = _show3DModels ? '?style=3d' : '';
    context.push('/camera/pose/${pose.id}$styleQuery');
  }

  @override
  Widget build(BuildContext context) {
    final PoseCategory? selected = ref.watch(selectedPoseCategoryProvider);
    final List<PhotoPose> basePoses = ref.watch(filteredPosesProvider);
    final String q = _query.trim().toLowerCase();
    final List<PhotoPose> poses = q.isEmpty
        ? basePoses
        : basePoses
            .where(
              (p) => '${p.title} ${p.cueHint} ${p.category.label}'
                  .toLowerCase()
                  .contains(q),
            )
            .toList(growable: false);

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
                  Text('Poses', style: CinemaTypography.heroTitle),
                  const Spacer(),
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
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: CinemaColors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: CinemaColors.glassBorder,
                          width: 0.75,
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
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(3),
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
                        GestureDetector(
                          onTap: () {
                            CinemaHaptics.tick();
                            setState(() => _show3DModels = false);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: !_show3DModels
                                  ? CinemaColors.crispOffWhite
                                  : const Color(0x00000000),
                              borderRadius: CinemaSpacing.radiusPill,
                            ),
                            child: Text(
                              'Photos',
                              style: CinemaTypography.bodyPrimary.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: !_show3DModels
                                    ? CinemaColors.oledBlack
                                    : CinemaColors.mutedTitanium,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            CinemaHaptics.tick();
                            setState(() => _show3DModels = true);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _show3DModels
                                  ? CinemaColors.cinemaAmber
                                  : const Color(0x00000000),
                              borderRadius: CinemaSpacing.radiusPill,
                            ),
                            child: Text(
                              '3D',
                              style: CinemaTypography.bodyPrimary.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _show3DModels
                                    ? CinemaColors.oledBlack
                                    : CinemaColors.mutedTitanium,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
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
                    child: Text(
                      '${poses.length}',
                      style: CinemaTypography.bodySecondary.copyWith(
                        fontSize: 11.5,
                        color: CinemaColors.crispOffWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

          // Category pills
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

          // Clean 2-column full-bleed pose cards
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
                  return _PoseCard(
                    pose: pose,
                    show3DModel: _show3DModels,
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
    required this.show3DModel,
    required this.onTap,
  });

  final PhotoPose pose;
  final bool show3DModel;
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
            if (show3DModel)
              Pose3DCardPreview(pose: pose)
            else
              Image.asset(
                pose.imageAsset,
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
                    Color(0x14060608),
                    Color(0xD8060608),
                  ],
                  stops: <double>[0.0, 0.50, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0x99060608),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: CinemaColors.glassBorder,
                    width: 0.75,
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.camera,
                  size: 14,
                  color: CinemaColors.crispOffWhite,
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
                    pose.title,
                    style: CinemaTypography.cardTitle.copyWith(fontSize: 15.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pose.cueHint,
                    style: CinemaTypography.bodySecondary.copyWith(
                      fontSize: 11.5,
                      color: CinemaColors.crispOffWhite.withValues(alpha: 0.78),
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
