// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '上次';

  @override
  String get languageName => '简体中文';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get close => '关闭';

  @override
  String get save => '保存';

  @override
  String get add => '添加';

  @override
  String get delete => '删除';

  @override
  String get remove => '移除';

  @override
  String get clear => '清空';

  @override
  String get undo => '撤销';

  @override
  String get restore => '恢复';

  @override
  String get optional => '可选';

  @override
  String get today => '今天';

  @override
  String get yesterday => '昨天';

  @override
  String get dayBeforeYesterday => '前天';

  @override
  String daysCount(int days) {
    return '$days 天';
  }

  @override
  String daysUnit(int days) {
    return '天';
  }

  @override
  String daysCompact(int days) {
    return '$days天';
  }

  @override
  String timesCount(int count) {
    return '$count 次';
  }

  @override
  String itemsCount(int count) {
    return '$count 件';
  }

  @override
  String recordsCount(int count) {
    return '$count 条';
  }

  @override
  String itemsAndRecords(int items, int records) {
    return '$items 个事项 · $records 条记录';
  }

  @override
  String monthDayWeekday(DateTime date, DateTime weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat weekdayDateFormat = intl.DateFormat.E(localeName);
    final String weekdayString = weekdayDateFormat.format(weekday);

    return '$dateString · $weekdayString';
  }

  @override
  String fullDateWeekday(DateTime date, DateTime weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat weekdayDateFormat = intl.DateFormat.E(localeName);
    final String weekdayString = weekdayDateFormat.format(weekday);

    return '$dateString · $weekdayString';
  }

  @override
  String shortDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat('M.d', localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String weekdayNarrow(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat('ccccc', localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String monthShort(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString';
  }

  @override
  String predictionInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '大约 $days 天后',
      one: '大约明天',
      zero: '大约今天',
    );
    return '$_temp0';
  }

  @override
  String get predictionPassed => '已到预计时间';

  @override
  String get homeTagline => '记录偶尔，看见节奏';

  @override
  String homeProgress(int recorded, int total) {
    return '$recorded/$total 件事有记录';
  }

  @override
  String get newItem => '新建事项';

  @override
  String get moreActions => '更多';

  @override
  String get yearReview => '年度回顾';

  @override
  String get yearReviewMenuBody => '年度报告与生活热力图';

  @override
  String get dataBackup => '数据备份';

  @override
  String get dataBackupMenuBody => '导出 / 导入 CSV 与 JSON';

  @override
  String get archivedItems => '已归档事项';

  @override
  String archivedItemsCount(int count) {
    return '共 $count 件';
  }

  @override
  String get sortLongest => '最久没做';

  @override
  String get sortDueSoon => '即将到期';

  @override
  String get sortCategory => '按分类';

  @override
  String get recordToday => '记录今天';

  @override
  String recordedForToday(String name) {
    return '已记录「$name」· 今天';
  }

  @override
  String alreadyRecordedToday(String name) {
    return '今天已经记录过「$name」';
  }

  @override
  String get recordAgain => '再记一次';

  @override
  String get homeEmptyTitle => '从一次记录开始';

  @override
  String get homeEmptyBody => '选几件偶尔会做的事，之后一键记录。\n你的数据只留在这台设备上。';

  @override
  String get startFromTemplates => '从模板开始';

  @override
  String get createOwnItem => '自己创建一件事';

  @override
  String get presetSheetTitle => '挑几件你会在意的事';

  @override
  String get presetSheetBody => '已自动带上合适的分类和期望间隔，之后都可以修改。';

  @override
  String presetMeta(int days, String category) {
    return '约 $days 天 · $category';
  }

  @override
  String get chooseTemplates => '选择模板';

  @override
  String addItemsCount(int count) {
    return '添加 $count 个事项';
  }

  @override
  String get cardNoRecords => '还没有记录过';

  @override
  String get cardFirstRecord => '第一次记录 · 再记一次看节奏';

  @override
  String cardAverage(int days) {
    return '平均 $days 天';
  }

  @override
  String cardThisYear(int count) {
    return '今年 $count 次';
  }

  @override
  String cardTotal(int count) {
    return '共 $count 次';
  }

  @override
  String nextExpected(DateTime date, String hint) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '预计下次 $dateString · $hint';
  }

  @override
  String get justRecorded => '刚刚记录';

  @override
  String get record => '记录';

  @override
  String get recorded => '已记录';

  @override
  String get notStarted => '还没开始';

  @override
  String get statusHidden => '只看记录，不设状态';

  @override
  String get statusNone => '还没记录';

  @override
  String get statusFresh => '刚刚开始';

  @override
  String get statusOnTrack => '在节奏里';

  @override
  String get statusDue => '差不多到时间了';

  @override
  String get statusOverdue => '有阵子没记录了';

  @override
  String get itemNotFound => '这件事已经不存在了';

  @override
  String get editItem => '编辑事项';

  @override
  String get restoreItem => '恢复事项';

  @override
  String get archiveItem => '归档事项';

  @override
  String get deleteItem => '删除事项';

  @override
  String daysPassed(int days) {
    return '已过 $days 天';
  }

  @override
  String referenceExpectedAndAverage(int expected, int average) {
    return '期望 $expected 天 · 平均 $average 天';
  }

  @override
  String referenceExpected(int days) {
    return '期望间隔 $days 天';
  }

  @override
  String referenceAverage(int days) {
    return '平常间隔约 $days 天';
  }

  @override
  String get intervalTrend => '间隔变化';

  @override
  String get intervalTrendBody => '两次记录之间隔了多久';

  @override
  String get intervalNeedsOneMore => '再记录一次，就能画出间隔曲线';

  @override
  String get intervalNeedsThree => '记录 3 次后，这里会出现你的节奏曲线';

  @override
  String get distribution => '记录分布';

  @override
  String get distributionLast12Months => '最近 12 个月';

  @override
  String get distributionByYear => '按年份';

  @override
  String get distributionEmpty => '有记录之后，这里会显示分布';

  @override
  String get byMonth => '按月';

  @override
  String get byYear => '按年';

  @override
  String get timeline => '时间轴';

  @override
  String get noRecordsYet => '还没有记录';

  @override
  String get timelineEmptyBody => '记录或补录第一次，时间轴会从这里开始。';

  @override
  String get addPastRecord => '补录一次';

  @override
  String get addPast => '补录';

  @override
  String itemArchived(String name) {
    return '已归档「$name」';
  }

  @override
  String get deleteItemTitle => '删除这件事？';

  @override
  String deleteItemBody(String name) {
    return '「$name」和它的全部记录都会被删除，无法恢复。';
  }

  @override
  String totalRecords(int count) {
    return '共 $count 次记录';
  }

  @override
  String get sinceLastTime => '距上次';

  @override
  String lastTimeOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '上次 $dateString';
  }

  @override
  String expectedOn(DateTime date, String hint) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '预计 $dateString · $hint';
  }

  @override
  String get stats => '数据';

  @override
  String get statsBody => '来自每一次记录';

  @override
  String get statTotal => '总次数';

  @override
  String get statAverage => '平均间隔';

  @override
  String get statShortest => '最短间隔';

  @override
  String get statLongest => '最长间隔';

  @override
  String get thisYear => '今年';

  @override
  String get totalCost => '总花费';

  @override
  String get statsNeedOneMore => '再记录一次，就能看到平均间隔。';

  @override
  String get trendFaster => '越来越频繁';

  @override
  String get trendSlower => '间隔在变长';

  @override
  String get trendSteady => '节奏稳定';

  @override
  String get nameRequired => '给这件事起个名字吧';

  @override
  String get expectedDaysInvalid => '期望间隔请填 1–3650 之间的整数';

  @override
  String get itemNameHint => '这件事叫什么？比如「理发」';

  @override
  String get icon => '图标';

  @override
  String get color => '颜色';

  @override
  String get category => '分类';

  @override
  String get custom => '自定义';

  @override
  String get customCategory => '自定义分类';

  @override
  String get customCategoryHint => '例如：毛孩子';

  @override
  String get expectedInterval => '期望间隔';

  @override
  String get expectedIntervalBody => '用来判断节奏，不是硬性提醒';

  @override
  String get showRhythmColor => '显示节奏颜色';

  @override
  String get showRhythmColorBody => '关掉后只记录，不给这件事上色';

  @override
  String get deleteThisItem => '删除这件事';

  @override
  String get restoreDefaultIcons => '恢复默认图标';

  @override
  String get defaultIconsRestored => '默认图标已恢复';

  @override
  String get removeIconTitle => '移除这个图标？';

  @override
  String removeBuiltInIconBody(String emoji) {
    return '「$emoji」不再出现在候选里，已经用它的事项不受影响；之后可以点「恢复默认图标」找回。';
  }

  @override
  String removeCustomIconBody(String emoji) {
    return '「$emoji」不再出现在候选里，已经用它的事项不受影响。';
  }

  @override
  String iconRemoved(String emoji) {
    return '已移除 $emoji';
  }

  @override
  String get iconPickerHint => '长按图标可移除（内置图标移除后能找回）；再点一次已选的图标就不使用图标';

  @override
  String get noIcon => '不使用图标';

  @override
  String get longPressToRemove => '长按可移除';

  @override
  String get addCustomIcon => '添加自定义图标';

  @override
  String get customIconBody => '用系统的 emoji 键盘输入，或粘贴一个 emoji。';

  @override
  String get customIconHint => '例如 🎹';

  @override
  String get customIconInvalid => '请只输入一个 emoji 图标';

  @override
  String get customIconSuggestions => '也可以直接选一个：';

  @override
  String get newRecord => '记录一次';

  @override
  String get editRecord => '编辑记录';

  @override
  String get deleteRecord => '删除记录';

  @override
  String get deleteRecordTitle => '删除这条记录？';

  @override
  String get deleteRecordBody => '删除后无法恢复。';

  @override
  String get pickRecordDate => '选择记录日期';

  @override
  String get date => '日期';

  @override
  String get note => '备注';

  @override
  String get noteHint => '记点什么…（可选）';

  @override
  String get cost => '花费';

  @override
  String get costInvalid => '花费请填一个数字，比如 48';

  @override
  String get location => '地点';

  @override
  String get feeling => '这次感受';

  @override
  String get photo => '照片';

  @override
  String get addPhoto => '添加照片';

  @override
  String get changePhoto => '换一张';

  @override
  String get photoTooLarge => '图片有点大，换一张试试';

  @override
  String get photoReadFailed => '没能读取这张照片';

  @override
  String get saveRecord => '保存记录';

  @override
  String get saveChanges => '保存修改';

  @override
  String get archived => '已归档';

  @override
  String get archivedEmptyTitle => '还没有归档的事项';

  @override
  String get archivedEmptyBody => '在事项详情里，可以把不想看到的事先归档。';

  @override
  String itemRestored(String name) {
    return '已恢复「$name」';
  }

  @override
  String get monthlyRhythm => '月度节奏';

  @override
  String busiestMonth(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat('M 月', localeName);
    final String monthString = monthDateFormat.format(month);

    return '记录最多的是 $monthString';
  }

  @override
  String get monthlyRhythmBody => '按月份看记录分布';

  @override
  String get lifeHeatmap => '生活热力图';

  @override
  String heatmapActiveDays(int count) {
    return '$count 天有记录';
  }

  @override
  String get heatmapLoadFailed => '热力图加载失败';

  @override
  String get heatmapLess => '少';

  @override
  String get heatmapMore => '多';

  @override
  String get compareNoPrevious => '去年还没有记录';

  @override
  String get compareSame => '和去年一样多';

  @override
  String compareMore(int count) {
    return '比去年多 $count 次';
  }

  @override
  String compareFewer(int count) {
    return '比去年少 $count 次';
  }

  @override
  String get yearHeroEmpty => '这一年还没有记录，留给下次开始。';

  @override
  String yearHeroSummary(int count, int days) {
    return '这一年，你记录了 $count 次，走过 $days 天。';
  }

  @override
  String yearHeroBusiestMonth(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat('M 月', localeName);
    final String monthString = monthDateFormat.format(month);

    return '最常记录是 $monthString';
  }

  @override
  String get metricRecords => '记录次数';

  @override
  String get metricActiveDays => '活跃天数';

  @override
  String get metricItems => '涉及事项';

  @override
  String get ranking => '年度榜单';

  @override
  String get rankingBody => '按记录次数排序';

  @override
  String rankingCount(int count) {
    return '$count 件事';
  }

  @override
  String spent(String amount) {
    return '花费 $amount';
  }

  @override
  String yearEmptyTitle(int year) {
    return '$year 年还没有记录';
  }

  @override
  String get yearEmptySwitch => '切换到其他年份，或回到首页记录一次。';

  @override
  String get yearEmptyFirst => '记录几次之后，这里会长出你的年度报告和热力图。';

  @override
  String get jsonBackup => 'JSON 备份';

  @override
  String get csvTable => 'CSV 表格';

  @override
  String charactersCount(int count) {
    return '$count 字符';
  }

  @override
  String copied(String label, String size) {
    return '$label 已复制 · $size';
  }

  @override
  String manualCopyTitle(String label) {
    return '$label · 手动复制';
  }

  @override
  String get manualCopyBody => '自动复制没有成功，请全选下面的内容后手动复制。';

  @override
  String get clipboardUnreadable => '无法读取剪贴板，请改为手动粘贴';

  @override
  String get clipboardEmpty => '剪贴板里没有可导入的文本';

  @override
  String get pasteBackupTitle => '粘贴备份内容';

  @override
  String get pasteBackupHint => '把导出的 JSON 或 CSV 文本粘贴到这里';

  @override
  String get next => '下一步';

  @override
  String importDetected(String format) {
    return '检测到 $format 备份';
  }

  @override
  String get importMergeBody => '导入会合并到现有数据：同名同分类的事项会合并，完全相同的记录会自动跳过。';

  @override
  String get importAction => '导入';

  @override
  String get importDone => '导入完成';

  @override
  String get done => '好';

  @override
  String importItemsAdded(int count) {
    return '新增 $count 个事项';
  }

  @override
  String importRecordsAdded(int count) {
    return '导入 $count 条记录';
  }

  @override
  String importRecordsSkipped(int count) {
    return '跳过 $count 条重复或无效记录';
  }

  @override
  String importFailed(String error) {
    return '导入失败：$error';
  }

  @override
  String get backupIntro => '所有数据只保存在这台设备上。导出一份备份，换机时再导入即可。';

  @override
  String get exportSection => '导出';

  @override
  String get importSection => '导入';

  @override
  String get fullBackup => '完整备份';

  @override
  String get fullBackupBody => '包含全部事项、记录和照片，适合换机迁移。';

  @override
  String get copyJson => '复制 JSON';

  @override
  String get recommended => '推荐';

  @override
  String get tableData => '表格数据';

  @override
  String get tableDataBody => '每条记录一行，可以用 Excel 或数字表格打开。';

  @override
  String get tableDataMeta => '不含照片与空事项';

  @override
  String get copyCsv => '复制 CSV';

  @override
  String get restoreFromClipboard => '从剪贴板恢复';

  @override
  String get restoreFromClipboardBody => '支持 JSON 与 CSV，导入后自动合并';

  @override
  String get importFromClipboard => '从剪贴板导入';

  @override
  String get pasteManually => '手动粘贴';

  @override
  String get importNote => '同名同分类的事项会合并；完全相同的记录会跳过，不会重复。导入不会删除现有数据。';

  @override
  String get backupAdvice => '建议定期导出 JSON 备份，存到备忘录、网盘或电脑里。';

  @override
  String get csvHeaderItem => '事项';

  @override
  String get csvHeaderIcon => '图标';

  @override
  String get csvHeaderCategory => '分类';

  @override
  String get csvHeaderDate => '日期';

  @override
  String get csvHeaderNote => '备注';

  @override
  String get csvHeaderCost => '花费';

  @override
  String get csvHeaderLocation => '地点';

  @override
  String get csvHeaderRating => '评分';

  @override
  String get csvHeaderRecordedAt => '记录时间';

  @override
  String get importErrorEmpty => '没有可导入的内容';

  @override
  String get importErrorInvalidJson => 'JSON 格式不正确，请确认整段内容都复制完整';

  @override
  String get importErrorNotObject => 'JSON 备份的顶层需要是一个对象';

  @override
  String get importErrorNewerVersion => '备份来自更新的版本，请先升级「上次」';

  @override
  String get importErrorNoItems => '备份里没有找到事项数据';

  @override
  String importErrorInvalidItem(int index) {
    return '第 $index 个事项的格式不正确';
  }

  @override
  String importErrorItemWithoutName(int index) {
    return '第 $index 个事项缺少名称';
  }

  @override
  String importErrorInvalidRecord(int index) {
    return '第 $index 条记录的格式不正确';
  }

  @override
  String importErrorInvalidRecordDate(int index) {
    return '第 $index 条记录的日期不正确';
  }

  @override
  String get importErrorEmptyCsv => 'CSV 里没有内容';

  @override
  String importErrorMissingColumns(String item, String date) {
    return 'CSV 需要包含「$item」和「$date」两列';
  }

  @override
  String importErrorInvalidRow(int index) {
    return '第 $index 行缺少事项名称或日期不正确';
  }

  @override
  String get importErrorNoCsvRecords => 'CSV 里没有可导入的记录';

  @override
  String get categoryPersonalCare => '个人护理';

  @override
  String get categoryHealth => '健康';

  @override
  String get categoryEntertainment => '娱乐';

  @override
  String get categorySocial => '社交';

  @override
  String get categoryHousework => '家务';

  @override
  String get categoryShopping => '购物';

  @override
  String get categoryOther => '其他';

  @override
  String get emojiNameHaircut => '理发';

  @override
  String get emojiNameTeethCleaning => '洗牙';

  @override
  String get emojiNameTravel => '旅行';

  @override
  String get emojiNameMovie => '看电影';

  @override
  String get emojiNameBigMeal => '吃大餐';

  @override
  String get emojiNameChangeSheets => '换床单';

  @override
  String get emojiNameDeepClean => '大扫除';

  @override
  String get emojiNameCallParents => '给父母打电话';

  @override
  String get emojiNameFriends => '朋友聚会';

  @override
  String get emojiNameBuyClothes => '买衣服';

  @override
  String get emojiNameCheckup => '体检';

  @override
  String get emojiNameDonateBlood => '献血';

  @override
  String get emojiNameRun => '跑步';

  @override
  String get emojiNameRead => '看书';

  @override
  String get emojiNamePlayGames => '打游戏';

  @override
  String get emojiNameMusic => '听音乐';

  @override
  String get emojiNameWalkDog => '遛狗';

  @override
  String get emojiNameFeedCat => '喂猫';

  @override
  String get emojiNameWaterPlants => '浇花';

  @override
  String get emojiNameCoffee => '喝咖啡';

  @override
  String get emojiNameDessert => '吃甜点';

  @override
  String get emojiNameGroceries => '逛超市';

  @override
  String get emojiNameLaundry => '洗衣服';

  @override
  String get emojiNameShower => '洗澡';

  @override
  String get emojiNameMedicine => '吃药';

  @override
  String get emojiNameSwim => '游泳';

  @override
  String get emojiNameHike => '爬山';

  @override
  String get emojiNamePaint => '画画';

  @override
  String get emojiNameBirthday => '过生日';

  @override
  String get emojiNamePackage => '收快递';

  @override
  String get emojiNamePack => '收拾行李';

  @override
  String get emojiNameWashCar => '洗车';

  @override
  String get emojiNamePodcast => '听播客';

  @override
  String get emojiNamePhotos => '拍照';

  @override
  String get emojiNameToothbrush => '换牙刷';

  @override
  String get emojiNameSkincare => '护肤';

  @override
  String get emojiNameManicure => '做美甲';

  @override
  String get emojiNameSleepEarly => '早睡';

  @override
  String get emojiNameTidyRoom => '整理房间';

  @override
  String get emojiNameAnniversary => '纪念日';
}
