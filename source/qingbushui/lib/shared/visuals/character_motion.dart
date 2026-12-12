/// Programmatic character fill state machine (P1).
///
/// Today paints with CustomPaint; when a `.riv` / Lottie asset ships, bind the
/// same [CharacterMotionPhase] to that backend without changing callers.
library;

enum CharacterMotionPhase {
  idle,
  filling,
  sipping,
  full,
  celebrating,
}

abstract final class CharacterMotionConfig {
  static const sipDuration = Duration(milliseconds: 700);
  static const celebrateDuration = Duration(milliseconds: 1600);
  static const fillTween = Duration(milliseconds: 900);
  static const wavePeriod = Duration(milliseconds: 2200);
  static const progressEpsilon = 0.001;
}

/// Transient sip / celebrate windows keyed off progress deltas.
class CharacterMotionClock {
  const CharacterMotionClock({this.sipUntil, this.celebrateUntil});

  final DateTime? sipUntil;
  final DateTime? celebrateUntil;

  CharacterMotionClock onProgressChanged({
    required double previous,
    required double next,
    required DateTime now,
  }) {
    final prev = previous.clamp(0.0, 1.0);
    final curr = next.clamp(0.0, 1.0);
    var sip = sipUntil;
    var celebrate = celebrateUntil;

    if (curr + CharacterMotionConfig.progressEpsilon < prev) {
      // Intake deleted/edited downward — drop transient feedback for the old level.
      return const CharacterMotionClock();
    }

    if (curr > prev + CharacterMotionConfig.progressEpsilon) {
      sip = now.add(CharacterMotionConfig.sipDuration);
    }
    if (prev < 1.0 && curr >= 1.0) {
      celebrate = now.add(CharacterMotionConfig.celebrateDuration);
    } else if (curr < 1.0) {
      celebrate = null;
    }

    return CharacterMotionClock(sipUntil: sip, celebrateUntil: celebrate);
  }

  /// Earliest pending timer end, if any, for scheduling a rebuild.
  DateTime? get nextDeadline {
    final candidates = <DateTime>[
      if (sipUntil != null) sipUntil!,
      if (celebrateUntil != null) celebrateUntil!,
    ];
    if (candidates.isEmpty) return null;
    return candidates.reduce((a, b) => a.isBefore(b) ? a : b);
  }
}

CharacterMotionPhase resolveCharacterMotionPhase({
  required double progress,
  required DateTime now,
  required CharacterMotionClock clock,
  required bool reduceMotion,
}) {
  final clipped = progress.clamp(0.0, 1.0);

  if (reduceMotion) {
    if (clipped >= 1.0) return CharacterMotionPhase.full;
    if (clipped > 0) return CharacterMotionPhase.filling;
    return CharacterMotionPhase.idle;
  }

  final celebrateUntil = clock.celebrateUntil;
  if (celebrateUntil != null && now.isBefore(celebrateUntil)) {
    return CharacterMotionPhase.celebrating;
  }

  final sipUntil = clock.sipUntil;
  if (sipUntil != null && now.isBefore(sipUntil)) {
    return CharacterMotionPhase.sipping;
  }

  if (clipped >= 1.0) return CharacterMotionPhase.full;
  if (clipped > 0) return CharacterMotionPhase.filling;
  return CharacterMotionPhase.idle;
}

double waveAmplitudeFor(
  CharacterMotionPhase phase, {
  required bool reduceMotion,
}) {
  if (reduceMotion) return 0;
  return switch (phase) {
    CharacterMotionPhase.idle => 1.5,
    CharacterMotionPhase.filling => 3.5,
    CharacterMotionPhase.sipping => 7.0,
    CharacterMotionPhase.full => 4.0,
    CharacterMotionPhase.celebrating => 9.0,
  };
}

double bounceScaleFor(CharacterMotionPhase phase) {
  return switch (phase) {
    CharacterMotionPhase.sipping => 1.04,
    CharacterMotionPhase.celebrating => 1.08,
    _ => 1.0,
  };
}
