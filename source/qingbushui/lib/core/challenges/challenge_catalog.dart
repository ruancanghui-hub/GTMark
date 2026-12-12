enum ChallengeKind { waterOnly, morningSip, streak, goalDays }

class ChallengeDef {
  const ChallengeDef({
    required this.id,
    required this.kind,
    required this.targetCount,
    required this.titleZh,
    required this.titleEn,
    required this.titleJa,
    required this.rewardCharacterId,
  });

  final String id;
  final ChallengeKind kind;
  final int targetCount;
  final String titleZh;
  final String titleEn;
  final String titleJa;
  final String rewardCharacterId;

  String localizedTitle({required bool isZh, required bool isJa}) {
    if (isZh) return titleZh;
    if (isJa) return titleJa;
    return titleEn;
  }
}

class ChallengeCatalog {
  const ChallengeCatalog._();

  static const all = <ChallengeDef>[
    ChallengeDef(
      id: 'water_only_3',
      kind: ChallengeKind.waterOnly,
      targetCount: 3,
      titleZh: '纯水三日',
      titleEn: 'Water-only 3 days',
      titleJa: 'お水だけ3日',
      rewardCharacterId: 'ripple',
    ),
    ChallengeDef(
      id: 'morning_sip_5',
      kind: ChallengeKind.morningSip,
      targetCount: 5,
      titleZh: '晨间五杯',
      titleEn: 'Morning sip ×5',
      titleJa: '朝のひと口×5',
      rewardCharacterId: 'misty',
    ),
    ChallengeDef(
      id: 'streak_7',
      kind: ChallengeKind.streak,
      targetCount: 7,
      titleZh: '连续达标一周',
      titleEn: '7-day streak',
      titleJa: '7日連続達成',
      rewardCharacterId: 'bubble',
    ),
    ChallengeDef(
      id: 'goal_10',
      kind: ChallengeKind.goalDays,
      targetCount: 10,
      titleZh: '十天达标',
      titleEn: 'Hit goal 10 days',
      titleJa: '目標達成10日',
      rewardCharacterId: 'dew',
    ),
  ];

  static ChallengeDef? byId(String id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }
}
