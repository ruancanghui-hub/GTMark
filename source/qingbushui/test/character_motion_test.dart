import 'package:flutter_test/flutter_test.dart';
import 'package:qingbushui/shared/visuals/character_motion.dart';

void main() {
  final now = DateTime(2026, 3, 12, 12, 0);

  group('CharacterMotionClock.onProgressChanged', () {
    test('starts sip window when progress increases', () {
      final next = const CharacterMotionClock().onProgressChanged(
        previous: 0.2,
        next: 0.45,
        now: now,
      );

      expect(next.sipUntil, now.add(CharacterMotionConfig.sipDuration));
      expect(next.celebrateUntil, isNull);
    });

    test('starts celebrate when crossing goal', () {
      final next = const CharacterMotionClock().onProgressChanged(
        previous: 0.9,
        next: 1.0,
        now: now,
      );

      expect(next.sipUntil, now.add(CharacterMotionConfig.sipDuration));
      expect(
        next.celebrateUntil,
        now.add(CharacterMotionConfig.celebrateDuration),
      );
    });

    test('ignores tiny float noise', () {
      final next = const CharacterMotionClock().onProgressChanged(
        previous: 0.5,
        next: 0.5004,
        now: now,
      );

      expect(next.sipUntil, isNull);
      expect(next.celebrateUntil, isNull);
    });

    test('clears sip and celebrate when progress decreases', () {
      final active = CharacterMotionClock(
        sipUntil: now.add(const Duration(seconds: 1)),
        celebrateUntil: now.add(const Duration(seconds: 2)),
      );

      final next = active.onProgressChanged(
        previous: 1.0,
        next: 0.4,
        now: now,
      );

      expect(next.sipUntil, isNull);
      expect(next.celebrateUntil, isNull);
    });
  });

  group('resolveCharacterMotionPhase', () {
    test('prefers celebrate over sip while celebrate window is live', () {
      final clock = CharacterMotionClock(
        sipUntil: now.add(const Duration(seconds: 1)),
        celebrateUntil: now.add(const Duration(seconds: 2)),
      );

      expect(
        resolveCharacterMotionPhase(
          progress: 1,
          now: now,
          clock: clock,
          reduceMotion: false,
        ),
        CharacterMotionPhase.celebrating,
      );
    });

    test('falls back to sipping after progress bump', () {
      final clock = CharacterMotionClock(
        sipUntil: now.add(const Duration(milliseconds: 500)),
      );

      expect(
        resolveCharacterMotionPhase(
          progress: 0.4,
          now: now,
          clock: clock,
          reduceMotion: false,
        ),
        CharacterMotionPhase.sipping,
      );
    });

    test('maps steady bands without transient windows', () {
      expect(
        resolveCharacterMotionPhase(
          progress: 0,
          now: now,
          clock: const CharacterMotionClock(),
          reduceMotion: false,
        ),
        CharacterMotionPhase.idle,
      );
      expect(
        resolveCharacterMotionPhase(
          progress: 0.55,
          now: now,
          clock: const CharacterMotionClock(),
          reduceMotion: false,
        ),
        CharacterMotionPhase.filling,
      );
      expect(
        resolveCharacterMotionPhase(
          progress: 1,
          now: now,
          clock: const CharacterMotionClock(),
          reduceMotion: false,
        ),
        CharacterMotionPhase.full,
      );
    });

    test('reduce motion collapses to static bands', () {
      final clock = CharacterMotionClock(
        sipUntil: now.add(const Duration(seconds: 1)),
        celebrateUntil: now.add(const Duration(seconds: 2)),
      );

      expect(
        resolveCharacterMotionPhase(
          progress: 1,
          now: now,
          clock: clock,
          reduceMotion: true,
        ),
        CharacterMotionPhase.full,
      );
      expect(
        waveAmplitudeFor(CharacterMotionPhase.celebrating, reduceMotion: true),
        0,
      );
    });
  });

  group('motion presentation helpers', () {
    test('boosts wave and bounce for sip/celebrate', () {
      expect(
        waveAmplitudeFor(CharacterMotionPhase.sipping, reduceMotion: false),
        greaterThan(
          waveAmplitudeFor(CharacterMotionPhase.filling, reduceMotion: false),
        ),
      );
      expect(
        bounceScaleFor(CharacterMotionPhase.celebrating),
        greaterThan(bounceScaleFor(CharacterMotionPhase.idle)),
      );
    });
  });
}
