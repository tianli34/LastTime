import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nContext on BuildContext {
  /// 当前界面语言的文案。
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// 全部受支持语言的文案，给「不管哪种语言写的都要认得」的场景用，比如导入。
final List<AppLocalizations> allLocalizations = [
  for (final locale in AppLocalizations.supportedLocales)
    lookupAppLocalizations(locale),
];
