/// Repeat patterns, stored as one string (the backend's `repeat_pattern`):
/// `weekly`, `biweekly` or `monthly`, optionally followed by skipped dates,
/// e.g. `weekly;ex=20270104,20270111`. An empty string means no repeat.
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
    return '${pattern.split(';').first};ex=${skipped.join(',')}';
  }

  static Set<String> _skipped(String pattern) => {
        for (final part in pattern.split(';'))
          if (part.startsWith('ex=')) ...part.substring(3).split(','),
      };

  static String _stamp(DateTime d) => '${d.year}'
      '${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';
}
