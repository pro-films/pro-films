import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/camera_hud/camera_hud_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/shot_brief/shot_brief_screen.dart';
import '../theme/theme.dart';

/// Custom cinematic route transition pairing opacity with a subtle expoOut slide.
CustomTransitionPage<void> buildCinemaTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: CinemaMotion.normal,
    reverseTransitionDuration: CinemaMotion.fast,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, pageChild) {
      final CurvedAnimation curved = CurvedAnimation(
        parent: animation,
        curve: CinemaMotion.expoOut,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.025, 0.0),
            end: Offset.zero,
          ).animate(curved),
          child: pageChild,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) {
          final int initialTab =
              int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
          return buildCinemaTransitionPage(
            key: state.pageKey,
            child: HomeShell(initialIndex: initialTab.clamp(0, 2)),
          );
        },
      ),
      GoRoute(
        path: '/template/:templateId',
        name: 'template_brief',
        pageBuilder: (context, state) {
          final String templateId = state.pathParameters['templateId'] ?? '';
          final String? shotId = state.uri.queryParameters['shotId'];
          final String? heroTag = state.uri.queryParameters['heroTag'];

          return buildCinemaTransitionPage(
            key: state.pageKey,
            child: ShotBriefScreen.forTemplate(
              templateId: templateId,
              initialShotId: shotId,
              heroTag: heroTag,
            ),
          );
        },
      ),
      GoRoute(
        path: '/shot/:shotId',
        name: 'shot_brief',
        pageBuilder: (context, state) {
          final String shotId = state.pathParameters['shotId'] ?? '';
          final String? heroTag = state.uri.queryParameters['heroTag'];

          return buildCinemaTransitionPage(
            key: state.pageKey,
            child: ShotBriefScreen.forStandaloneShot(
              shotId: shotId,
              heroTag: heroTag,
            ),
          );
        },
      ),
      GoRoute(
        path: '/camera/video/:shotId',
        name: 'camera_video',
        pageBuilder: (context, state) {
          final String shotId = state.pathParameters['shotId'] ?? '';
          final String? templateId = state.uri.queryParameters['templateId'];

          return buildCinemaTransitionPage(
            key: state.pageKey,
            child: CameraHudScreen(
              shotId: shotId,
              templateId: templateId,
              initialMode: CameraCaptureMode.video,
            ),
          );
        },
      ),
      GoRoute(
        path: '/camera/pose/:poseId',
        name: 'camera_pose',
        pageBuilder: (context, state) {
          final String poseId = state.pathParameters['poseId'] ?? '';
          final String? style = state.uri.queryParameters['style'];
          final PoseOverlayStyle initialStyle = style == '3d'
              ? PoseOverlayStyle.model3d
              : style == 'both'
                  ? PoseOverlayStyle.both
                  : PoseOverlayStyle.photo;

          return buildCinemaTransitionPage(
            key: state.pageKey,
            child: CameraHudScreen(
              shotId: 'mrp_01',
              initialMode: CameraCaptureMode.pose,
              initialPoseId: poseId,
              initialPoseOverlayStyle: initialStyle,
            ),
          );
        },
      ),
      GoRoute(
        path: '/camera/:shotId',
        name: 'camera_hud',
        pageBuilder: (context, state) {
          final String shotId = state.pathParameters['shotId'] ?? '';
          final String? templateId = state.uri.queryParameters['templateId'];

          return buildCinemaTransitionPage(
            key: state.pageKey,
            child: CameraHudScreen(
              shotId: shotId,
              templateId: templateId,
              initialMode: CameraCaptureMode.video,
            ),
          );
        },
      ),
    ],
  );
});
