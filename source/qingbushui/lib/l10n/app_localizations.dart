import 'package:flutter/material.dart';

import '../core/hydration/models.dart';
import 'app_locale.dart';
import 'insight_articles.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final AppLocale locale;

  bool get isZh => locale == AppLocale.zh;

  static const supportedLocales = [Locale('zh'), Locale('en')];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(AppLocale.en);
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // App
  String get appTitle => isZh ? '轻补水' : 'Qing Water';
  String get appTagline => isZh ? '温柔补水' : 'Hydrate gently';
  String get splashLoading => isZh ? '加载中…' : 'Loading…';

  // Bottom nav
  String get navToday => isZh ? '今日' : 'Today';
  String get navHistory => isZh ? '历史' : 'History';
  String get navProgress => isZh ? '进度' : 'Progress';
  String get navAdd => isZh ? '添加' : 'Add';
  String get navInsights => isZh ? '资讯' : 'Insights';
  String get navMe => isZh ? '我的' : 'Me';
  String get tipsTitle => isZh ? '小知识' : 'Tips';
  String get challengesTitle => isZh ? '挑战' : 'Challenges';
  String get challengesHint => isZh
      ? '完成挑战可解锁新的水元素伙伴。'
      : 'Finish challenges to unlock water-element friends.';
  String challengeReward(String name) =>
      isZh ? '奖励角色：$name' : 'Unlocks: $name';
  String challengeProgress(int current, int target) =>
      isZh ? '$current/$target' : '$current/$target';
  String get collectionTitle => isZh ? '角色图鉴' : 'Collection';
  String get heroCharacterName => isZh ? '清清' : 'Qingqing';
  String get locked => isZh ? '未解锁' : 'Locked';
  String get unlocked => isZh ? '已解锁' : 'Unlocked';
  String get streakLabel => isZh ? '连续达标' : 'Streak';
  String streakDays(int days) => isZh ? '$days 天' : '$days days';
  String get dayRecapTitle => isZh ? '今日回顾' : 'Day recap';
  String dayRecapBody(int percent) => isZh
      ? '你已经完成今日目标的 $percent%。继续给清清补水吧！'
      : 'You are at $percent% of today’s goal. Keep filling Qingqing!';
  String dayRecapVolume(String volume) =>
      isZh ? '今日饮水 $volume' : 'Today’s intake $volume';
  String dayRecapStreak(int days) =>
      isZh ? '连续达标 $days 天' : '$days-day streak';
  String dayRecapTopDrink(String name) =>
      isZh ? '今日主力：$name' : 'Top drink: $name';
  String get monthRecapTitle => isZh ? '本月概览' : 'Month overview';
  String monthRecapGoalDays(int days) =>
      isZh ? '达标 $days 天' : '$days goal days';
  String monthRecapLoggedDays(int days) =>
      isZh ? '有记录 $days 天' : '$days logged days';
  String monthRecapTotal(String volume) =>
      isZh ? '合计 $volume' : 'Total $volume';
  String monthRecapAverage(String volume) =>
      isZh ? '日均 $volume' : 'Avg $volume';

  // Home
  String get goal => isZh ? '目标' : 'Goal';
  String get reminder => isZh ? '提醒' : 'Reminder';
  String get dailyGoal => isZh ? '每日目标' : 'Daily Goal';
  String get hydrationDashboard => isZh ? '补水看板' : 'Hydration dashboard';
  String get quickAdd => isZh ? '快捷添加' : 'Quick add';
  String get drinkButton => isZh ? '+ 喝水' : '+ Drink';
  String get drinkAction => isZh ? '喝水' : 'DRINK';
  String get confirmDrink => isZh ? '确认喝水' : 'Confirm drink';
  String get todaysDrinks => isZh ? '今日饮水' : "Today's drinks";
  String get noRecords => isZh ? '暂无记录' : 'No records';
  String recentCount(int n) => isZh ? '最近 $n 条' : '$n recent';
  String get emptyTodayHint =>
      isZh ? '点击 + 添加今天第一杯水' : 'Tap + to add your first cup today.';
  String recordLogged(double oz) => isZh
      ? '已记录 ${oz.toStringAsFixed(1)} oz'
      : 'Logged ${oz.toStringAsFixed(1)} oz';
  String recordLoggedVolume(String volume) =>
      isZh ? '已记录 $volume' : 'Logged $volume';
  String outOfGoal(String drank, String goal) =>
      isZh ? '$drank / $goal oz' : '$drank out of ${goal}oz';

  // History
  String get tabDay => isZh ? '日' : 'Day';
  String get tabWeek => isZh ? '周' : 'Week';
  String get tabMonth => isZh ? '月' : 'Month';
  String get dailyAverage => isZh ? '日均' : 'Daily Average';
  String get total => isZh ? '总计' : 'Total';
  String get historyTitle => isZh ? '饮水历史' : 'Hydration history';
  String get noHistoryRecords => isZh ? '暂无历史记录' : 'No history records yet';
  String get editDrink => isZh ? '编辑记录' : 'Edit drink';
  String get delete => isZh ? '删除' : 'Delete';
  String get save => isZh ? '保存' : 'Save';
  String get drinkUpdated => isZh ? '记录已更新' : 'Drink updated';
  String get drinkDeleted => isZh ? '记录已删除' : 'Drink deleted';
  String get recordNotFound => isZh ? '记录不存在' : 'Record not found';
  String get adjustTimeMinus => isZh ? '-15 分钟' : '-15 min';
  String get adjustTimePlus => isZh ? '+15 分钟' : '+15 min';
  String get gotIt => isZh ? '知道了' : 'Got it';
  String get amount => isZh ? '容量' : 'Amount';
  String get time => isZh ? '时间' : 'Time';
  String get noDrinksToday =>
      isZh ? '今天还没有饮水记录。' : 'No drinks logged yet today.';
  String historyTotal(String total) => isZh ? '总计 $total' : 'Total $total';

  // Drink select
  String get addDrink => isZh ? '添加饮品' : 'Add drink';
  String get sectionWater => isZh ? '水' : 'WATER';
  String get sectionOther => isZh ? '其他' : 'OTHER';
  String get tuneAmount => isZh ? '调节容量' : 'Tune amount';
  String get chooseYourSip => isZh ? '选择饮品' : 'Choose your sip';
  String get buildYourCup => isZh ? '打造你的杯子' : 'Build your cup';
  String get pickDrinkHint => isZh
      ? '选择饮品，然后滑动调节精确容量。'
      : 'Pick a drink, then slide to tune the exact amount.';
  String choicesCount(int n) => isZh ? '$n 种选择' : '$n choices';
  String get sectionCustom => isZh ? '自定义' : 'CUSTOM';
  String get createCustomDrink => isZh ? '创建自定义饮品' : 'Create custom drink';
  String get addCustomDrink => isZh ? '自定义饮品' : 'Custom drink';
  String get customDrinkName => isZh ? '名称' : 'Name';
  String get customDrinkNameHint =>
      isZh ? '例如：柠檬气泡水' : 'e.g. Lemon sparkling';
  String get customDrinkNameRequired =>
      isZh ? '请输入饮品名称' : 'Please enter a drink name';
  String get defaultAmount => isZh ? '默认容量' : 'Default amount';
  String get customDrinkColor => isZh ? '颜色' : 'Color';
  String get saveCustomDrink => isZh ? '保存饮品' : 'Save drink';
  String get viewCharts => isZh ? '图表' : 'Charts';
  String get viewCalendar => isZh ? '日历' : 'Calendar';
  String get calendarGoalMet => isZh ? '达标' : 'Goal met';
  String get calendarPartial => isZh ? '有记录' : 'Logged';
  String calendarMonthTitle(DateTime month) {
    if (isZh) return '${month.year}年${month.month}月';
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${names[month.month - 1]} ${month.year}';
  }

  List<String> get calendarWeekdayLabels => isZh
      ? const ['日', '一', '二', '三', '四', '五', '六']
      : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  // Drinks
  String drinkLabel(DrinkType type) {
    switch (type) {
      case DrinkType.water:
        return isZh ? '水' : 'Water';
      case DrinkType.tea:
        return isZh ? '茶' : 'Tea';
      case DrinkType.coffee:
        return isZh ? '咖啡' : 'Coffee';
      case DrinkType.juice:
        return isZh ? '果汁' : 'Juice';
      case DrinkType.custom:
        return isZh ? '自定义' : 'Custom drink';
      case DrinkType.milk:
        return isZh ? '牛奶' : 'Milk';
      case DrinkType.beer:
        return isZh ? '啤酒' : 'Beer';
      case DrinkType.coldDrink:
        return isZh ? '冷饮' : 'Cold drink';
      case DrinkType.orangeJuice:
        return isZh ? '橙汁' : 'Orange juice';
    }
  }

  String drinkPresetLabel(String key) {
    switch (key) {
      case 'smallGlass':
        return isZh ? '小杯' : 'Small Glass';
      case 'standardGlass':
        return isZh ? '标准杯' : 'Standard Glass';
      case 'largeGlass':
        return isZh ? '大杯' : 'Large Glass';
      case 'bottle':
        return isZh ? '水瓶' : 'Bottle';
      case 'sparklingWater':
        return isZh ? '气泡水' : 'Sparkling water';
      case 'tea':
        return drinkLabel(DrinkType.tea);
      case 'herbalTea':
        return isZh ? '花草茶' : 'Herbal tea';
      case 'coffee':
        return drinkLabel(DrinkType.coffee);
      case 'latte':
        return isZh ? '拿铁' : 'Latte';
      case 'milk':
        return drinkLabel(DrinkType.milk);
      case 'yogurtDrink':
        return isZh ? '酸奶饮' : 'Yogurt drink';
      case 'orangeJuice':
        return drinkLabel(DrinkType.orangeJuice);
      case 'appleJuice':
        return isZh ? '苹果汁' : 'Apple juice';
      case 'lemonade':
        return isZh ? '柠檬水' : 'Lemonade';
      case 'beer':
        return drinkLabel(DrinkType.beer);
      case 'coldDrink':
        return drinkLabel(DrinkType.coldDrink);
      case 'smoothie':
        return isZh ? '果昔' : 'Smoothie';
      case 'sportsDrink':
        return isZh ? '运动饮料' : 'Sports drink';
      case 'coconutWater':
        return isZh ? '椰子水' : 'Coconut water';
      case 'soup':
        return isZh ? '汤' : 'Soup';
      default:
        return key;
    }
  }

  // Onboarding
  String get yourDailyGoalIs => isZh ? '你的每日目标是' : 'Your daily goal is';
  String get calculate => isZh ? '计算' : 'Calculate';
  String get startHydrating => isZh ? '开始补水' : 'Start hydrating';
  String get female => isZh ? '女性' : 'Female';
  String get male => isZh ? '男性' : 'Male';
  String get sedentary => isZh ? '久坐' : 'Sedentary';
  String get exercises => isZh ? '运动' : 'Exercises';
  String get athlete => isZh ? '高强度' : 'Athlete';
  String climateLabel(Climate c) {
    switch (c) {
      case Climate.cold:
        return isZh ? '寒冷' : 'Cold';
      case Climate.mild:
        return isZh ? '温和' : 'Mild';
      case Climate.hot:
        return isZh ? '炎热' : 'Hot';
    }
  }

  String genderLabel(Gender g) => g == Gender.female ? female : male;

  String activityLabel(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.low:
        return sedentary;
      case ActivityLevel.medium:
        return exercises;
      case ActivityLevel.high:
        return athlete;
    }
  }

  // Me
  String get me => isZh ? '我的' : 'Me';
  String get feedback => isZh ? '反馈' : 'Feedback';
  String get privacyPolicy => isZh ? '隐私政策' : 'Privacy Policy';
  String get termsOfService => isZh ? '用户协议' : 'Terms of Service';
  String get legalMdLoadError =>
      isZh ? '无法加载文档，请稍后重试。' : 'Could not load document. Please try again.';
  String get lastDrink => isZh ? '上次' : 'Last';
  String get unit => isZh ? '单位' : 'Unit';
  String get personalDetails => isZh ? '个人资料' : 'Personal Details';
  String get recalculateGoal => isZh ? '重新计算目标' : 'Recalculate Goal';
  String get language => isZh ? '语言' : 'Language';
  String get removeAds => isZh ? '去广告' : 'Remove Ads';
  String get removeAdsNote =>
      isZh ? '竞品有，本版跳过' : 'Competitor feature, skipped in this build';
  String get premiumTitle => isZh ? '轻补水高级版' : 'Qing Water Premium';
  String get premiumActive => isZh ? '预览已开启' : 'Preview on';
  String get premiumUnlockedStatus => isZh ? '已解锁' : 'Unlocked';
  String get premiumInactive => isZh ? '一次购买，永久解锁' : 'One-time unlock';
  String get premiumBody => isZh
      ? '一次购买永久解锁：更深回顾、更多角色与更聪明的提醒。也可在调试构建中本地预览。'
      : 'One-time purchase unlocks deeper recaps, more characters, and smarter reminders. Debug builds can still preview locally.';
  String get premiumPerkRecap => isZh ? '完整日终 / 月回顾' : 'Full day & month recaps';
  String get premiumPerkCharacters =>
      isZh ? '更多可解锁角色' : 'More unlockable characters';
  String get premiumPerkReminders =>
      isZh ? '智能提醒节奏' : 'Smarter reminder pacing';
  String get premiumBuyLifetime => isZh ? '购买终身高级版' : 'Buy lifetime Premium';
  String premiumBuyLifetimePrice(String price) =>
      isZh ? '购买终身高级版 · $price' : 'Buy lifetime Premium · $price';
  String get premiumRestore => isZh ? '恢复购买' : 'Restore purchases';
  String get premiumPurchaseSuccess =>
      isZh ? '高级版已解锁' : 'Premium unlocked';
  String get premiumRestoreSuccess =>
      isZh ? '已恢复高级版' : 'Premium restored';
  String get premiumPurchaseCanceled =>
      isZh ? '已取消购买' : 'Purchase canceled';
  String get premiumStoreUnavailable => isZh
      ? '商店暂不可用，请稍后重试或检查商品配置'
      : 'Store unavailable. Try again later or check product setup.';
  String get premiumPurchaseError =>
      isZh ? '购买失败，请稍后重试' : 'Purchase failed. Please try again.';
  String get premiumEnablePreview => isZh ? '开启本地预览' : 'Enable local preview';
  String get premiumDisablePreview => isZh ? '关闭预览' : 'Turn off preview';
  String get sendFeedback => isZh ? '发送反馈' : 'Send feedback';
  String get feedbackHint => isZh ? '告诉我们你的想法…' : 'Tell us what you think…';
  String get feedbackEmpty => isZh ? '请先输入反馈内容' : 'Please enter feedback first';
  String get feedbackSaved => isZh ? '反馈已保存' : 'Feedback saved';
  String get dailyGoalUpdated => isZh ? '每日目标已更新' : 'Daily goal updated';
  String get profileUpdated => isZh ? '资料已更新' : 'Profile updated';
  String get goalRecalculated => isZh ? '目标已重新计算' : 'Goal recalculated';
  String get editDailyGoal => isZh ? '编辑每日目标' : 'Edit daily goal';
  String get editProfile => isZh ? '编辑个人资料' : 'Edit profile';
  String get weight => isZh ? '体重' : 'Weight';
  String get gender => isZh ? '性别' : 'Gender';
  String get activity => isZh ? '活动量' : 'Activity';
  String get climate => isZh ? '气候' : 'Climate';
  String get saveGoal => isZh ? '保存目标' : 'Save goal';
  String get saveProfile => isZh ? '保存资料' : 'Save profile';
  String goalPreview(String volume) => isZh ? '目标 $volume' : 'Goal $volume';
  String weightLbs(int lbs) => isZh ? '$lbs 磅' : '$lbs lbs';

  // Reminders
  String get reminders => isZh ? '提醒' : 'Reminders';
  String get enableReminders => isZh ? '开启提醒' : 'Enable reminders';
  String get wakeUpWater => isZh ? '起床喝水' : 'Wake-up water';
  String get beforeMeals => isZh ? '餐前' : 'Before meals';
  String get afterMeals => isZh ? '餐后' : 'After meals';
  String get bedtime => isZh ? '睡前' : 'Bedtime';
  String get muteAtNight => isZh ? '夜间静音' : 'Mute at night';
  String muteUntil(String time) => isZh ? '静音至 $time' : 'Muted until $time';
  String get muteOff => isZh ? '已关闭' : 'Off';
  String get whenEndDay =>
      isZh ? '你通常几点结束一天？' : 'When do you usually end a day?';
  String get reminderNote => isZh
      ? '使用标准本地通知，禁用全屏常亮提醒。'
      : 'Uses standard local notifications only — no full-screen wake alerts.';
  String get enableNotifications => isZh ? '开启通知权限' : 'Enable notifications';
  String get notificationsEnabled => isZh ? '通知已开启' : 'Notifications enabled';
  String get notificationsDisabled => isZh ? '通知已关闭' : 'Notifications disabled';
  String get permissionNeeded =>
      isZh ? '需要通知权限' : 'Notification permission needed';
  String reminderStatus(bool enabled, bool permitted) {
    if (!permitted) return permissionNeeded;
    return enabled ? notificationsEnabled : notificationsDisabled;
  }

  String get systemNotificationPermission =>
      isZh ? '系统通知权限' : 'System notification permission';
  String get enableSystemNotificationsOnce => isZh
      ? '请开启系统通知，提醒才能在本机按时触发。'
      : 'Enable system notifications once so reminder times can actually fire on this device.';
  String get remindersRebuildNote => isZh
      ? '修改设置后会重新安排本地通知。'
      : 'Local notifications are rebuilt whenever you change these settings.';
  String get smartPacingNote => isZh
      ? '智能节奏：达标或领先时，提醒文案会更轻柔；每次记录后自动更新。'
      : 'Smart pacing: reminder copy softens when you are ahead or at goal, and updates after each log.';
  String get appleHealthTitle => isZh ? 'Apple 健康' : 'Apple Health';
  String get appleHealthSync => isZh ? '同步补水记录' : 'Sync water logs';
  String get appleHealthOnSubtitle => isZh ? '已开启写入' : 'Writing enabled';
  String get appleHealthOffSubtitle => isZh ? '未连接' : 'Not connected';
  String get appleHealthBody => isZh
      ? '开启后，每次在轻补水记录的饮水量会写入 Apple 健康（及 Android Health Connect）的饮水量。手表可从健康 App 读取这些数据。当前版本只写入，不从健康导入。'
      : 'When on, each Qing Water log is written as dietary water to Apple Health (and Android Health Connect). Apple Watch can read it from the Health app. This version writes only; it does not import from Health.';
  String get appleHealthEnabledToast =>
      isZh ? '已开启健康同步' : 'Health sync enabled';
  String get appleHealthDeniedToast => isZh
      ? '未能取得健康写入权限，请在系统设置中允许'
      : 'Could not get Health write access. Allow it in system Settings.';
  String get appleHealthDisabledToast =>
      isZh ? '已关闭健康同步' : 'Health sync turned off';
  String get editTime => isZh ? '编辑时间' : 'Edit time';

  String dailyRemindersStatus(int count, bool permitted, bool enabled) {
    if (!permitted && enabled) return permissionNeeded;
    if (count == 0) return isZh ? '暂无每日提醒' : 'No daily reminders active';
    if (count == 1) return isZh ? '1 条每日提醒已就绪' : '1 daily reminder ready';
    return isZh ? '$count 条每日提醒已就绪' : '$count daily reminders ready';
  }

  String notificationTitle(String slot) {
    switch (slot) {
      case 'wakeUp':
        return isZh ? '该喝起床水了' : "It's time to drink wake-up water";
      case 'beforeMeal':
        return isZh ? '餐前喝点水' : 'Drink water before meals';
      case 'afterMeal':
        return isZh ? '餐后喝点水' : 'Drink water after meals';
      case 'bedtime':
        return isZh ? '睡前喝点水' : 'Drink water before bed';
      default:
        return isZh ? '该喝水了' : 'Time to drink water';
    }
  }

  // Insights
  String get insights => isZh ? '资讯' : 'INSIGHTS';
  String get waterDrinking => isZh ? '饮水知识' : 'Water Drinking';
  String get otherDrinks => isZh ? '其他饮品' : 'Other drinks';
  String get beautySkincare => isZh ? '美容护肤' : 'Beauty & Skincare';
  String get selfCare => isZh ? '自我关爱' : 'Self-care';
  String get keyTakeaways => isZh ? '重点速览' : 'Key takeaways';

  String insightSectionTitle(InsightSection section) {
    switch (section) {
      case InsightSection.waterDrinking:
        return waterDrinking;
      case InsightSection.beautySkincare:
        return beautySkincare;
      case InsightSection.selfCare:
        return selfCare;
    }
  }

  String insightArticleTitle(InsightArticle article) {
    switch (article) {
      case InsightArticle.avoidMistakes:
        return isZh ? '避免这些饮水误区' : 'Avoid These Water Drinking Mistakes';
      case InsightArticle.bestTimes:
        return isZh ? '最佳饮水时间' : 'Best Times to Drink Water';
      case InsightArticle.replaceBeverages:
        return isZh ? '用水替代其他饮品' : 'Replace Beverages with Water';
      case InsightArticle.exerciseHydration:
        return isZh ? '运动前后怎么补水' : 'Hydrate Around Exercise';
      case InsightArticle.skinBenefits:
        return isZh ? '饮水对皮肤的益处' : 'Benefits of Drinking Water for Skin';
      case InsightArticle.wrinkleSchedule:
        return isZh ? '抗皱饮水时间表' : 'Drinking Schedule for Wrinkle-Free Skin';
      case InsightArticle.glowingSkin:
        return isZh ? '焕亮肌肤秘诀' : 'Miracle Glowing Skin';
      case InsightArticle.seasonalSkinCare:
        return isZh ? '换季时的补水护肤' : 'Seasonal Skin Hydration';
      case InsightArticle.sleepHydration:
        return isZh ? '睡眠与补水' : 'Sleep and Hydration';
      case InsightArticle.alcoholBalance:
        return isZh ? '酒精与水平衡' : 'Alcohol vs Water Balance';
      case InsightArticle.dailyRitual:
        return isZh ? '每日补水仪式' : 'Daily Hydration Ritual';
      case InsightArticle.stressAndWater:
        return isZh ? '压力大时别忘喝水' : 'Water When You Feel Stressed';
    }
  }

  String insightArticleBody(InsightArticle article) {
    switch (article) {
      case InsightArticle.avoidMistakes:
        return isZh
            ? '不要把一天的饮水都留到晚上。白天均匀小口喝，运动、炎热、饮酒或吃咸后适当加量。'
            : 'Do not save all your water for late evening. Sip steadily through the day, and add more after exercise, heat, alcohol, or salty meals.';
      case InsightArticle.bestTimes:
        return isZh
            ? '起床后先喝水，餐前适量饮用，工作时手边放一瓶水；若夜间起夜影响睡眠，睡前可适当减少。'
            : 'Start with water after waking, drink before meals, keep a bottle nearby during work, and slow down close to bedtime if nighttime bathroom trips interrupt sleep.';
      case InsightArticle.replaceBeverages:
        return isZh
            ? '先从每天少喝一种含糖饮料、多喝一杯水开始。茶、咖啡、果汁照常记录，补水数据才真实。'
            : 'Swap one sweet drink for water each day first. Keep tea, coffee, and juice in your log so your hydration picture stays honest.';
      case InsightArticle.exerciseHydration:
        return isZh
            ? '运动前先喝一点，运动中小口补充，结束后再补回。大汗或炎热天可适当提高目标。'
            : 'Sip a little before you move, take small drinks during longer sessions, then refill after. Hot or heavy-sweat days may need a higher goal.';
      case InsightArticle.skinBenefits:
        return isZh
            ? '充足饮水有助于皮肤舒适与弹性，配合睡眠、防晒和规律作息效果更好，但不是万能药。'
            : 'Hydration supports skin comfort and elasticity, especially when paired with sleep, sunscreen, and a steady routine. It is helpful, not magic.';
      case InsightArticle.wrinkleSchedule:
        return isZh
            ? '均衡分配比一次猛喝更好：晨起补水、午间补充、晚间放缓，让皮肤水分更稳定。'
            : 'A balanced day works better than big spikes: morning water, mid-day refills, and a lighter evening pace keep hydration steadier.';
      case InsightArticle.glowingSkin:
        return isZh
            ? '健康光泽来自坚持：足量饮水、规律饮食、充足睡眠和皮肤防护。记录一周，观察自己的规律。'
            : 'Healthy glow usually comes from consistency: enough water, regular meals, sleep, and skin protection. Track your routine for a week and look for patterns.';
      case InsightArticle.seasonalSkinCare:
        return isZh
            ? '干燥季节多注意室内加湿与稳定饮水；湿热季节别用冰饮猛灌替代规律小口喝。'
            : 'In dry seasons, pair steady water with indoor humidity. In hot humid weather, prefer regular sips over icy catch-up gulps.';
      case InsightArticle.sleepHydration:
        return isZh
            ? '白天多喝、睡前减量。若晨起口渴，可回顾咖啡因、室温和晚间咸食。'
            : 'Hydrate earlier in the day and taper before bed. If you wake up thirsty, review caffeine, room temperature, and late salty snacks.';
      case InsightArticle.alcoholBalance:
        return isZh
            ? '酒精可能增加体液流失。饮酒间隙多喝水，并同时记录，日总量才反映真实平衡。'
            : 'Alcohol can increase fluid loss. Add water between drinks and log both so your daily total reflects the real balance.';
      case InsightArticle.dailyRitual:
        return isZh
            ? '把喝水融入已有习惯：起床、开始工作、午餐、下午休息、晚间放松。'
            : 'Pair water with habits you already do: wake up, first work session, lunch, afternoon reset, and evening wind-down.';
      case InsightArticle.stressAndWater:
        return isZh
            ? '紧张忙碌时最容易忘喝水。把水杯放在显眼处，并给忙碌时段加一次轻提醒。'
            : 'Busy, stressed days are when water is easiest to forget. Keep a bottle visible and add one gentle reminder for your busiest block.';
    }
  }

  String insightDefaultBody() => isZh
      ? '小而稳的补水习惯，胜过一天内的剧烈改变。坚持记录，作息变化时再调整目标。'
      : 'Small, steady hydration habits beat dramatic one-day changes. Keep logging and adjust your goal when your routine changes.';

  InsightContent insightContent(InsightArticle article) {
    switch (article) {
      case InsightArticle.avoidMistakes:
        return InsightContent(
          summary: isZh
              ? '很多补水问题不是喝得太少这么简单，而是集中在太晚、太急、太依赖含糖饮料。'
              : 'Hydration problems often come from timing and beverage choices, not only from drinking too little.',
          takeaways: isZh
              ? ['分散到白天小口喝', '运动、炎热、饮酒后适当补充', '不要把含糖饮料当作主要水源']
              : [
                  'Sip steadily through the day',
                  'Add fluid after heat, exercise, or alcohol',
                  'Do not make sugary drinks your main fluid source',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '不要把水留到晚上' : 'Do not save it all for night',
              body: isZh
                  ? '晚上一次性补很多水容易影响睡眠，也不能弥补白天长时间缺水。更好的方式是把水放在看得见的位置，每隔一段时间小口喝。'
                  : 'Large late-evening catch-up can interrupt sleep and does not replace a steady daytime rhythm. Keep water visible and sip at natural breaks.',
            ),
            InsightContentSection(
              title: isZh ? '看清饮品类型' : 'Notice what counts',
              body: isZh
                  ? '茶、咖啡、牛奶、果汁都可以记录，但含糖饮料不适合作为主要补水方式。CDC 建议优先选择白水等更健康饮品。'
                  : 'Tea, coffee, milk, and juice can be logged, but sugary drinks should not be the default. CDC guidance emphasizes water and healthier drink choices.',
            ),
          ],
          sourceNote: isZh
              ? '参考：CDC《Water and Healthier Drinks》、NHS 脱水建议。'
              : 'Sources: CDC “Water and Healthier Drinks”; NHS dehydration advice.',
        );
      case InsightArticle.bestTimes:
        return InsightContent(
          summary: isZh
              ? '没有神奇时间点，真正有用的是把喝水绑定到每天已经发生的场景。'
              : 'There is no magic clock time; useful hydration is tied to repeatable moments in your day.',
          takeaways: isZh
              ? ['起床后先补一杯', '餐前少量饮水', '睡前放慢节奏']
              : [
                  'Start with water after waking',
                  'Drink a little before meals',
                  'Taper near bedtime',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '早晨：恢复节奏' : 'Morning: restart gently',
              body: isZh
                  ? '睡醒后先喝一点水，可以帮助你把补水任务提前开始。无需一次喝很多，关键是建立当天的第一步。'
                  : 'Start with water after waking. It does not need to be a large amount; the value is starting the day’s rhythm early.',
            ),
            InsightContentSection(
              title: isZh ? '白天：配合餐食和工作' : 'Daytime: pair with meals and work',
              body: isZh
                  ? '餐前、工作开始、下午休息都是容易坚持的节点。把提醒设在这些时间，比随机想起来更稳定。'
                  : 'Before meals, the start of work blocks, and afternoon breaks are easy anchors. Timed reminders make this more reliable.',
            ),
          ],
          sourceNote: isZh
              ? '参考：Harvard Health 补水建议、Mayo Clinic 每日饮水说明。'
              : 'Sources: Harvard Health hydration advice; Mayo Clinic daily water guidance.',
        );
      case InsightArticle.replaceBeverages:
        return InsightContent(
          summary: isZh
              ? '替换饮品不需要一下子全戒，从每天替换一杯开始更容易坚持。'
              : 'Replacing beverages works best as a small habit, not an all-or-nothing rule.',
          takeaways: isZh
              ? ['先替换一杯含糖饮料', '保留咖啡茶但如实记录', '让水变得更容易拿到']
              : [
                  'Swap one sugary drink first',
                  'Keep coffee and tea honest in the log',
                  'Make water easier to reach',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '从最高频的一杯开始' : 'Start with the easiest swap',
              body: isZh
                  ? '如果你每天都喝含糖饮料，先把其中一杯换成水。这个改变小，但长期会明显改变饮品结构。'
                  : 'If you drink sugary beverages daily, replace one with water first. Small swaps can reshape the whole routine over time.',
            ),
            InsightContentSection(
              title: isZh ? '不要制造负担' : 'Do not make it punitive',
              body: isZh
                  ? '咖啡和茶不必完全取消。重点是记录真实摄入，并让白水成为默认选择。'
                  : 'Coffee and tea do not need to disappear. The goal is honest tracking and making plain water the easy default.',
            ),
          ],
          sourceNote: isZh
              ? '参考：CDC 健康饮品建议。'
              : 'Source: CDC healthier drink guidance.',
        );
      case InsightArticle.exerciseHydration:
        return InsightContent(
          summary: isZh
              ? '运动补水重在节奏：提前一点、过程中小口、结束后补回，而不是一次性灌很多。'
              : 'Exercise hydration is about rhythm: a little before, small sips during, and a refill after—not one huge gulp.',
          takeaways: isZh
              ? ['开练前先喝一点', '较长训练中途小口补', '大汗或炎热天可提高当日目标']
              : [
                  'Sip before you start',
                  'Take small drinks during longer sessions',
                  'Raise the day’s goal after heavy sweat or heat',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '训练前后' : 'Before and after',
              body: isZh
                  ? '开始前喝一小杯，有助于避免一上来就口渴。结束后继续补水并记录，方便对照训练强度。'
                  : 'A small drink before you start helps you avoid arriving thirsty. Keep refilling after and log it so intensity and intake stay comparable.',
            ),
            InsightContentSection(
              title: isZh ? '听身体，不硬扛' : 'Listen without overdoing it',
              body: isZh
                  ? '口渴、头晕或异常疲劳时先停下来补水休息。若有特殊运动计划或健康状况，应遵循专业建议。'
                  : 'Pause for water and rest if you feel thirsty, dizzy, or unusually fatigued. Follow clinical or coaching advice for specialized training plans.',
            ),
          ],
          sourceNote: isZh
              ? '参考：ACS 运动补水常识、Mayo Clinic 饮水建议。'
              : 'Sources: ACS exercise fluid guidance; Mayo Clinic water intake advice.',
        );
      case InsightArticle.skinBenefits:
        return InsightContent(
          summary: isZh
              ? '饮水能支持身体正常功能和皮肤舒适度，但不能替代睡眠、防晒和护肤。'
              : 'Hydration supports normal body function and skin comfort, but it does not replace sleep, sunscreen, or skincare.',
          takeaways: isZh
              ? ['稳定比猛喝更重要', '配合睡眠和防晒', '不要期待立刻“神奇变白”']
              : [
                  'Consistency beats spikes',
                  'Pair with sleep and sun protection',
                  'Avoid miracle-skin expectations',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '皮肤需要整体习惯' : 'Skin reflects the whole routine',
              body: isZh
                  ? '当身体缺水时，皮肤可能更容易干燥不适。规律喝水有帮助，但皮肤状态也受到睡眠、环境、清洁和防晒影响。'
                  : 'When fluid intake is low, skin may feel less comfortable. Water helps, but skin also depends on sleep, environment, cleansing, and sun protection.',
            ),
            InsightContentSection(
              title: isZh ? '避免过度承诺' : 'Keep claims realistic',
              body: isZh
                  ? '喝水不是治疗皮肤问题的方法。如果持续干燥、瘙痒或炎症明显，应寻求专业建议。'
                  : 'Water is not a treatment for skin disease. Persistent dryness, itching, or inflammation deserves professional advice.',
            ),
          ],
          sourceNote: isZh
              ? '参考：Mayo Clinic 与 Harvard Health 关于饮水和健康习惯的建议。'
              : 'Sources: Mayo Clinic and Harvard Health hydration guidance.',
        );
      case InsightArticle.wrinkleSchedule:
        return InsightContent(
          summary: isZh
              ? '抗皱没有单一饮水表，但均匀补水能帮助你维持更稳定的日常状态。'
              : 'There is no anti-wrinkle water schedule, but steady hydration supports a more stable routine.',
          takeaways: isZh
              ? ['早中晚分段', '晚间减少猛喝', '和防晒睡眠一起看']
              : [
                  'Spread intake across the day',
                  'Avoid heavy late drinking',
                  'Pair with sleep and sun protection',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '实用时间表' : 'A practical rhythm',
              body: isZh
                  ? '早晨一杯，午餐前后补充，下午工作间隙再喝，晚间放慢。这样的节奏比临睡前猛喝更舒服。'
                  : 'Morning water, a midday refill, an afternoon reset, and a slower evening pace are easier on the body than a bedtime catch-up.',
            ),
            InsightContentSection(
              title: isZh ? '皮肤护理不是只靠水' : 'Skincare is more than water',
              body: isZh
                  ? '皱纹与年龄、日晒、睡眠、遗传和护理习惯都有关。饮水应作为基础习惯，而不是单独解决方案。'
                  : 'Wrinkles involve age, sun exposure, sleep, genetics, and skincare. Hydration is a foundation, not a standalone solution.',
            ),
          ],
          sourceNote: isZh
              ? '参考：Harvard Health、Mayo Clinic 健康生活建议。'
              : 'Sources: Harvard Health and Mayo Clinic healthy-living guidance.',
        );
      case InsightArticle.glowingSkin:
        return InsightContent(
          summary: isZh
              ? '好气色通常来自可持续生活方式，而不是某一天喝很多水。'
              : 'A healthy glow usually comes from a sustainable routine, not one dramatic day of water intake.',
          takeaways: isZh
              ? ['记录一周观察规律', '保证睡眠和饮食', '运动后及时补充']
              : [
                  'Track for a week',
                  'Protect sleep and meals',
                  'Refill after exercise',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '用记录找规律' : 'Use tracking to see patterns',
              body: isZh
                  ? '连续记录一周，比单日感受更可靠。看看哪天皮肤更舒服、精神更稳，再回看饮水、睡眠和饮食。'
                  : 'A week of tracking is more useful than a single day. Compare hydration, sleep, meals, and how you felt.',
            ),
            InsightContentSection(
              title: isZh ? '补水只是底层习惯' : 'Hydration is a base habit',
              body: isZh
                  ? '把饮水、睡眠、规律饮食和皮肤防护放在一起，才更接近“好状态”的真实来源。'
                  : 'Water, sleep, regular meals, and skin protection work together. That combination is closer to the real source of “glow.”',
            ),
          ],
          sourceNote: isZh
              ? '参考：Harvard Health 健康习惯建议。'
              : 'Source: Harvard Health healthy-habit guidance.',
        );
      case InsightArticle.seasonalSkinCare:
        return InsightContent(
          summary: isZh
              ? '换季时皮肤更容易干或出油，稳定饮水比临时猛补更有效。'
              : 'Season changes often make skin feel drier or oilier; steady water habits help more than sudden catch-up.',
          takeaways: isZh
              ? ['干燥季配合加湿', '湿热季坚持小口喝', '护肤与饮水一起看']
              : [
                  'Add humidity in dry seasons',
                  'Keep small sips in hot humid weather',
                  'Treat skincare and water as a pair',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '干燥季节' : 'Dry seasons',
              body: isZh
                  ? '暖气或干燥空气会带走水分。把水杯放在桌面，并考虑适度加湿，减少皮肤紧绷感。'
                  : 'Heating and dry air pull moisture away. Keep a bottle at your desk and consider light humidifying to ease tightness.',
            ),
            InsightContentSection(
              title: isZh ? '湿热季节' : 'Hot, humid seasons',
              body: isZh
                  ? '出汗多时更需要规律补水。冰饮可以，但不要用一次猛灌代替分散小口。'
                  : 'More sweat means a steadier refill plan. Cold drinks are fine, but scattered sips beat one huge catch-up.',
            ),
          ],
          sourceNote: isZh
              ? '参考：Mayo Clinic 与 Harvard Health 关于环境与饮水的建议。'
              : 'Sources: Mayo Clinic and Harvard Health guidance on environment and hydration.',
        );
      case InsightArticle.sleepHydration:
        return InsightContent(
          summary: isZh
              ? '睡眠和补水要平衡：白天喝够，晚上少打扰。'
              : 'Sleep and hydration need balance: drink enough earlier and avoid disrupting the night.',
          takeaways: isZh
              ? ['白天完成大部分补水', '睡前放慢', '晨起口渴时回看晚餐和咖啡因']
              : [
                  'Do most drinking earlier',
                  'Taper near bed',
                  'Review salt, caffeine, and room heat if you wake thirsty',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '夜间起夜也是体验问题' : 'Night waking matters',
              body: isZh
                  ? '如果睡前喝太多导致频繁起夜，第二天状态会受影响。把提醒前移，晚间只小口补充。'
                  : 'If late drinking causes bathroom trips, next-day energy suffers. Move reminders earlier and keep evening sips modest.',
            ),
            InsightContentSection(
              title: isZh ? '晨起口渴的线索' : 'Clues behind morning thirst',
              body: isZh
                  ? '晨起很渴时，可检查前一晚是否吃得太咸、饮酒、咖啡因偏多或房间太热。'
                  : 'Morning thirst can point to salty meals, alcohol, caffeine, or a warm room the night before.',
            ),
          ],
          sourceNote: isZh
              ? '参考：NHS 脱水建议、Harvard Health 补水建议。'
              : 'Sources: NHS dehydration advice; Harvard Health hydration guidance.',
        );
      case InsightArticle.alcoholBalance:
        return InsightContent(
          summary: isZh
              ? '饮酒日更需要记录真实情况：酒精可能增加体液流失，水不能抵消过量饮酒风险。'
              : 'On drinking days, honest tracking matters: alcohol can increase fluid loss, and water does not cancel alcohol risk.',
          takeaways: isZh
              ? ['酒水之间穿插喝水', '别把酒算作补水目标', '第二天观察口渴和疲劳']
              : [
                  'Alternate with water',
                  'Do not treat alcohol as hydration progress',
                  'Watch next-day thirst and fatigue',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '记录是为了看清平衡' : 'Logging shows the balance',
              body: isZh
                  ? '饮酒时穿插喝水可以帮助你放慢节奏，但不要把酒精饮品当作完成补水目标。'
                  : 'Water between alcoholic drinks can slow the pace, but alcoholic beverages should not be treated as hydration goal progress.',
            ),
            InsightContentSection(
              title: isZh ? '第二天也要补回节奏' : 'Reset the next day',
              body: isZh
                  ? '如果第二天口渴、头痛或疲劳，先回到温和补水、规律吃饭和休息，而不是一次性猛喝。'
                  : 'If the next day brings thirst, headache, or fatigue, return to gentle hydration, meals, and rest rather than a huge catch-up.',
            ),
          ],
          sourceNote: isZh
              ? '参考：NHS 脱水建议与公共健康饮酒常识。'
              : 'Sources: NHS dehydration advice and public-health alcohol guidance.',
        );
      case InsightArticle.dailyRitual:
        return InsightContent(
          summary: isZh
              ? '最容易坚持的补水习惯，通常不是靠意志力，而是绑定到已有动作。'
              : 'The easiest hydration habit is attached to routines you already do.',
          takeaways: isZh
              ? ['起床、开工、午餐、下午休息、晚间放松', '每个节点少量即可', '用提醒修正漏掉的时段']
              : [
                  'Wake, work start, lunch, afternoon reset, evening wind-down',
                  'Small amounts are enough',
                  'Use reminders to patch missed windows',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '五个锚点' : 'Five anchors',
              body: isZh
                  ? '把喝水放到起床、开始工作、午餐、下午休息和晚间放松这五个场景中，每次少量，长期更稳。'
                  : 'Attach water to waking, starting work, lunch, an afternoon break, and evening wind-down. Small repeated actions build the routine.',
            ),
            InsightContentSection(
              title: isZh ? '用数据调整' : 'Adjust with data',
              body: isZh
                  ? '如果历史页显示某些天总是偏低，不要责备自己，直接把提醒时间放到最容易漏掉的时间段。'
                  : 'If history shows recurring low days, do not blame yourself. Put reminders into the windows you usually miss.',
            ),
          ],
          sourceNote: isZh
              ? '参考：CDC 健康饮品建议、Harvard Health 补水建议。'
              : 'Sources: CDC healthier drink guidance; Harvard Health hydration advice.',
        );
      case InsightArticle.stressAndWater:
        return InsightContent(
          summary: isZh
              ? '压力大时大脑会忽略口渴信号，把喝水做成“看得见”的小动作更可靠。'
              : 'Under stress, thirst cues are easy to miss—make water a visible, tiny action instead of relying on willpower.',
          takeaways: isZh
              ? ['水杯放在视线内', '忙碌时段加一次轻提醒', '先喝一口再回消息']
              : [
                  'Keep a bottle in sight',
                  'Add one gentle reminder for busy blocks',
                  'Take a sip before diving back into messages',
                ],
          sections: [
            InsightContentSection(
              title: isZh ? '降低启动成本' : 'Lower the start cost',
              body: isZh
                  ? '忙乱时最难的是想起来。把杯子放在键盘旁或包里固定位置，比依赖记忆更有效。'
                  : 'Remembering is the hard part on busy days. A bottle by the keyboard or in a fixed bag pocket beats relying on memory.',
            ),
            InsightContentSection(
              title: isZh ? '用轻提醒，不制造压力' : 'Remind gently, do not pile pressure',
              body: isZh
                  ? '一条温和提醒就够。目标是帮你回到节奏，而不是再增加一项“必须完成”的负担。'
                  : 'One soft reminder is enough. The point is returning to your rhythm, not adding another must-do burden.',
            ),
          ],
          sourceNote: isZh
              ? '参考：Harvard Health 压力与日常习惯建议、CDC 健康饮品建议。'
              : 'Sources: Harvard Health stress and habit guidance; CDC healthier drink advice.',
        );
    }
  }

  // Misc
  String get ok => isZh ? '确定' : 'OK';
  String get cancel => isZh ? '取消' : 'Cancel';

  String get localeDisplayName => locale.displayName;

  String otherLocaleName(AppLocale other) => other.displayName;
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final appLocale = AppLocale.fromFlutterLocale(locale) ?? AppLocale.zh;
    return AppLocalizations(appLocale);
  }

  @override
  bool shouldReload(covariant AppLocalizationsDelegate old) => false;
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
