/// Own water-element character IP (not Waterllama assets).
class CharacterDef {
  const CharacterDef({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.unlockChallengeId,
    this.isHero = false,
  });

  final String id;
  final String nameZh;
  final String nameEn;
  final String? unlockChallengeId;
  final bool isHero;
}

class CharacterCatalog {
  const CharacterCatalog._();

  static const hero = CharacterDef(
    id: 'drop_qing',
    nameZh: '清清',
    nameEn: 'Qingqing',
    unlockChallengeId: null,
    isHero: true,
  );

  static const all = <CharacterDef>[
    hero,
    CharacterDef(
      id: 'ripple',
      nameZh: '涟涟',
      nameEn: 'Ripple',
      unlockChallengeId: 'water_only_3',
    ),
    CharacterDef(
      id: 'misty',
      nameZh: '雾雾',
      nameEn: 'Misty',
      unlockChallengeId: 'morning_sip_5',
    ),
    CharacterDef(
      id: 'bubble',
      nameZh: '泡泡',
      nameEn: 'Bubble',
      unlockChallengeId: 'streak_7',
    ),
    CharacterDef(
      id: 'dew',
      nameZh: '露露',
      nameEn: 'Dew',
      unlockChallengeId: 'goal_10',
    ),
  ];

  static CharacterDef byId(String id) {
    return all.firstWhere((c) => c.id == id, orElse: () => hero);
  }
}
