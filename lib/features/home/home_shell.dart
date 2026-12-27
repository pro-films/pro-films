import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/theme.dart';
import '../explore/explore_screen.dart';
import '../poses/pose_gallery_screen.dart';
import '../vault/media_vault_screen.dart';

/// Floating dark frosted tab shell uniting **Photos** (primary first tab),
/// **Videos**, and **Saved**.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _selectTab(int next) {
    if (_index == next) return;
    CinemaHaptics.tick();
    setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final double bottomPad = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: CinemaColors.oledBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          IndexedStack(
            index: _index,
            children: const <Widget>[
              PoseGalleryScreen(),
              ExploreScreen(),
              MediaVaultScreen(),
            ],
          ),

          // Floating dark frosted pill dock
          Positioned(
            left: 28,
            right: 28,
            bottom: bottomPad + 14,
            child: ClipRRect(
              borderRadius: CinemaSpacing.radiusPill,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  height: 60,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xCC121216),
                    borderRadius: CinemaSpacing.radiusPill,
                    border: Border.all(
                      color: CinemaColors.glassBorder,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      _DockItem(
                        icon: LucideIcons.camera,
                        label: 'Photos',
                        isSelected: _index == 0,
                        onTap: () => _selectTab(0),
                      ),
                      _DockItem(
                        icon: LucideIcons.clapperboard,
                        label: 'Videos',
                        isSelected: _index == 1,
                        onTap: () => _selectTab(1),
                      ),
                      _DockItem(
                        icon: LucideIcons.folderOpen,
                        label: 'Saved',
                        isSelected: _index == 2,
                        onTap: () => _selectTab(2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: CinemaMotion.fast,
          curve: CinemaMotion.expoOut,
          decoration: BoxDecoration(
            color: isSelected
                ? CinemaColors.crispOffWhite
                : const Color(0x00000000),
            borderRadius: CinemaSpacing.radiusPill,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? CinemaColors.oledBlack
                    : CinemaColors.mutedTitanium,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: CinemaTypography.bodyPrimary.copyWith(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? CinemaColors.oledBlack
                      : CinemaColors.mutedTitanium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
