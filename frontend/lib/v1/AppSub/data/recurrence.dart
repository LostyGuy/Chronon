/// Repeat patterns, stored as one string (the backend's `repeat_pattern`):
/// `weekly`, `biweekly` or `monthly`, optionally followed by the last day and
/// skipped dates, e.g. `weekly;until=20270131;ex=20270104,20270111`. An empty
/// string means no repeat.
class Recurrence {
  Recurrence._();

  /// The backend column accepts at most this many characters.
  static const int maxLength = 255;

  /// Days of the week starting at [week] on which a series first held at
  /// [start] takes place.
  static List<DateTime> datesInWeek(
    String pattern,
    DateTime start,
    DateTime week,
  ) {
    final parts = pattern.split(';');
    final skipped = _skipped(pattern);
    final last = until(pattern);
    final first = DateTime.utc(start.year, start.month, start.day);

    return [
      for (var i = 0; i < 7; i++)
        DateTime(week.year, week.month, week.day + i),
    ].where((date) {
      // UTC, so a clock change can't shorten a day.
      final days = DateTime.utc(date.year, date.month, date.day)
          .difference(first)
          .inDays;
      if (days < 0 || skipped.contains(_stamp(date))) return false;
      if (last != null && date.isAfter(last)) return false;
      return switch (parts.first) {
        'weekly' => days % 7 == 0,
        'biweekly' => days % 14 == 0,
        'monthly' => date.day == start.day,
        _ => days == 0,
      };
    }).toList();
  }

  /// [pattern] with one more skipped [date].
  static String exclude(String pattern, DateTime date) {
    final skipped = {..._skipped(pattern), _stamp(date)}.toList()..sort();
    final kept = pattern.split(';').where((part) => !part.startsWith('ex='));
    return '${kept.join(';')};ex=${skipped.join(',')}';
  }

  /// [pattern] that ends on [last], which still counts.
  static String endOn(String pattern, DateTime last) =>
      '$pattern;until=${_stamp(last)}';

  /// Last day of the series, or null when it has no end.
  static DateTime? until(String pattern) {
    for (final part in pattern.split(';')) {
      if (part.startsWith('until=')) return DateTime.tryParse(part.substring(6));
    }
    return null;
  }

  static Set<String> _skipped(String pattern) => {
        for (final part in pattern.split(';'))
          if (part.startsWith('ex=')) ...part.substring(3).split(','),
      };

  static String _stamp(DateTime d) => '${d.year}'
      '${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';
}
