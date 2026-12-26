/// A timed choreography beat for the person in front of the lens.
class TimedSubjectCue {
  const TimedSubjectCue({
    required this.timestampSeconds,
    required this.action,
    required this.hudBanner,
    this.triggerHaptic = true,
  });

  final double timestampSeconds;
  final String action;

  /// Short uppercase prompt flashed across the viewfinder HUD when hit.
  final String hudBanner;
  final bool triggerHaptic;

  String get formattedTimestamp => '${timestampSeconds.toStringAsFixed(1).padLeft(4, '0')}s';
}

/// Behind-the-lens physical blocking guide for the camera operator.
class OperatorGuide {
  const OperatorGuide({
    required this.stanceAndGrip,
    required this.startPosition,
    required this.movementPath,
    required this.endFrame,
    required this.quickChecklist,
  });

  final String stanceAndGrip;
  final String startPosition;
  final String movementPath;
  final String endFrame;
  final List<String> quickChecklist;
}

/// In-front-of-the-lens direction with timed cues and a 3-step talent cue card.
class SubjectGuide {
  const SubjectGuide({
    required this.characterBrief,
    required this.timedCues,
    required this.talentCueCardSteps,
  });

  final String characterBrief;
  final List<TimedSubjectCue> timedCues;

  /// Exact three giant high-contrast lines shown on the "Show Talent" flip card.
  final List<String> talentCueCardSteps;
}
