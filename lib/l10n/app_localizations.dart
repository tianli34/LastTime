import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'上次'**
  String get appTitle;

  /// 该语言的自称，出现在语言选择列表里
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get languageName;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get languageSystem;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @add.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get remove;

  /// No description provided for @clear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get clear;

  /// No description provided for @undo.
  ///
  /// In zh, this message translates to:
  /// **'撤销'**
  String get undo;

  /// No description provided for @restore.
  ///
  /// In zh, this message translates to:
  /// **'恢复'**
  String get restore;

  /// No description provided for @optional.
  ///
  /// In zh, this message translates to:
  /// **'可选'**
  String get optional;

  /// No description provided for @today.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天'**
  String get yesterday;

  /// No description provided for @dayBeforeYesterday.
  ///
  /// In zh, this message translates to:
  /// **'前天'**
  String get dayBeforeYesterday;

  /// No description provided for @daysCount.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天'**
  String daysCount(int days);

  /// 跟在大号数字后面的单位，本身不含数字
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String daysUnit(int days);

  /// 图表坐标轴上的天数，空间很窄
  ///
  /// In zh, this message translates to:
  /// **'{days}天'**
  String daysCompact(int days);

  /// No description provided for @timesCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次'**
  String timesCount(int count);

  /// No description provided for @itemsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 件'**
  String itemsCount(int count);

  /// No description provided for @recordsCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条'**
  String recordsCount(int count);

  /// No description provided for @itemsAndRecords.
  ///
  /// In zh, this message translates to:
  /// **'{items} 个事项 · {records} 条记录'**
  String itemsAndRecords(int items, int records);

  /// date 与 weekday 传同一天
  ///
  /// In zh, this message translates to:
  /// **'{date} · {weekday}'**
  String monthDayWeekday(DateTime date, DateTime weekday);

  /// date 与 weekday 传同一天
  ///
  /// In zh, this message translates to:
  /// **'{date} · {weekday}'**
  String fullDateWeekday(DateTime date, DateTime weekday);

  /// 图表横轴上的日期，空间很窄
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String shortDate(DateTime date);

  /// 热力图左侧的星期，只有一个字符宽
  ///
  /// In zh, this message translates to:
  /// **'{date}'**
  String weekdayNarrow(DateTime date);

  /// 热力图顶部的月份
  ///
  /// In zh, this message translates to:
  /// **'{month}'**
  String monthShort(DateTime month);

  /// No description provided for @predictionInDays.
  ///
  /// In zh, this message translates to:
  /// **'{days, plural, =0{大约今天} =1{大约明天} other{大约 {days} 天后}}'**
  String predictionInDays(int days);

  /// No description provided for @predictionPassed.
  ///
  /// In zh, this message translates to:
  /// **'已到预计时间'**
  String get predictionPassed;

  /// No description provided for @homeTagline.
  ///
  /// In zh, this message translates to:
  /// **'记录偶尔，看见节奏'**
  String get homeTagline;

  /// No description provided for @homeProgress.
  ///
  /// In zh, this message translates to:
  /// **'{recorded}/{total} 件事有记录'**
  String homeProgress(int recorded, int total);

  /// No description provided for @newItem.
  ///
  /// In zh, this message translates to:
  /// **'新建事项'**
  String get newItem;

  /// No description provided for @moreActions.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get moreActions;

  /// No description provided for @yearReview.
  ///
  /// In zh, this message translates to:
  /// **'年度回顾'**
  String get yearReview;

  /// No description provided for @yearReviewMenuBody.
  ///
  /// In zh, this message translates to:
  /// **'年度报告与生活热力图'**
  String get yearReviewMenuBody;

  /// No description provided for @dataBackup.
  ///
  /// In zh, this message translates to:
  /// **'数据备份'**
  String get dataBackup;

  /// No description provided for @dataBackupMenuBody.
  ///
  /// In zh, this message translates to:
  /// **'导出 / 导入 CSV 与 JSON'**
  String get dataBackupMenuBody;

  /// No description provided for @archivedItems.
  ///
  /// In zh, this message translates to:
  /// **'已归档事项'**
  String get archivedItems;

  /// No description provided for @archivedItemsCount.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 件'**
  String archivedItemsCount(int count);

  /// No description provided for @sortLongest.
  ///
  /// In zh, this message translates to:
  /// **'最久没做'**
  String get sortLongest;

  /// No description provided for @sortDueSoon.
  ///
  /// In zh, this message translates to:
  /// **'即将到期'**
  String get sortDueSoon;

  /// No description provided for @sortCategory.
  ///
  /// In zh, this message translates to:
  /// **'按分类'**
  String get sortCategory;

  /// No description provided for @recordToday.
  ///
  /// In zh, this message translates to:
  /// **'记录今天'**
  String get recordToday;

  /// No description provided for @recordedForToday.
  ///
  /// In zh, this message translates to:
  /// **'已记录「{name}」· 今天'**
  String recordedForToday(String name);

  /// No description provided for @alreadyRecordedToday.
  ///
  /// In zh, this message translates to:
  /// **'今天已经记录过「{name}」'**
  String alreadyRecordedToday(String name);

  /// No description provided for @recordAgain.
  ///
  /// In zh, this message translates to:
  /// **'再记一次'**
  String get recordAgain;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'从一次记录开始'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'选几件偶尔会做的事，之后一键记录。\n你的数据只留在这台设备上。'**
  String get homeEmptyBody;

  /// No description provided for @startFromTemplates.
  ///
  /// In zh, this message translates to:
  /// **'从模板开始'**
  String get startFromTemplates;

  /// No description provided for @createOwnItem.
  ///
  /// In zh, this message translates to:
  /// **'自己创建一件事'**
  String get createOwnItem;

  /// No description provided for @presetSheetTitle.
  ///
  /// In zh, this message translates to:
  /// **'挑几件你会在意的事'**
  String get presetSheetTitle;

  /// No description provided for @presetSheetBody.
  ///
  /// In zh, this message translates to:
  /// **'已自动带上合适的分类和期望间隔，之后都可以修改。'**
  String get presetSheetBody;

  /// No description provided for @presetMeta.
  ///
  /// In zh, this message translates to:
  /// **'约 {days} 天 · {category}'**
  String presetMeta(int days, String category);

  /// No description provided for @chooseTemplates.
  ///
  /// In zh, this message translates to:
  /// **'选择模板'**
  String get chooseTemplates;

  /// No description provided for @addItemsCount.
  ///
  /// In zh, this message translates to:
  /// **'添加 {count} 个事项'**
  String addItemsCount(int count);

  /// No description provided for @cardNoRecords.
  ///
  /// In zh, this message translates to:
  /// **'还没有记录过'**
  String get cardNoRecords;

  /// No description provided for @cardFirstRecord.
  ///
  /// In zh, this message translates to:
  /// **'第一次记录 · 再记一次看节奏'**
  String get cardFirstRecord;

  /// No description provided for @cardAverage.
  ///
  /// In zh, this message translates to:
  /// **'平均 {days} 天'**
  String cardAverage(int days);

  /// No description provided for @cardThisYear.
  ///
  /// In zh, this message translates to:
  /// **'今年 {count} 次'**
  String cardThisYear(int count);

  /// No description provided for @cardTotal.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 次'**
  String cardTotal(int count);

  /// hint 是 predictionInDays 或 predictionPassed
  ///
  /// In zh, this message translates to:
  /// **'预计下次 {date} · {hint}'**
  String nextExpected(DateTime date, String hint);

  /// No description provided for @justRecorded.
  ///
  /// In zh, this message translates to:
  /// **'刚刚记录'**
  String get justRecorded;

  /// 动词，卡片上的快速记录按钮
  ///
  /// In zh, this message translates to:
  /// **'记录'**
  String get record;

  /// No description provided for @recorded.
  ///
  /// In zh, this message translates to:
  /// **'已记录'**
  String get recorded;

  /// No description provided for @notStarted.
  ///
  /// In zh, this message translates to:
  /// **'还没开始'**
  String get notStarted;

  /// No description provided for @statusHidden.
  ///
  /// In zh, this message translates to:
  /// **'只看记录，不设状态'**
  String get statusHidden;

  /// No description provided for @statusNone.
  ///
  /// In zh, this message translates to:
  /// **'还没记录'**
  String get statusNone;

  /// No description provided for @statusFresh.
  ///
  /// In zh, this message translates to:
  /// **'刚刚开始'**
  String get statusFresh;

  /// No description provided for @statusOnTrack.
  ///
  /// In zh, this message translates to:
  /// **'在节奏里'**
  String get statusOnTrack;

  /// No description provided for @statusDue.
  ///
  /// In zh, this message translates to:
  /// **'差不多到时间了'**
  String get statusDue;

  /// No description provided for @statusOverdue.
  ///
  /// In zh, this message translates to:
  /// **'有阵子没记录了'**
  String get statusOverdue;

  /// No description provided for @itemNotFound.
  ///
  /// In zh, this message translates to:
  /// **'这件事已经不存在了'**
  String get itemNotFound;

  /// No description provided for @editItem.
  ///
  /// In zh, this message translates to:
  /// **'编辑事项'**
  String get editItem;

  /// No description provided for @restoreItem.
  ///
  /// In zh, this message translates to:
  /// **'恢复事项'**
  String get restoreItem;

  /// No description provided for @archiveItem.
  ///
  /// In zh, this message translates to:
  /// **'归档事项'**
  String get archiveItem;

  /// No description provided for @deleteItem.
  ///
  /// In zh, this message translates to:
  /// **'删除事项'**
  String get deleteItem;

  /// No description provided for @daysPassed.
  ///
  /// In zh, this message translates to:
  /// **'已过 {days} 天'**
  String daysPassed(int days);

  /// No description provided for @referenceExpectedAndAverage.
  ///
  /// In zh, this message translates to:
  /// **'期望 {expected} 天 · 平均 {average} 天'**
  String referenceExpectedAndAverage(int expected, int average);

  /// No description provided for @referenceExpected.
  ///
  /// In zh, this message translates to:
  /// **'期望间隔 {days} 天'**
  String referenceExpected(int days);

  /// No description provided for @referenceAverage.
  ///
  /// In zh, this message translates to:
  /// **'平常间隔约 {days} 天'**
  String referenceAverage(int days);

  /// No description provided for @intervalTrend.
  ///
  /// In zh, this message translates to:
  /// **'间隔变化'**
  String get intervalTrend;

  /// No description provided for @intervalTrendBody.
  ///
  /// In zh, this message translates to:
  /// **'两次记录之间隔了多久'**
  String get intervalTrendBody;

  /// No description provided for @intervalNeedsOneMore.
  ///
  /// In zh, this message translates to:
  /// **'再记录一次，就能画出间隔曲线'**
  String get intervalNeedsOneMore;

  /// No description provided for @intervalNeedsThree.
  ///
  /// In zh, this message translates to:
  /// **'记录 3 次后，这里会出现你的节奏曲线'**
  String get intervalNeedsThree;

  /// No description provided for @distribution.
  ///
  /// In zh, this message translates to:
  /// **'记录分布'**
  String get distribution;

  /// No description provided for @distributionLast12Months.
  ///
  /// In zh, this message translates to:
  /// **'最近 12 个月'**
  String get distributionLast12Months;

  /// No description provided for @distributionByYear.
  ///
  /// In zh, this message translates to:
  /// **'按年份'**
  String get distributionByYear;

  /// No description provided for @distributionEmpty.
  ///
  /// In zh, this message translates to:
  /// **'有记录之后，这里会显示分布'**
  String get distributionEmpty;

  /// No description provided for @byMonth.
  ///
  /// In zh, this message translates to:
  /// **'按月'**
  String get byMonth;

  /// No description provided for @byYear.
  ///
  /// In zh, this message translates to:
  /// **'按年'**
  String get byYear;

  /// No description provided for @timeline.
  ///
  /// In zh, this message translates to:
  /// **'时间轴'**
  String get timeline;

  /// No description provided for @noRecordsYet.
  ///
  /// In zh, this message translates to:
  /// **'还没有记录'**
  String get noRecordsYet;

  /// No description provided for @timelineEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'记录或补录第一次，时间轴会从这里开始。'**
  String get timelineEmptyBody;

  /// No description provided for @addPastRecord.
  ///
  /// In zh, this message translates to:
  /// **'补录一次'**
  String get addPastRecord;

  /// 窄按钮，补记过去某一天
  ///
  /// In zh, this message translates to:
  /// **'补录'**
  String get addPast;

  /// No description provided for @itemArchived.
  ///
  /// In zh, this message translates to:
  /// **'已归档「{name}」'**
  String itemArchived(String name);

  /// No description provided for @deleteItemTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这件事？'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemBody.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」和它的全部记录都会被删除，无法恢复。'**
  String deleteItemBody(String name);

  /// No description provided for @totalRecords.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 次记录'**
  String totalRecords(int count);

  /// No description provided for @sinceLastTime.
  ///
  /// In zh, this message translates to:
  /// **'距上次'**
  String get sinceLastTime;

  /// No description provided for @lastTimeOn.
  ///
  /// In zh, this message translates to:
  /// **'上次 {date}'**
  String lastTimeOn(DateTime date);

  /// hint 是 predictionInDays 或 predictionPassed
  ///
  /// In zh, this message translates to:
  /// **'预计 {date} · {hint}'**
  String expectedOn(DateTime date, String hint);

  /// No description provided for @stats.
  ///
  /// In zh, this message translates to:
  /// **'数据'**
  String get stats;

  /// No description provided for @statsBody.
  ///
  /// In zh, this message translates to:
  /// **'来自每一次记录'**
  String get statsBody;

  /// No description provided for @statTotal.
  ///
  /// In zh, this message translates to:
  /// **'总次数'**
  String get statTotal;

  /// No description provided for @statAverage.
  ///
  /// In zh, this message translates to:
  /// **'平均间隔'**
  String get statAverage;

  /// No description provided for @statShortest.
  ///
  /// In zh, this message translates to:
  /// **'最短间隔'**
  String get statShortest;

  /// No description provided for @statLongest.
  ///
  /// In zh, this message translates to:
  /// **'最长间隔'**
  String get statLongest;

  /// No description provided for @thisYear.
  ///
  /// In zh, this message translates to:
  /// **'今年'**
  String get thisYear;

  /// No description provided for @totalCost.
  ///
  /// In zh, this message translates to:
  /// **'总花费'**
  String get totalCost;

  /// No description provided for @statsNeedOneMore.
  ///
  /// In zh, this message translates to:
  /// **'再记录一次，就能看到平均间隔。'**
  String get statsNeedOneMore;

  /// No description provided for @trendFaster.
  ///
  /// In zh, this message translates to:
  /// **'越来越频繁'**
  String get trendFaster;

  /// No description provided for @trendSlower.
  ///
  /// In zh, this message translates to:
  /// **'间隔在变长'**
  String get trendSlower;

  /// No description provided for @trendSteady.
  ///
  /// In zh, this message translates to:
  /// **'节奏稳定'**
  String get trendSteady;

  /// No description provided for @nameRequired.
  ///
  /// In zh, this message translates to:
  /// **'给这件事起个名字吧'**
  String get nameRequired;

  /// No description provided for @expectedDaysInvalid.
  ///
  /// In zh, this message translates to:
  /// **'期望间隔请填 1–3650 之间的整数'**
  String get expectedDaysInvalid;

  /// No description provided for @itemNameHint.
  ///
  /// In zh, this message translates to:
  /// **'这件事叫什么？比如「理发」'**
  String get itemNameHint;

  /// No description provided for @icon.
  ///
  /// In zh, this message translates to:
  /// **'图标'**
  String get icon;

  /// No description provided for @color.
  ///
  /// In zh, this message translates to:
  /// **'颜色'**
  String get color;

  /// No description provided for @category.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get category;

  /// No description provided for @custom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get custom;

  /// No description provided for @customCategory.
  ///
  /// In zh, this message translates to:
  /// **'自定义分类'**
  String get customCategory;

  /// No description provided for @customCategoryHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：毛孩子'**
  String get customCategoryHint;

  /// No description provided for @expectedInterval.
  ///
  /// In zh, this message translates to:
  /// **'期望间隔'**
  String get expectedInterval;

  /// No description provided for @expectedIntervalBody.
  ///
  /// In zh, this message translates to:
  /// **'用来判断节奏，不是硬性提醒'**
  String get expectedIntervalBody;

  /// No description provided for @showRhythmColor.
  ///
  /// In zh, this message translates to:
  /// **'显示节奏颜色'**
  String get showRhythmColor;

  /// No description provided for @showRhythmColorBody.
  ///
  /// In zh, this message translates to:
  /// **'关掉后只记录，不给这件事上色'**
  String get showRhythmColorBody;

  /// No description provided for @deleteThisItem.
  ///
  /// In zh, this message translates to:
  /// **'删除这件事'**
  String get deleteThisItem;

  /// No description provided for @restoreDefaultIcons.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认图标'**
  String get restoreDefaultIcons;

  /// No description provided for @defaultIconsRestored.
  ///
  /// In zh, this message translates to:
  /// **'默认图标已恢复'**
  String get defaultIconsRestored;

  /// No description provided for @removeIconTitle.
  ///
  /// In zh, this message translates to:
  /// **'移除这个图标？'**
  String get removeIconTitle;

  /// No description provided for @removeBuiltInIconBody.
  ///
  /// In zh, this message translates to:
  /// **'「{emoji}」不再出现在候选里，已经用它的事项不受影响；之后可以点「恢复默认图标」找回。'**
  String removeBuiltInIconBody(String emoji);

  /// No description provided for @removeCustomIconBody.
  ///
  /// In zh, this message translates to:
  /// **'「{emoji}」不再出现在候选里，已经用它的事项不受影响。'**
  String removeCustomIconBody(String emoji);

  /// No description provided for @iconRemoved.
  ///
  /// In zh, this message translates to:
  /// **'已移除 {emoji}'**
  String iconRemoved(String emoji);

  /// No description provided for @iconPickerHint.
  ///
  /// In zh, this message translates to:
  /// **'长按图标可移除（内置图标移除后能找回）；再点一次已选的图标就不使用图标'**
  String get iconPickerHint;

  /// No description provided for @noIcon.
  ///
  /// In zh, this message translates to:
  /// **'不使用图标'**
  String get noIcon;

  /// No description provided for @longPressToRemove.
  ///
  /// In zh, this message translates to:
  /// **'长按可移除'**
  String get longPressToRemove;

  /// No description provided for @addCustomIcon.
  ///
  /// In zh, this message translates to:
  /// **'添加自定义图标'**
  String get addCustomIcon;

  /// No description provided for @customIconBody.
  ///
  /// In zh, this message translates to:
  /// **'用系统的 emoji 键盘输入，或粘贴一个 emoji。'**
  String get customIconBody;

  /// No description provided for @customIconHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 🎹'**
  String get customIconHint;

  /// No description provided for @customIconInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请只输入一个 emoji 图标'**
  String get customIconInvalid;

  /// No description provided for @customIconSuggestions.
  ///
  /// In zh, this message translates to:
  /// **'也可以直接选一个：'**
  String get customIconSuggestions;

  /// No description provided for @newRecord.
  ///
  /// In zh, this message translates to:
  /// **'记录一次'**
  String get newRecord;

  /// No description provided for @editRecord.
  ///
  /// In zh, this message translates to:
  /// **'编辑记录'**
  String get editRecord;

  /// No description provided for @deleteRecord.
  ///
  /// In zh, this message translates to:
  /// **'删除记录'**
  String get deleteRecord;

  /// No description provided for @deleteRecordTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这条记录？'**
  String get deleteRecordTitle;

  /// No description provided for @deleteRecordBody.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复。'**
  String get deleteRecordBody;

  /// No description provided for @pickRecordDate.
  ///
  /// In zh, this message translates to:
  /// **'选择记录日期'**
  String get pickRecordDate;

  /// No description provided for @date.
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get date;

  /// No description provided for @note.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In zh, this message translates to:
  /// **'记点什么…（可选）'**
  String get noteHint;

  /// No description provided for @cost.
  ///
  /// In zh, this message translates to:
  /// **'花费'**
  String get cost;

  /// No description provided for @costInvalid.
  ///
  /// In zh, this message translates to:
  /// **'花费请填一个数字，比如 48'**
  String get costInvalid;

  /// No description provided for @location.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get location;

  /// No description provided for @feeling.
  ///
  /// In zh, this message translates to:
  /// **'这次感受'**
  String get feeling;

  /// No description provided for @photo.
  ///
  /// In zh, this message translates to:
  /// **'照片'**
  String get photo;

  /// No description provided for @addPhoto.
  ///
  /// In zh, this message translates to:
  /// **'添加照片'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In zh, this message translates to:
  /// **'换一张'**
  String get changePhoto;

  /// No description provided for @photoTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'图片有点大，换一张试试'**
  String get photoTooLarge;

  /// No description provided for @photoReadFailed.
  ///
  /// In zh, this message translates to:
  /// **'没能读取这张照片'**
  String get photoReadFailed;

  /// No description provided for @saveRecord.
  ///
  /// In zh, this message translates to:
  /// **'保存记录'**
  String get saveRecord;

  /// No description provided for @saveChanges.
  ///
  /// In zh, this message translates to:
  /// **'保存修改'**
  String get saveChanges;

  /// No description provided for @archived.
  ///
  /// In zh, this message translates to:
  /// **'已归档'**
  String get archived;

  /// No description provided for @archivedEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有归档的事项'**
  String get archivedEmptyTitle;

  /// No description provided for @archivedEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'在事项详情里，可以把不想看到的事先归档。'**
  String get archivedEmptyBody;

  /// No description provided for @itemRestored.
  ///
  /// In zh, this message translates to:
  /// **'已恢复「{name}」'**
  String itemRestored(String name);

  /// No description provided for @monthlyRhythm.
  ///
  /// In zh, this message translates to:
  /// **'月度节奏'**
  String get monthlyRhythm;

  /// No description provided for @busiestMonth.
  ///
  /// In zh, this message translates to:
  /// **'记录最多的是 {month}'**
  String busiestMonth(DateTime month);

  /// No description provided for @monthlyRhythmBody.
  ///
  /// In zh, this message translates to:
  /// **'按月份看记录分布'**
  String get monthlyRhythmBody;

  /// No description provided for @lifeHeatmap.
  ///
  /// In zh, this message translates to:
  /// **'生活热力图'**
  String get lifeHeatmap;

  /// No description provided for @heatmapActiveDays.
  ///
  /// In zh, this message translates to:
  /// **'{count} 天有记录'**
  String heatmapActiveDays(int count);

  /// No description provided for @heatmapLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'热力图加载失败'**
  String get heatmapLoadFailed;

  /// No description provided for @heatmapLess.
  ///
  /// In zh, this message translates to:
  /// **'少'**
  String get heatmapLess;

  /// No description provided for @heatmapMore.
  ///
  /// In zh, this message translates to:
  /// **'多'**
  String get heatmapMore;

  /// No description provided for @compareNoPrevious.
  ///
  /// In zh, this message translates to:
  /// **'去年还没有记录'**
  String get compareNoPrevious;

  /// No description provided for @compareSame.
  ///
  /// In zh, this message translates to:
  /// **'和去年一样多'**
  String get compareSame;

  /// No description provided for @compareMore.
  ///
  /// In zh, this message translates to:
  /// **'比去年多 {count} 次'**
  String compareMore(int count);

  /// No description provided for @compareFewer.
  ///
  /// In zh, this message translates to:
  /// **'比去年少 {count} 次'**
  String compareFewer(int count);

  /// No description provided for @yearHeroEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这一年还没有记录，留给下次开始。'**
  String get yearHeroEmpty;

  /// No description provided for @yearHeroSummary.
  ///
  /// In zh, this message translates to:
  /// **'这一年，你记录了 {count} 次，走过 {days} 天。'**
  String yearHeroSummary(int count, int days);

  /// No description provided for @yearHeroBusiestMonth.
  ///
  /// In zh, this message translates to:
  /// **'最常记录是 {month}'**
  String yearHeroBusiestMonth(DateTime month);

  /// No description provided for @metricRecords.
  ///
  /// In zh, this message translates to:
  /// **'记录次数'**
  String get metricRecords;

  /// No description provided for @metricActiveDays.
  ///
  /// In zh, this message translates to:
  /// **'活跃天数'**
  String get metricActiveDays;

  /// No description provided for @metricItems.
  ///
  /// In zh, this message translates to:
  /// **'涉及事项'**
  String get metricItems;

  /// No description provided for @ranking.
  ///
  /// In zh, this message translates to:
  /// **'年度榜单'**
  String get ranking;

  /// No description provided for @rankingBody.
  ///
  /// In zh, this message translates to:
  /// **'按记录次数排序'**
  String get rankingBody;

  /// No description provided for @rankingCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 件事'**
  String rankingCount(int count);

  /// No description provided for @spent.
  ///
  /// In zh, this message translates to:
  /// **'花费 {amount}'**
  String spent(String amount);

  /// No description provided for @yearEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'{year} 年还没有记录'**
  String yearEmptyTitle(int year);

  /// No description provided for @yearEmptySwitch.
  ///
  /// In zh, this message translates to:
  /// **'切换到其他年份，或回到首页记录一次。'**
  String get yearEmptySwitch;

  /// No description provided for @yearEmptyFirst.
  ///
  /// In zh, this message translates to:
  /// **'记录几次之后，这里会长出你的年度报告和热力图。'**
  String get yearEmptyFirst;

  /// No description provided for @jsonBackup.
  ///
  /// In zh, this message translates to:
  /// **'JSON 备份'**
  String get jsonBackup;

  /// No description provided for @csvTable.
  ///
  /// In zh, this message translates to:
  /// **'CSV 表格'**
  String get csvTable;

  /// No description provided for @charactersCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 字符'**
  String charactersCount(int count);

  /// label 是 jsonBackup 或 csvTable
  ///
  /// In zh, this message translates to:
  /// **'{label} 已复制 · {size}'**
  String copied(String label, String size);

  /// label 是 jsonBackup 或 csvTable
  ///
  /// In zh, this message translates to:
  /// **'{label} · 手动复制'**
  String manualCopyTitle(String label);

  /// No description provided for @manualCopyBody.
  ///
  /// In zh, this message translates to:
  /// **'自动复制没有成功，请全选下面的内容后手动复制。'**
  String get manualCopyBody;

  /// No description provided for @clipboardUnreadable.
  ///
  /// In zh, this message translates to:
  /// **'无法读取剪贴板，请改为手动粘贴'**
  String get clipboardUnreadable;

  /// No description provided for @clipboardEmpty.
  ///
  /// In zh, this message translates to:
  /// **'剪贴板里没有可导入的文本'**
  String get clipboardEmpty;

  /// No description provided for @pasteBackupTitle.
  ///
  /// In zh, this message translates to:
  /// **'粘贴备份内容'**
  String get pasteBackupTitle;

  /// No description provided for @pasteBackupHint.
  ///
  /// In zh, this message translates to:
  /// **'把导出的 JSON 或 CSV 文本粘贴到这里'**
  String get pasteBackupHint;

  /// No description provided for @next.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get next;

  /// format 是 JSON 或 CSV
  ///
  /// In zh, this message translates to:
  /// **'检测到 {format} 备份'**
  String importDetected(String format);

  /// No description provided for @importMergeBody.
  ///
  /// In zh, this message translates to:
  /// **'导入会合并到现有数据：同名同分类的事项会合并，完全相同的记录会自动跳过。'**
  String get importMergeBody;

  /// 动词，确认导入的按钮
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In zh, this message translates to:
  /// **'导入完成'**
  String get importDone;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'好'**
  String get done;

  /// No description provided for @importItemsAdded.
  ///
  /// In zh, this message translates to:
  /// **'新增 {count} 个事项'**
  String importItemsAdded(int count);

  /// No description provided for @importRecordsAdded.
  ///
  /// In zh, this message translates to:
  /// **'导入 {count} 条记录'**
  String importRecordsAdded(int count);

  /// No description provided for @importRecordsSkipped.
  ///
  /// In zh, this message translates to:
  /// **'跳过 {count} 条重复或无效记录'**
  String importRecordsSkipped(int count);

  /// No description provided for @importFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败：{error}'**
  String importFailed(String error);

  /// No description provided for @backupIntro.
  ///
  /// In zh, this message translates to:
  /// **'所有数据只保存在这台设备上。导出一份备份，换机时再导入即可。'**
  String get backupIntro;

  /// No description provided for @exportSection.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get exportSection;

  /// No description provided for @importSection.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get importSection;

  /// No description provided for @fullBackup.
  ///
  /// In zh, this message translates to:
  /// **'完整备份'**
  String get fullBackup;

  /// No description provided for @fullBackupBody.
  ///
  /// In zh, this message translates to:
  /// **'包含全部事项、记录和照片，适合换机迁移。'**
  String get fullBackupBody;

  /// No description provided for @copyJson.
  ///
  /// In zh, this message translates to:
  /// **'复制 JSON'**
  String get copyJson;

  /// No description provided for @recommended.
  ///
  /// In zh, this message translates to:
  /// **'推荐'**
  String get recommended;

  /// No description provided for @tableData.
  ///
  /// In zh, this message translates to:
  /// **'表格数据'**
  String get tableData;

  /// No description provided for @tableDataBody.
  ///
  /// In zh, this message translates to:
  /// **'每条记录一行，可以用 Excel 或数字表格打开。'**
  String get tableDataBody;

  /// No description provided for @tableDataMeta.
  ///
  /// In zh, this message translates to:
  /// **'不含照片与空事项'**
  String get tableDataMeta;

  /// No description provided for @copyCsv.
  ///
  /// In zh, this message translates to:
  /// **'复制 CSV'**
  String get copyCsv;

  /// No description provided for @restoreFromClipboard.
  ///
  /// In zh, this message translates to:
  /// **'从剪贴板恢复'**
  String get restoreFromClipboard;

  /// No description provided for @restoreFromClipboardBody.
  ///
  /// In zh, this message translates to:
  /// **'支持 JSON 与 CSV，导入后自动合并'**
  String get restoreFromClipboardBody;

  /// No description provided for @importFromClipboard.
  ///
  /// In zh, this message translates to:
  /// **'从剪贴板导入'**
  String get importFromClipboard;

  /// No description provided for @pasteManually.
  ///
  /// In zh, this message translates to:
  /// **'手动粘贴'**
  String get pasteManually;

  /// No description provided for @importNote.
  ///
  /// In zh, this message translates to:
  /// **'同名同分类的事项会合并；完全相同的记录会跳过，不会重复。导入不会删除现有数据。'**
  String get importNote;

  /// No description provided for @backupAdvice.
  ///
  /// In zh, this message translates to:
  /// **'建议定期导出 JSON 备份，存到备忘录、网盘或电脑里。'**
  String get backupAdvice;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'事项'**
  String get csvHeaderItem;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'图标'**
  String get csvHeaderIcon;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get csvHeaderCategory;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'日期'**
  String get csvHeaderDate;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get csvHeaderNote;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'花费'**
  String get csvHeaderCost;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get csvHeaderLocation;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'评分'**
  String get csvHeaderRating;

  /// CSV 表头，不能包含逗号；导入时会识别所有语言的表头
  ///
  /// In zh, this message translates to:
  /// **'记录时间'**
  String get csvHeaderRecordedAt;

  /// No description provided for @importErrorEmpty.
  ///
  /// In zh, this message translates to:
  /// **'没有可导入的内容'**
  String get importErrorEmpty;

  /// No description provided for @importErrorInvalidJson.
  ///
  /// In zh, this message translates to:
  /// **'JSON 格式不正确，请确认整段内容都复制完整'**
  String get importErrorInvalidJson;

  /// No description provided for @importErrorNotObject.
  ///
  /// In zh, this message translates to:
  /// **'JSON 备份的顶层需要是一个对象'**
  String get importErrorNotObject;

  /// No description provided for @importErrorNewerVersion.
  ///
  /// In zh, this message translates to:
  /// **'备份来自更新的版本，请先升级「上次」'**
  String get importErrorNewerVersion;

  /// No description provided for @importErrorNoItems.
  ///
  /// In zh, this message translates to:
  /// **'备份里没有找到事项数据'**
  String get importErrorNoItems;

  /// No description provided for @importErrorInvalidItem.
  ///
  /// In zh, this message translates to:
  /// **'第 {index} 个事项的格式不正确'**
  String importErrorInvalidItem(int index);

  /// No description provided for @importErrorItemWithoutName.
  ///
  /// In zh, this message translates to:
  /// **'第 {index} 个事项缺少名称'**
  String importErrorItemWithoutName(int index);

  /// No description provided for @importErrorInvalidRecord.
  ///
  /// In zh, this message translates to:
  /// **'第 {index} 条记录的格式不正确'**
  String importErrorInvalidRecord(int index);

  /// No description provided for @importErrorInvalidRecordDate.
  ///
  /// In zh, this message translates to:
  /// **'第 {index} 条记录的日期不正确'**
  String importErrorInvalidRecordDate(int index);

  /// No description provided for @importErrorEmptyCsv.
  ///
  /// In zh, this message translates to:
  /// **'CSV 里没有内容'**
  String get importErrorEmptyCsv;

  /// item 与 date 是 csvHeaderItem 和 csvHeaderDate
  ///
  /// In zh, this message translates to:
  /// **'CSV 需要包含「{item}」和「{date}」两列'**
  String importErrorMissingColumns(String item, String date);

  /// No description provided for @importErrorInvalidRow.
  ///
  /// In zh, this message translates to:
  /// **'第 {index} 行缺少事项名称或日期不正确'**
  String importErrorInvalidRow(int index);

  /// No description provided for @importErrorNoCsvRecords.
  ///
  /// In zh, this message translates to:
  /// **'CSV 里没有可导入的记录'**
  String get importErrorNoCsvRecords;

  /// No description provided for @categoryPersonalCare.
  ///
  /// In zh, this message translates to:
  /// **'个人护理'**
  String get categoryPersonalCare;

  /// No description provided for @categoryHealth.
  ///
  /// In zh, this message translates to:
  /// **'健康'**
  String get categoryHealth;

  /// No description provided for @categoryEntertainment.
  ///
  /// In zh, this message translates to:
  /// **'娱乐'**
  String get categoryEntertainment;

  /// No description provided for @categorySocial.
  ///
  /// In zh, this message translates to:
  /// **'社交'**
  String get categorySocial;

  /// No description provided for @categoryHousework.
  ///
  /// In zh, this message translates to:
  /// **'家务'**
  String get categoryHousework;

  /// No description provided for @categoryShopping.
  ///
  /// In zh, this message translates to:
  /// **'购物'**
  String get categoryShopping;

  /// No description provided for @categoryOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get categoryOther;

  /// No description provided for @emojiNameHaircut.
  ///
  /// In zh, this message translates to:
  /// **'理发'**
  String get emojiNameHaircut;

  /// No description provided for @emojiNameTeethCleaning.
  ///
  /// In zh, this message translates to:
  /// **'洗牙'**
  String get emojiNameTeethCleaning;

  /// No description provided for @emojiNameTravel.
  ///
  /// In zh, this message translates to:
  /// **'旅行'**
  String get emojiNameTravel;

  /// No description provided for @emojiNameMovie.
  ///
  /// In zh, this message translates to:
  /// **'看电影'**
  String get emojiNameMovie;

  /// No description provided for @emojiNameBigMeal.
  ///
  /// In zh, this message translates to:
  /// **'吃大餐'**
  String get emojiNameBigMeal;

  /// No description provided for @emojiNameChangeSheets.
  ///
  /// In zh, this message translates to:
  /// **'换床单'**
  String get emojiNameChangeSheets;

  /// No description provided for @emojiNameDeepClean.
  ///
  /// In zh, this message translates to:
  /// **'大扫除'**
  String get emojiNameDeepClean;

  /// No description provided for @emojiNameCallParents.
  ///
  /// In zh, this message translates to:
  /// **'给父母打电话'**
  String get emojiNameCallParents;

  /// No description provided for @emojiNameFriends.
  ///
  /// In zh, this message translates to:
  /// **'朋友聚会'**
  String get emojiNameFriends;

  /// No description provided for @emojiNameBuyClothes.
  ///
  /// In zh, this message translates to:
  /// **'买衣服'**
  String get emojiNameBuyClothes;

  /// No description provided for @emojiNameCheckup.
  ///
  /// In zh, this message translates to:
  /// **'体检'**
  String get emojiNameCheckup;

  /// No description provided for @emojiNameDonateBlood.
  ///
  /// In zh, this message translates to:
  /// **'献血'**
  String get emojiNameDonateBlood;

  /// No description provided for @emojiNameRun.
  ///
  /// In zh, this message translates to:
  /// **'跑步'**
  String get emojiNameRun;

  /// No description provided for @emojiNameRead.
  ///
  /// In zh, this message translates to:
  /// **'看书'**
  String get emojiNameRead;

  /// No description provided for @emojiNamePlayGames.
  ///
  /// In zh, this message translates to:
  /// **'打游戏'**
  String get emojiNamePlayGames;

  /// No description provided for @emojiNameMusic.
  ///
  /// In zh, this message translates to:
  /// **'听音乐'**
  String get emojiNameMusic;

  /// No description provided for @emojiNameWalkDog.
  ///
  /// In zh, this message translates to:
  /// **'遛狗'**
  String get emojiNameWalkDog;

  /// No description provided for @emojiNameFeedCat.
  ///
  /// In zh, this message translates to:
  /// **'喂猫'**
  String get emojiNameFeedCat;

  /// No description provided for @emojiNameWaterPlants.
  ///
  /// In zh, this message translates to:
  /// **'浇花'**
  String get emojiNameWaterPlants;

  /// No description provided for @emojiNameCoffee.
  ///
  /// In zh, this message translates to:
  /// **'喝咖啡'**
  String get emojiNameCoffee;

  /// No description provided for @emojiNameDessert.
  ///
  /// In zh, this message translates to:
  /// **'吃甜点'**
  String get emojiNameDessert;

  /// No description provided for @emojiNameGroceries.
  ///
  /// In zh, this message translates to:
  /// **'逛超市'**
  String get emojiNameGroceries;

  /// No description provided for @emojiNameLaundry.
  ///
  /// In zh, this message translates to:
  /// **'洗衣服'**
  String get emojiNameLaundry;

  /// No description provided for @emojiNameShower.
  ///
  /// In zh, this message translates to:
  /// **'洗澡'**
  String get emojiNameShower;

  /// No description provided for @emojiNameMedicine.
  ///
  /// In zh, this message translates to:
  /// **'吃药'**
  String get emojiNameMedicine;

  /// No description provided for @emojiNameSwim.
  ///
  /// In zh, this message translates to:
  /// **'游泳'**
  String get emojiNameSwim;

  /// No description provided for @emojiNameHike.
  ///
  /// In zh, this message translates to:
  /// **'爬山'**
  String get emojiNameHike;

  /// No description provided for @emojiNamePaint.
  ///
  /// In zh, this message translates to:
  /// **'画画'**
  String get emojiNamePaint;

  /// No description provided for @emojiNameBirthday.
  ///
  /// In zh, this message translates to:
  /// **'过生日'**
  String get emojiNameBirthday;

  /// No description provided for @emojiNamePackage.
  ///
  /// In zh, this message translates to:
  /// **'收快递'**
  String get emojiNamePackage;

  /// No description provided for @emojiNamePack.
  ///
  /// In zh, this message translates to:
  /// **'收拾行李'**
  String get emojiNamePack;

  /// No description provided for @emojiNameWashCar.
  ///
  /// In zh, this message translates to:
  /// **'洗车'**
  String get emojiNameWashCar;

  /// No description provided for @emojiNamePodcast.
  ///
  /// In zh, this message translates to:
  /// **'听播客'**
  String get emojiNamePodcast;

  /// No description provided for @emojiNamePhotos.
  ///
  /// In zh, this message translates to:
  /// **'拍照'**
  String get emojiNamePhotos;

  /// No description provided for @emojiNameToothbrush.
  ///
  /// In zh, this message translates to:
  /// **'换牙刷'**
  String get emojiNameToothbrush;

  /// No description provided for @emojiNameSkincare.
  ///
  /// In zh, this message translates to:
  /// **'护肤'**
  String get emojiNameSkincare;

  /// No description provided for @emojiNameManicure.
  ///
  /// In zh, this message translates to:
  /// **'做美甲'**
  String get emojiNameManicure;

  /// No description provided for @emojiNameSleepEarly.
  ///
  /// In zh, this message translates to:
  /// **'早睡'**
  String get emojiNameSleepEarly;

  /// No description provided for @emojiNameTidyRoom.
  ///
  /// In zh, this message translates to:
  /// **'整理房间'**
  String get emojiNameTidyRoom;

  /// No description provided for @emojiNameAnniversary.
  ///
  /// In zh, this message translates to:
  /// **'纪念日'**
  String get emojiNameAnniversary;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
