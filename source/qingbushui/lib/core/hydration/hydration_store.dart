import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../l10n/app_locale.dart';
import '../challenges/challenge_catalog.dart';
import '../challenges/challenge_progress.dart';
import '../characters/character_catalog.dart';
import '../health/apple_health_sync.dart';
import 'models.dart';
import 'stats_service.dart';

class HydrationStore extends ChangeNotifier {
  HydrationStore();

  static final ValueNotifier<int> themeListenable = ValueNotifier(0);
  static final ValueNotifier<int> localeListenable = ValueNotifier(0);
  static SharedPreferences? _prefs;
  static HydrationStore? _instance;

  final StatsService stats = const StatsService();
  final ChallengeProgress challengeProgress = const ChallengeProgress();
  final _uuid = const Uuid();

  UserProfile? _profile;
  List<IntakeRecord> _records = [];
  int? _lastDrinkVolumeMl;
  VolumeUnit _unit = VolumeUnit.oz;
  ThemeMode _themeMode = ThemeMode.system;
  AppLocale _locale = AppLocale.zh;
  ReminderPrefs _reminders = const ReminderPrefs();
  Set<String> _unlockedCharacterIds = {CharacterCatalog.hero.id};
  List<CustomDrink> _customDrinks = [];
  bool _premiumPreview = false;
  bool _premiumUnlocked = false;
  bool _appleHealthEnabled = false;

  UserProfile? get profile => _profile;
  List<IntakeRecord> get records => List.unmodifiable(_records);
  int? get lastDrinkVolumeMl => _lastDrinkVolumeMl;
  VolumeUnit get unit => _unit;
  ThemeMode get themeMode => _themeMode;
  AppLocale get locale => _locale;
  ReminderPrefs get reminders => _reminders;
  Set<String> get unlockedCharacterIds =>
      Set<String>.unmodifiable(_unlockedCharacterIds);
  List<CustomDrink> get customDrinks => List.unmodifiable(_customDrinks);

  /// Debug/local preview flag (kept for QA without StoreKit).
  bool get premiumPreview => _premiumPreview;

  /// True after a successful lifetime purchase / restore.
  bool get premiumUnlocked => _premiumUnlocked;

  /// Entitlement used by UI gates.
  bool get isPremium => _premiumUnlocked || _premiumPreview;

  /// When true, new intakes are written to Apple Health / Health Connect.
  bool get appleHealthEnabled => _appleHealthEnabled;

  bool isCharacterUnlocked(String id) => _unlockedCharacterIds.contains(id);

