// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Last Time';

  @override
  String get languageName => 'English';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'OK';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get clear => 'Clear';

  @override
  String get undo => 'Undo';

  @override
  String get restore => 'Restore';

  @override
  String get optional => 'Optional';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get dayBeforeYesterday => '2 days ago';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String daysUnit(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String daysCompact(int days) {
    return '${days}d';
  }

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String recordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String itemsAndRecords(int items, int records) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items items',
      one: '1 item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      records,
      locale: localeName,
      other: '$records records',
      one: '1 record',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String monthDayWeekday(DateTime date, DateTime weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat weekdayDateFormat = intl.DateFormat.E(localeName);
    final String weekdayString = weekdayDateFormat.format(weekday);

    return '$weekdayString, $dateString';
  }

  @override
  String fullDateWeekday(DateTime date, DateTime weekday) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat weekdayDateFormat = intl.DateFormat.E(localeName);
    final String weekdayString = weekdayDateFormat.format(weekday);

    return '$weekdayString, $dateString';
  }

  @override
  String shortDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.Md(localeName);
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
      other: 'in about $days days',
      one: 'around tomorrow',
      zero: 'around today',
    );
    return '$_temp0';
  }

  @override
  String get predictionPassed => 'due now';

  @override
  String get homeTagline => 'Track the occasional, see your rhythm';

  @override
  String homeProgress(int recorded, int total) {
    return '$recorded/$total items recorded';
  }

  @override
  String get newItem => 'New item';

  @override
  String get moreActions => 'More';

  @override
  String get yearReview => 'Year in review';

  @override
  String get yearReviewMenuBody => 'Yearly report and life heatmap';

  @override
  String get dataBackup => 'Data backup';

  @override
  String get dataBackupMenuBody => 'Export / import CSV and JSON';

  @override
  String get archivedItems => 'Archived items';

  @override
  String archivedItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get sortLongest => 'Longest';

  @override
  String get sortDueSoon => 'Due soon';

  @override
  String get sortCategory => 'Category';

  @override
  String get recordToday => 'Record today';

  @override
  String recordedForToday(String name) {
    return 'Recorded “$name” · today';
  }

  @override
  String alreadyRecordedToday(String name) {
    return '“$name” is already recorded today';
  }

  @override
  String get recordAgain => 'Record again';

  @override
  String get homeEmptyTitle => 'Start with one record';

  @override
  String get homeEmptyBody =>
      'Pick a few things you do now and then,\nand record them with one tap.\nYour data stays on this device.';

  @override
  String get startFromTemplates => 'Start from templates';

  @override
  String get createOwnItem => 'Create my own';

  @override
  String get presetSheetTitle => 'Pick what matters to you';

  @override
  String get presetSheetBody =>
      'Each comes with a category and an expected interval. You can change them later.';

  @override
  String presetMeta(int days, String category) {
    return '~$days days · $category';
  }

  @override
  String get chooseTemplates => 'Choose templates';

  @override
  String addItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Add $_temp0';
  }

  @override
  String get cardNoRecords => 'No records yet';

  @override
  String get cardFirstRecord => 'First record · add another';

  @override
  String cardAverage(int days) {
    return 'Avg ${days}d';
  }

  @override
  String cardThisYear(int count) {
    return '$count this year';
  }

  @override
  String cardTotal(int count) {
    return '$count in total';
  }

  @override
  String nextExpected(DateTime date, String hint) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Next $dateString · $hint';
  }

  @override
  String get justRecorded => 'Just recorded';

  @override
  String get record => 'Record';

  @override
  String get recorded => 'Recorded';

  @override
  String get notStarted => 'Not started';

  @override
  String get statusHidden => 'Records only, no status';

  @override
  String get statusNone => 'No records';

  @override
  String get statusFresh => 'Just started';

  @override
  String get statusOnTrack => 'On track';

  @override
  String get statusDue => 'About time';

  @override
  String get statusOverdue => 'It’s been a while';

  @override
  String get itemNotFound => 'This item no longer exists';

  @override
  String get editItem => 'Edit item';

  @override
  String get restoreItem => 'Restore item';

  @override
  String get archiveItem => 'Archive item';

  @override
  String get deleteItem => 'Delete item';

  @override
  String daysPassed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days passed',
      one: '1 day passed',
    );
    return '$_temp0';
  }

  @override
  String referenceExpectedAndAverage(int expected, int average) {
    return 'Expected ${expected}d · average ${average}d';
  }

  @override
  String referenceExpected(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: 'day',
    );
    return 'Expected every $_temp0';
  }

  @override
  String referenceAverage(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: 'day',
    );
    return 'Usually every $_temp0';
  }

  @override
  String get intervalTrend => 'Interval trend';

  @override
  String get intervalTrendBody => 'Time between records';

  @override
  String get intervalNeedsOneMore =>
      'Record once more to draw your interval curve';

  @override
  String get intervalNeedsThree =>
      'Your rhythm curve appears here after 3 records';

  @override
  String get distribution => 'Distribution';

  @override
  String get distributionLast12Months => 'Last 12 months';

  @override
  String get distributionByYear => 'By year';

  @override
  String get distributionEmpty =>
      'The distribution appears here once you have records';

  @override
  String get byMonth => 'Monthly';

  @override
  String get byYear => 'Yearly';

  @override
  String get timeline => 'Timeline';

  @override
  String get noRecordsYet => 'No records yet';

  @override
  String get timelineEmptyBody =>
      'Record the first time, today or on a past date, and your timeline starts here.';

  @override
  String get addPastRecord => 'Add a past record';

  @override
  String get addPast => 'Add past';

  @override
  String itemArchived(String name) {
    return 'Archived “$name”';
  }

  @override
  String get deleteItemTitle => 'Delete this item?';

  @override
  String deleteItemBody(String name) {
    return '“$name” and all of its records will be deleted. This can’t be undone.';
  }

  @override
  String totalRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return '$_temp0';
  }

  @override
  String get sinceLastTime => 'Since last time';

  @override
  String lastTimeOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Last $dateString';
  }

  @override
  String expectedOn(DateTime date, String hint) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Next $dateString · $hint';
  }

  @override
  String get stats => 'Stats';

  @override
  String get statsBody => 'From every record';

  @override
  String get statTotal => 'Total';

  @override
  String get statAverage => 'Avg interval';

  @override
  String get statShortest => 'Shortest';

  @override
  String get statLongest => 'Longest';

  @override
  String get thisYear => 'This year';

  @override
  String get totalCost => 'Total spent';

  @override
  String get statsNeedOneMore =>
      'Record once more to see your average interval.';

  @override
  String get trendFaster => 'More frequent';

  @override
  String get trendSlower => 'Slowing down';

  @override
  String get trendSteady => 'Steady';

  @override
  String get nameRequired => 'Give this item a name';

  @override
  String get expectedDaysInvalid =>
      'Expected interval must be a whole number from 1 to 3650';

  @override
  String get itemNameHint => 'What is it? e.g. Haircut';

  @override
  String get icon => 'Icon';

  @override
  String get color => 'Color';

  @override
  String get category => 'Category';

  @override
  String get custom => 'Custom';

  @override
  String get customCategory => 'Custom category';

  @override
  String get customCategoryHint => 'e.g. Pets';

  @override
  String get expectedInterval => 'Expected interval';

  @override
  String get expectedIntervalBody =>
      'Used to judge your rhythm, not as a reminder';

  @override
  String get showRhythmColor => 'Show rhythm color';

  @override
  String get showRhythmColorBody =>
      'When off, records are kept without a status color';

  @override
  String get deleteThisItem => 'Delete this item';

  @override
  String get restoreDefaultIcons => 'Restore default icons';

  @override
  String get defaultIconsRestored => 'Default icons restored';

  @override
  String get removeIconTitle => 'Remove this icon?';

  @override
  String removeBuiltInIconBody(String emoji) {
    return '$emoji will no longer be suggested. Items already using it are not affected. You can bring it back with “Restore default icons”.';
  }

  @override
  String removeCustomIconBody(String emoji) {
    return '$emoji will no longer be suggested. Items already using it are not affected.';
  }

  @override
  String iconRemoved(String emoji) {
    return 'Removed $emoji';
  }

  @override
  String get iconPickerHint =>
      'Long-press an icon to remove it (built-in icons can be restored). Tap the selected icon again to use no icon.';

  @override
  String get noIcon => 'No icon';

  @override
  String get longPressToRemove => 'Long-press to remove';

  @override
  String get addCustomIcon => 'Add custom icon';

  @override
  String get customIconBody =>
      'Type one with the emoji keyboard, or paste an emoji.';

  @override
  String get customIconHint => 'e.g. 🎹';

  @override
  String get customIconInvalid => 'Enter a single emoji';

  @override
  String get customIconSuggestions => 'Or pick one:';

  @override
  String get newRecord => 'New record';

  @override
  String get editRecord => 'Edit record';

  @override
  String get deleteRecord => 'Delete record';

  @override
  String get deleteRecordTitle => 'Delete this record?';

  @override
  String get deleteRecordBody => 'This can’t be undone.';

  @override
  String get pickRecordDate => 'Select record date';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'Write something… (optional)';

  @override
  String get cost => 'Cost';

  @override
  String get costInvalid => 'Cost must be a number, e.g. 48';

  @override
  String get location => 'Location';

  @override
  String get feeling => 'How was it?';

  @override
  String get photo => 'Photo';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoTooLarge => 'That photo is too large. Try another one.';

  @override
  String get photoReadFailed => 'Couldn’t read that photo';

  @override
  String get saveRecord => 'Save record';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get archived => 'Archived';

  @override
  String get archivedEmptyTitle => 'No archived items';

  @override
  String get archivedEmptyBody =>
      'Archive items you don’t want to see from their detail page.';

  @override
  String itemRestored(String name) {
    return 'Restored “$name”';
  }

  @override
  String get monthlyRhythm => 'Monthly rhythm';

  @override
  String busiestMonth(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString had the most records';
  }

  @override
  String get monthlyRhythmBody => 'Records by month';

  @override
  String get lifeHeatmap => 'Life heatmap';

  @override
  String heatmapActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days with records',
      one: '1 day with records',
    );
    return '$_temp0';
  }

  @override
  String get heatmapLoadFailed => 'Couldn’t load the heatmap';

  @override
  String get heatmapLess => 'Less';

  @override
  String get heatmapMore => 'More';

  @override
  String get compareNoPrevious => 'No records last year';

  @override
  String get compareSame => 'Same as last year';

  @override
  String compareMore(int count) {
    return '$count more than last year';
  }

  @override
  String compareFewer(int count) {
    return '$count fewer than last year';
  }

  @override
  String get yearHeroEmpty =>
      'No records this year yet. Leave it for next time.';

  @override
  String yearHeroSummary(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'You made $_temp0 on $_temp1 this year.';
  }

  @override
  String yearHeroBusiestMonth(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.MMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return 'Busiest month: $monthString';
  }

  @override
  String get metricRecords => 'Records';

  @override
  String get metricActiveDays => 'Active days';

  @override
  String get metricItems => 'Items';

  @override
  String get ranking => 'Top items';

  @override
  String get rankingBody => 'Sorted by number of records';

  @override
  String rankingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String spent(String amount) {
    return 'Spent $amount';
  }

  @override
  String yearEmptyTitle(int year) {
    return 'No records in $year';
  }

  @override
  String get yearEmptySwitch =>
      'Switch to another year, or go back and record something.';

  @override
  String get yearEmptyFirst =>
      'After a few records, your yearly report and heatmap will grow here.';

  @override
  String get jsonBackup => 'JSON backup';

  @override
  String get csvTable => 'CSV table';

  @override
  String charactersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '1 character',
    );
    return '$_temp0';
  }

  @override
  String copied(String label, String size) {
    return '$label copied · $size';
  }

  @override
  String manualCopyTitle(String label) {
    return '$label · copy manually';
  }

  @override
  String get manualCopyBody =>
      'Automatic copy didn’t work. Select all of the text below and copy it manually.';

  @override
  String get clipboardUnreadable =>
      'Couldn’t read the clipboard. Paste the text manually instead.';

  @override
  String get clipboardEmpty => 'There is no text to import on the clipboard';

  @override
  String get pasteBackupTitle => 'Paste backup';

  @override
  String get pasteBackupHint => 'Paste the exported JSON or CSV text here';

  @override
  String get next => 'Next';

  @override
  String importDetected(String format) {
    return '$format backup detected';
  }

  @override
  String get importMergeBody =>
      'Importing merges into your current data: items with the same name and category are merged, and identical records are skipped.';

  @override
  String get importAction => 'Import';

  @override
  String get importDone => 'Import complete';

  @override
  String get done => 'Done';

  @override
  String importItemsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items added',
      one: '1 item added',
    );
    return '$_temp0';
  }

  @override
  String importRecordsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records imported',
      one: '1 record imported',
    );
    return '$_temp0';
  }

  @override
  String importRecordsSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duplicate or invalid records skipped',
      one: '1 duplicate or invalid record skipped',
    );
    return '$_temp0';
  }

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get backupIntro =>
      'All data is stored only on this device. Export a backup, then import it when you switch devices.';

  @override
  String get exportSection => 'Export';

  @override
  String get importSection => 'Import';

  @override
  String get fullBackup => 'Full backup';

  @override
  String get fullBackupBody =>
      'Includes all items, records and photos. Best for moving to a new device.';

  @override
  String get copyJson => 'Copy JSON';

  @override
  String get recommended => 'Recommended';

  @override
  String get tableData => 'Spreadsheet';

  @override
  String get tableDataBody =>
      'One row per record. Opens in Excel or any spreadsheet app.';

  @override
  String get tableDataMeta => 'No photos or empty items';

  @override
  String get copyCsv => 'Copy CSV';

  @override
  String get restoreFromClipboard => 'Restore from clipboard';

  @override
  String get restoreFromClipboardBody => 'JSON and CSV, merged automatically';

  @override
  String get importFromClipboard => 'From clipboard';

  @override
  String get pasteManually => 'Paste text';

  @override
  String get importNote =>
      'Items with the same name and category are merged. Identical records are skipped, never duplicated. Importing doesn’t delete existing data.';

  @override
  String get backupAdvice =>
      'Export a JSON backup regularly and keep it in your notes, cloud storage or computer.';

  @override
  String get csvHeaderItem => 'Item';

  @override
  String get csvHeaderIcon => 'Icon';

  @override
  String get csvHeaderCategory => 'Category';

  @override
  String get csvHeaderDate => 'Date';

  @override
  String get csvHeaderNote => 'Note';

  @override
  String get csvHeaderCost => 'Cost';

  @override
  String get csvHeaderLocation => 'Location';

  @override
  String get csvHeaderRating => 'Rating';

  @override
  String get csvHeaderRecordedAt => 'Recorded at';

  @override
  String get importErrorEmpty => 'There is nothing to import';

  @override
  String get importErrorInvalidJson =>
      'Invalid JSON. Make sure you copied the whole text.';

  @override
  String get importErrorNotObject =>
      'The top level of a JSON backup must be an object';

  @override
  String get importErrorNewerVersion =>
      'This backup comes from a newer version. Update Last Time first.';

  @override
  String get importErrorNoItems => 'No item data found in this backup';

  @override
  String importErrorInvalidItem(int index) {
    return 'Item $index has an invalid format';
  }

  @override
  String importErrorItemWithoutName(int index) {
    return 'Item $index has no name';
  }

  @override
  String importErrorInvalidRecord(int index) {
    return 'Record $index has an invalid format';
  }

  @override
  String importErrorInvalidRecordDate(int index) {
    return 'Record $index has an invalid date';
  }

  @override
  String get importErrorEmptyCsv => 'The CSV is empty';

  @override
  String importErrorMissingColumns(String item, String date) {
    return 'The CSV needs the columns “$item” and “$date”';
  }

  @override
  String importErrorInvalidRow(int index) {
    return 'Row $index has no item name or an invalid date';
  }

  @override
  String get importErrorNoCsvRecords => 'The CSV has no records to import';

  @override
  String get categoryPersonalCare => 'Personal care';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categorySocial => 'Social';

  @override
  String get categoryHousework => 'Housework';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryOther => 'Other';

  @override
  String get emojiNameHaircut => 'Haircut';

  @override
  String get emojiNameTeethCleaning => 'Dentist';

  @override
  String get emojiNameTravel => 'Travel';

  @override
  String get emojiNameMovie => 'Movie';

  @override
  String get emojiNameBigMeal => 'Eat out';

  @override
  String get emojiNameChangeSheets => 'Change sheets';

  @override
  String get emojiNameDeepClean => 'Deep clean';

  @override
  String get emojiNameCallParents => 'Call parents';

  @override
  String get emojiNameFriends => 'See friends';

  @override
  String get emojiNameBuyClothes => 'Buy clothes';

  @override
  String get emojiNameCheckup => 'Checkup';

  @override
  String get emojiNameDonateBlood => 'Give blood';

  @override
  String get emojiNameRun => 'Run';

  @override
  String get emojiNameRead => 'Read a book';

  @override
  String get emojiNamePlayGames => 'Play games';

  @override
  String get emojiNameMusic => 'Listen to music';

  @override
  String get emojiNameWalkDog => 'Walk the dog';

  @override
  String get emojiNameFeedCat => 'Feed the cat';

  @override
  String get emojiNameWaterPlants => 'Water plants';

  @override
  String get emojiNameCoffee => 'Have coffee';

  @override
  String get emojiNameDessert => 'Have dessert';

  @override
  String get emojiNameGroceries => 'Buy groceries';

  @override
  String get emojiNameLaundry => 'Do laundry';

  @override
  String get emojiNameShower => 'Take a shower';

  @override
  String get emojiNameMedicine => 'Take medicine';

  @override
  String get emojiNameSwim => 'Swim';

  @override
  String get emojiNameHike => 'Hike';

  @override
  String get emojiNamePaint => 'Paint';

  @override
  String get emojiNameBirthday => 'Birthday';

  @override
  String get emojiNamePackage => 'Pick up a package';

  @override
  String get emojiNamePack => 'Pack luggage';

  @override
  String get emojiNameWashCar => 'Wash the car';

  @override
  String get emojiNamePodcast => 'Listen to a podcast';

  @override
  String get emojiNamePhotos => 'Take photos';

  @override
  String get emojiNameToothbrush => 'Change toothbrush';

  @override
  String get emojiNameSkincare => 'Skincare';

  @override
  String get emojiNameManicure => 'Manicure';

  @override
  String get emojiNameSleepEarly => 'Sleep early';

  @override
  String get emojiNameTidyRoom => 'Tidy the room';

  @override
  String get emojiNameAnniversary => 'Anniversary';
}
