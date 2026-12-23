import '../data/presets.dart';
import '../l10n/l10n.dart';

/// 选了某个图标之后，名称框该显示什么。
///
/// [autoFilledName] 是上一个图标自动带入、且此刻仍原样留在框里的名字。
/// - 返回 `null`：保持原样，因为名称是用户自己写的，不该被图标覆盖；
/// - 返回非空字符串：换成这个图标的默认事项名称；
/// - 返回空字符串：撤掉上一个图标自动带入的名字（新图标没有默认名称时）。
String? nameForEmojiSelection(
  AppLocalizations l10n, {
  required String emoji,
  required String currentName,
  required String? autoFilledName,
}) {
  final userNamed =
      currentName.trim().isNotEmpty && currentName != autoFilledName;
  if (userNamed) return null;
  return emojiDefaultName(l10n, emoji) ?? '';
}

/// 校验并规范化用户输入的自定义图标。
///
/// 合法时返回可直接写进 `Item.emoji` 的字符串，非法（空、普通文字、
/// 一次贴了多个不相干的 emoji 等）返回 null。
/// 这里按 Unicode 码点判断，不依赖第三方包，ZWJ 组合 emoji、肤色修饰符、
/// 变体选择符（如 ✈️）和双区域指示符旗帜都能通过。
String? normalizeCustomEmoji(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;

  final runes = text.runes.toList();
  final hasKeycap = runes.contains(0x20E3);
  var baseCount = 0;
  var regionalCount = 0;
  var hasJoiner = false;

  for (final codePoint in runes) {
    if (_isModifier(codePoint)) continue;
    if (codePoint == 0x200D) {
      hasJoiner = true;
      continue;
    }
    // keycap 序列里的 # 或数字，只有确实带 20E3 时才放行。
    if (hasKeycap &&
        (codePoint == 0x23 || (codePoint >= 0x30 && codePoint <= 0x39))) {
      baseCount++;
      continue;
    }
    if (_isRegionalIndicator(codePoint)) {
      regionalCount++;
      baseCount++;
      continue;
    }
    if (_isEmojiBase(codePoint)) {
      baseCount++;
      continue;
    }
    // 出现了字母、汉字、空格等普通字符。
    return null;
  }

  if (baseCount == 0) return null;
  if (baseCount == 1) return text;
  if (regionalCount == 2 && baseCount == 2) return text; // 🇨🇳 这类旗帜
  if (hasJoiner && baseCount >= 2) return text; // 👨‍👩‍👧 这类组合
  return null;
}

bool _isRegionalIndicator(int codePoint) =>
    codePoint >= 0x1F1E6 && codePoint <= 0x1F1FF;

bool _isModifier(int codePoint) {
  return codePoint == 0xFE0E || // text variation selector
      codePoint == 0xFE0F || // emoji variation selector
      codePoint == 0x20E3 || // combining enclosing keycap
      (codePoint >= 0x1F3FB && codePoint <= 0x1F3FF) || // 肤色
      (codePoint >= 0xE0020 && codePoint <= 0xE007F); // tag 序列（细分旗帜）
}

bool _isEmojiBase(int codePoint) {
  if (codePoint >= 0x1F000 && codePoint <= 0x1FAFF) return true;
  if (codePoint >= 0x2600 && codePoint <= 0x27BF) return true;
  if (codePoint >= 0x2B00 && codePoint <= 0x2BFF) return true;
  if (codePoint >= 0x2190 && codePoint <= 0x21FF) return true;
  if (codePoint >= 0x2300 && codePoint <= 0x23FF) return true;
  if (codePoint >= 0x25A0 && codePoint <= 0x25FF) return true;
  return const <int>{
    0x00A9,
    0x00AE,
    0x203C,
    0x2049,
    0x2122,
    0x2139,
    0x3030,
    0x303D,
    0x3297,
    0x3299,
  }.contains(codePoint);
}
