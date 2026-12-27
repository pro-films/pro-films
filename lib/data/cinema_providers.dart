import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models/models.dart';
import '../core/services/media_vault_service.dart';
import 'cinema_library.dart';

// ── Static Library Providers ─────────────────────────────────────────────────

final allTemplatesProvider = Provider<List<CinemaTemplate>>(
  (ref) => CinemaLibrary.templates,
);

final featuredTemplateProvider = Provider<CinemaTemplate>(
  (ref) => CinemaLibrary.featuredTemplate,
);

final allShotsProvider = Provider<List<ShotSpec>>(
  (ref) => CinemaLibrary.allShots,
);

final colorMoodsProvider = Provider<List<ColorMoodPreset>>(
  (ref) => CinemaLibrary.colorMoods,
);

// ── Explore Occasion Filter (Riverpod 3 Notifier API) ────────────────────────

class SelectedOccasionNotifier extends Notifier<OccasionCategory?> {
  @override
  OccasionCategory? build() => null;

  void select(OccasionCategory? occasion) {
    state = state == occasion ? null : occasion;
  }

  void clear() => state = null;
}

final selectedOccasionProvider =
    NotifierProvider<SelectedOccasionNotifier, OccasionCategory?>(
  SelectedOccasionNotifier.new,
);

final filteredTemplatesProvider = Provider<List<CinemaTemplate>>((ref) {
  final occasion = ref.watch(selectedOccasionProvider);
  return CinemaLibrary.templatesByOccasion(occasion);
});

// ── Idea Vault Filter State ──────────────────────────────────────────────────

class IdeaVaultFilter {
  const IdeaVaultFilter({
    this.movement,
    this.angle,
    this.lighting,
    this.occasion,
    this.query = '',
  });

  final MovementType? movement;
  final AngleCategory? angle;
  final LightingCondition? lighting;
  final OccasionCategory? occasion;
  final String query;

  bool get hasActiveFilters =>
      movement != null ||
      angle != null ||
      lighting != null ||
      occasion != null ||
      query.trim().isNotEmpty;

  IdeaVaultFilter copyWith({
    MovementType? Function()? movement,
    AngleCategory? Function()? angle,
    LightingCondition? Function()? lighting,
    OccasionCategory? Function()? occasion,
    String? query,
  }) {
    return IdeaVaultFilter(
      movement: movement != null ? movement() : this.movement,
      angle: angle != null ? angle() : this.angle,
      lighting: lighting != null ? lighting() : this.lighting,
      occasion: occasion != null ? occasion() : this.occasion,
      query: query ?? this.query,
    );
  }
}

class IdeaVaultFilterNotifier extends Notifier<IdeaVaultFilter> {
  @override
  IdeaVaultFilter build() => const IdeaVaultFilter();

  void toggleMovement(MovementType value) {
    state = state.copyWith(
      movement: () => state.movement == value ? null : value,
    );
  }

  void toggleAngle(AngleCategory value) {
    state = state.copyWith(
      angle: () => state.angle == value ? null : value,
    );
  }

  void toggleLighting(LightingCondition value) {
    state = state.copyWith(
      lighting: () => state.lighting == value ? null : value,
    );
  }

  void toggleOccasion(OccasionCategory value) {
    state = state.copyWith(
      occasion: () => state.occasion == value ? null : value,
    );
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void reset() => state = const IdeaVaultFilter();
}

final ideaVaultFilterProvider =
    NotifierProvider<IdeaVaultFilterNotifier, IdeaVaultFilter>(
  IdeaVaultFilterNotifier.new,
);

final filteredVaultShotsProvider = Provider<List<ShotSpec>>((ref) {
  final filter = ref.watch(ideaVaultFilterProvider);
  return CinemaLibrary.filterShots(
    movement: filter.movement,
    angle: filter.angle,
    lighting: filter.lighting,
    occasion: filter.occasion,
    query: filter.query,
  );
});

// ── Completed Shots Tracking ─────────────────────────────────────────────────

class CompletedShotsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String shotId) {
    final next = Set<String>.from(state);
    if (!next.add(shotId)) {
      next.remove(shotId);
    }
    state = Set<String>.unmodifiable(next);
  }

  void markComplete(String shotId) {
    if (state.contains(shotId)) return;
    state = Set<String>.unmodifiable(<String>{...state, shotId});
  }

  void clearAll() => state = <String>{};
}

final completedShotsProvider =
    NotifierProvider<CompletedShotsNotifier, Set<String>>(
  CompletedShotsNotifier.new,
);

// ── Active Live Color Mood / LUT Preset ──────────────────────────────────────

class ActiveMoodNotifier extends Notifier<ColorMoodPreset> {
  @override
  ColorMoodPreset build() => CinemaLibrary.colorMoods.first;

  void selectById(String id) {
    state = CinemaLibrary.moodById(id);
  }

  void select(ColorMoodPreset preset) {
    state = preset;
  }
}

final activeMoodProvider =
    NotifierProvider<ActiveMoodNotifier, ColorMoodPreset>(
  ActiveMoodNotifier.new,
);

// ── Photo Pose Studio Filter ─────────────────────────────────────────────────

class SelectedPoseCategoryNotifier extends Notifier<PoseCategory?> {
  @override
  PoseCategory? build() => null;

  void select(PoseCategory? category) {
    state = state == category ? null : category;
  }

  void clear() => state = null;
}

final selectedPoseCategoryProvider =
    NotifierProvider<SelectedPoseCategoryNotifier, PoseCategory?>(
  SelectedPoseCategoryNotifier.new,
);

final filteredPosesProvider = Provider<List<PhotoPose>>((ref) {
  final category = ref.watch(selectedPoseCategoryProvider);
  return CinemaLibrary.posesByCategory(category);
});

// ── Saved / Favorite Photo Poses ─────────────────────────────────────────────

class FavoritePosesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String poseId) {
    final next = Set<String>.from(state);
    if (!next.add(poseId)) {
      next.remove(poseId);
    }
    state = Set<String>.unmodifiable(next);
  }
}

final favoritePoseIdsProvider =
    NotifierProvider<FavoritePosesNotifier, Set<String>>(
  FavoritePosesNotifier.new,
);

// ── Phone Media Vault (CINEGUIDE Folder / Album) ─────────────────────────────

final mediaVaultServiceProvider = Provider<MediaVaultService>(
  (ref) => const MediaVaultService(),
);

class CapturedMediaNotifier extends Notifier<List<SavedMediaItem>> {
  @override
  List<SavedMediaItem> build() => const <SavedMediaItem>[];

  void addItem(SavedMediaItem item) {
    state = List<SavedMediaItem>.unmodifiable(<SavedMediaItem>[item, ...state]);
  }

  void clear() => state = const <SavedMediaItem>[];
}

final capturedMediaProvider =
    NotifierProvider<CapturedMediaNotifier, List<SavedMediaItem>>(
  CapturedMediaNotifier.new,
);
