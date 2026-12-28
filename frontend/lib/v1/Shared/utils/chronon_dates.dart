import 'package:chronon/v1/Shared/l10n/lang.dart';

/// Small date formatting helpers (no `intl` dependency).
class ChrononDates {
  ChrononDates._();

  static List<String> get _months => isPolish
      ? const ['sty', 'lut', 'mar', 'kwi', 'maj', 'cze', 'lip', 'sie', 'wrz', 'paź', 'lis', 'gru']
      : const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  /// "Today, 08:12", "Yesterday, 17:40", "12 Nov, 09:05" or
  /// "12 Nov 2025, 09:05" for other years. Shown in the viewer's local time.
  static String relative(DateTime time, {DateTime? now}) {
    final local = time.toLocal();
    final today = now ?? DateTime.now();

    // Compare calendar days in UTC so daylight-saving shifts cannot skew the
    // difference.
    final dayNow = DateTime.utc(today.year, today.month, today.day);
    final dayThen = DateTime.utc(local.year, local.month, local.day);
    final daysAgo = dayNow.difference(dayThen).inDays;

    final clock = '${_two(local.hour)}:${_two(local.minute)}';
    if (daysAgo == 0) return tr('Dziś, $clock', 'Today, $clock');
    if (daysAgo == 1) return tr('Wczoraj, $clock', 'Yesterday, $clock');

    final date = '${local.day} ${_months[local.month - 1]}';
    final withYear = local.year == today.year ? date : '$date ${local.year}';
    return '$withYear, $clock';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