  List<ChallengeStatus> challengeStatuses([DateTime? today]) {
    final goal = _profile?.dailyGoalMl ?? 2000;
    return challengeProgress.evaluateAll(
      records: _records,
      dailyGoalMl: goal,
      today: today,
    );
  }

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _instance = HydrationStore();
    await _instance!._load();
  }

  static ThemeMode currentThemeMode() {
    return _instance?._themeMode ?? ThemeMode.system;
  }

  static AppLocale currentLocale() {
    return _instance?._locale ?? AppLocale.zh;
  }

  Future<void> _load() async {
    final p = _prefs!;
    final profileJson = p.getString('profile');
    if (profileJson != null) {
      final map = jsonDecode(profileJson) as Map<String, dynamic>;
      _profile = UserProfile(
        weightKg: (map['weightKg'] as num).toDouble(),
        activityLevel: ActivityLevel.values[map['activityLevel'] as int],
        dailyGoalMl: map['dailyGoalMl'] as int,
        onboardingDone: map['onboardingDone'] as bool,
        gender: Gender.values[map['gender'] as int? ?? 0],
        climate: Climate.values[map['climate'] as int? ?? 1],
      );
    }
    final recordsJson = p.getStringList('records') ?? [];
    _records = recordsJson.map((s) {
      final m = jsonDecode(s) as Map<String, dynamic>;
      return IntakeRecord(
        id: m['id'] as String,
        recordedAt: DateTime.parse(m['recordedAt'] as String),
        drinkType: DrinkType.values[m['drinkType'] as int],
        volumeMl: m['volumeMl'] as int,
        note: m['note'] as String?,
        label: m['label'] as String?,
      );
    }).toList();
    final customJson = p.getStringList('customDrinks') ?? [];
    _customDrinks = customJson
        .map(
          (s) => CustomDrink.fromJson(jsonDecode(s) as Map<String, dynamic>),
        )
        .toList();
    _lastDrinkVolumeMl = p.getInt('lastDrinkVolumeMl');
    _unit = VolumeUnit.values[p.getInt('unit') ?? VolumeUnit.oz.index];
    _themeMode = ThemeMode.values[p.getInt('themeMode') ?? 0];
    _locale = AppLocale.fromCode(p.getString('locale'));
    final reminderJson = p.getString('reminders');
    if (reminderJson != null) {
      final m = jsonDecode(reminderJson) as Map<String, dynamic>;
      _reminders = ReminderPrefs(
        enabled: m['enabled'] as bool? ?? true,
        wakeUp: m['wakeUp'] as bool? ?? true,
        beforeMeal: m['beforeMeal'] as bool? ?? true,
        afterMeal: m['afterMeal'] as bool? ?? true,
        bedtime: m['bedtime'] as bool? ?? true,
        muteAtNight: m['muteAtNight'] as bool? ?? true,
        muteEndHour: m['muteEndHour'] as int? ?? 7,
        muteEndMinute: m['muteEndMinute'] as int? ?? 0,
        wakeUpHour: m['wakeUpHour'] as int? ?? 8,
        wakeUpMinute: m['wakeUpMinute'] as int? ?? 0,
        beforeMealHour: m['beforeMealHour'] as int? ?? 11,
        beforeMealMinute: m['beforeMealMinute'] as int? ?? 30,
        afterMealHour: m['afterMealHour'] as int? ?? 13,
        afterMealMinute: m['afterMealMinute'] as int? ?? 30,
        bedtimeHour: m['bedtimeHour'] as int? ?? 21,
        bedtimeMinute: m['bedtimeMinute'] as int? ?? 30,
      );
    }
    final unlocked = p.getStringList('unlockedCharacters') ?? [];
    _unlockedCharacterIds = {
      CharacterCatalog.hero.id,
      ...unlocked,
    };
    _premiumPreview = p.getBool('premiumPreview') ?? false;
    _premiumUnlocked = p.getBool('premiumUnlocked') ?? false;
    _appleHealthEnabled = p.getBool('appleHealthEnabled') ?? false;
    await _syncChallengeUnlocks(persist: true);
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
    await _prefs!.setString(
      'profile',
      jsonEncode({
        'weightKg': profile.weightKg,
        'activityLevel': profile.activityLevel.index,
        'dailyGoalMl': profile.dailyGoalMl,
        'onboardingDone': profile.onboardingDone,
        'gender': profile.gender.index,
        'climate': profile.climate.index,
      }),
    );
    notifyListeners();
  }

  Future<void> saveReminders(ReminderPrefs prefs) async {
    _reminders = prefs;
    await _prefs!.setString(
      'reminders',
      jsonEncode({
        'enabled': prefs.enabled,
        'wakeUp': prefs.wakeUp,
        'beforeMeal': prefs.beforeMeal,
        'afterMeal': prefs.afterMeal,
        'bedtime': prefs.bedtime,
        'muteAtNight': prefs.muteAtNight,
        'muteEndHour': prefs.muteEndHour,
        'muteEndMinute': prefs.muteEndMinute,
        'wakeUpHour': prefs.wakeUpHour,
        'wakeUpMinute': prefs.wakeUpMinute,
        'beforeMealHour': prefs.beforeMealHour,
        'beforeMealMinute': prefs.beforeMealMinute,
        'afterMealHour': prefs.afterMealHour,
        'afterMealMinute': prefs.afterMealMinute,
        'bedtimeHour': prefs.bedtimeHour,
        'bedtimeMinute': prefs.bedtimeMinute,
      }),
    );
    notifyListeners();
  }

  Future<void> addIntake({
    required DrinkType drinkType,
    required int volumeMl,
    String? note,
    String? label,
    DateTime? at,
  }) async {
    final record = IntakeRecord(
      id: _uuid.v4(),
      recordedAt: at ?? DateTime.now(),
      drinkType: drinkType,
      volumeMl: volumeMl,
      note: note,
      label: label,
    );
    _records = [record, ..._records];
    _lastDrinkVolumeMl = volumeMl;
    await _prefs!.setInt('lastDrinkVolumeMl', volumeMl);
    await _persistRecords();
    await _syncChallengeUnlocks();
    AppleHealthSync.enqueueWrite(record);
    notifyListeners();
  }

  Future<CustomDrink> addCustomDrink({
    required String name,
    required double defaultOz,
    int fillColor = 0xFF26A69A,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Custom drink name cannot be empty');
    }
    final drink = CustomDrink(
      id: _uuid.v4(),
      name: trimmed,
      defaultOz: defaultOz.clamp(1, 32).toDouble(),
      fillColor: fillColor,
    );
    _customDrinks = [drink, ..._customDrinks];
    await _persistCustomDrinks();
    notifyListeners();
    return drink;
  }

  Future<bool> deleteCustomDrink(String id) async {
    final next = _customDrinks.where((d) => d.id != id).toList();
    if (next.length == _customDrinks.length) return false;
    _customDrinks = next;
    await _persistCustomDrinks();
    notifyListeners();
    return true;
  }

  Future<bool> updateIntake(IntakeRecord updated) async {
    final index = _records.indexWhere((record) => record.id == updated.id);
    if (index == -1) return false;

    final nextRecords = [..._records];
    nextRecords[index] = updated;
    nextRecords.sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
    _records = nextRecords;
    await _persistRecords();
    await _syncChallengeUnlocks();
    notifyListeners();
    return true;
  }

  Future<bool> deleteIntake(String id) async {
    final nextRecords = _records.where((record) => record.id != id).toList();
    if (nextRecords.length == _records.length) return false;

    _records = nextRecords;
    await _persistRecords();
    await _syncChallengeUnlocks();
    notifyListeners();
    return true;
  }

  Future<void> addFeedback(String message, {DateTime? at}) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final current = _prefs!.getStringList('feedback') ?? [];
    await _prefs!.setStringList('feedback', [
      jsonEncode({
        'message': trimmed,
        'createdAt': (at ?? DateTime.now()).toIso8601String(),
      }),
      ...current,
    ]);
  }

  Future<void> _persistRecords() async {
    await _prefs!.setStringList(
      'records',
      _records
          .map(
            (r) => jsonEncode({
              'id': r.id,
              'recordedAt': r.recordedAt.toIso8601String(),
              'drinkType': r.drinkType.index,
              'volumeMl': r.volumeMl,
              'note': r.note,
              'label': r.label,
            }),
          )
          .toList(),
    );
  }

  Future<void> _persistCustomDrinks() async {
    await _prefs!.setStringList(
      'customDrinks',
      _customDrinks.map((d) => jsonEncode(d.toJson())).toList(),
    );
  }

  int todayTotal([DateTime? day]) {
    return stats.totalForDay(_records, day ?? DateTime.now());
  }

  Future<void> setUnit(VolumeUnit unit) async {
    _unit = unit;
    await _prefs!.setInt('unit', unit.index);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs!.setInt('themeMode', mode.index);
    themeListenable.value++;
    notifyListeners();
  }

  Future<void> setLocale(AppLocale locale) async {
    _locale = locale;
    await _prefs!.setString('locale', locale.code);
    localeListenable.value++;
    notifyListeners();
  }

  Future<void> setPremiumPreview(bool enabled) async {
    _premiumPreview = enabled;
    await _prefs!.setBool('premiumPreview', enabled);
    notifyListeners();
  }

  Future<void> setPremiumUnlocked(bool enabled) async {
    _premiumUnlocked = enabled;
    await _prefs!.setBool('premiumUnlocked', enabled);
    notifyListeners();
  }

  Future<void> setAppleHealthEnabled(bool enabled) async {
    _appleHealthEnabled = enabled;
    await _prefs!.setBool('appleHealthEnabled', enabled);
    notifyListeners();
  }

  bool hasShownDayRecap(String dayKey) {
    return _prefs!.getBool('day_recap_$dayKey') ?? false;
  }

  Future<void> markDayRecapShown(String dayKey) async {
    await _prefs!.setBool('day_recap_$dayKey', true);
  }

  Future<void> _syncChallengeUnlocks({bool persist = true}) async {
    final statuses = challengeStatuses();
    final next = {..._unlockedCharacterIds, CharacterCatalog.hero.id};
    for (final status in statuses) {
      if (!status.completed) continue;
      final challenge = ChallengeCatalog.byId(status.challengeId);
      if (challenge == null) continue;
      next.add(challenge.rewardCharacterId);
    }
    final changed = next.length != _unlockedCharacterIds.length ||
        !next.containsAll(_unlockedCharacterIds);
    _unlockedCharacterIds = next;
    if (persist && changed) {
      await _prefs!.setStringList(
        'unlockedCharacters',
        _unlockedCharacterIds.toList()..sort(),
      );
    }
  }

  static HydrationStore of() {
    final i = _instance;
    if (i == null) throw StateError('HydrationStore not initialized');
    return i;
  }
}
