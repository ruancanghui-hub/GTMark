enum InsightSection { waterDrinking, beautySkincare, selfCare }

enum InsightArticle {
  avoidMistakes,
  bestTimes,
  replaceBeverages,
  skinBenefits,
  wrinkleSchedule,
  glowingSkin,
  sleepHydration,
  alcoholBalance,
  dailyRitual,
}

class InsightContent {
  const InsightContent({
    required this.summary,
    required this.takeaways,
    required this.sections,
    required this.sourceNote,
  });

  final String summary;
  final List<String> takeaways;
  final List<InsightContentSection> sections;
  final String sourceNote;
}

class InsightContentSection {
  const InsightContentSection({required this.title, required this.body});

  final String title;
  final String body;
}
