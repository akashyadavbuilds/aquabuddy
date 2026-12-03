// lib/utils/date_utils.dart
import 'package:intl/intl.dart';

class AquaDateUtils {
  static final DateFormat _dayFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('EEEE, d MMMM yyyy');
  static final DateFormat _shortDisplayFormat = DateFormat('d MMM');
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _chartDayFormat = DateFormat('E'); // Mon, Tue...

  static String toDayKey(DateTime dt) => _dayFormat.format(dt);

  static DateTime fromDayKey(String key) => DateTime.parse(key);

  static String toDisplayDate(DateTime dt) => _displayFormat.format(dt);

  static String toShortDisplay(DateTime dt) => _shortDisplayFormat.format(dt);

  static String toTimeDisplay(DateTime dt) => _timeFormat.format(dt);

  static String toChartDay(DateTime dt) => _chartDayFormat.format(dt);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime startOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  static DateTime endOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day, 23, 59, 59, 999);

  /// Returns the last N days ending today (inclusive), from oldest to newest.
  static List<DateTime> lastNDays(int n) {
    final today = startOfDay(DateTime.now());
    return List.generate(n, (i) => today.subtract(Duration(days: n - 1 - i)));
  }

  static String friendlyGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
