/// Pure Dart helper for evaluating Indonesian weekly cafe opening hours.
///
/// Expected format per day key (`senin` .. `minggu`):
/// - `'08:00-22:00'`
/// - `'10:00-02:00'` (overnight closing next day)
/// - `'00:00-24:00'` (open 24 hours)
/// - `'tutup'` (closed all day)
abstract final class OpeningHoursHelper {
  static const List<String> _dayKeys = [
    'senin',
    'selasa',
    'rabu',
    'kamis',
    'jumat',
    'sabtu',
    'minggu',
  ];

  static const int _minutesPerDay = 24 * 60;

  /// Returns `true` if the cafe is open at [now].
  static bool isOpenNow(
    Map<String, String> openingHours, {
    required DateTime now,
    bool isOpen24Hours = false,
  }) {
    if (isOpen24Hours) {
      return true;
    }
    if (openingHours.isEmpty) {
      return false;
    }

    final currentMinutes = (now.hour * 60) + now.minute;
    final todayKey = _dayKeyForWeekday(now.weekday);
    final todayRange = _parseRange(_lookupDay(openingHours, todayKey));

    if (todayRange != null && todayRange.containsToday(currentMinutes)) {
      return true;
    }

    // Check previous day's overnight spillover (e.g. 10:00-02:00 at 01:15).
    final yesterdayWeekday = now.weekday == DateTime.monday
        ? DateTime.sunday
        : now.weekday - 1;
    final yesterdayKey = _dayKeyForWeekday(yesterdayWeekday);
    final yesterdayRange = _parseRange(_lookupDay(openingHours, yesterdayKey));

    return yesterdayRange != null &&
        yesterdayRange.containsOvernightSpillover(currentMinutes);
  }

  /// Returns a concise Indonesian label for today's operating hours.
  static String todayHoursLabel(
    Map<String, String> openingHours, {
    required DateTime now,
    bool isOpen24Hours = false,
  }) {
    if (isOpen24Hours) {
      return 'Buka 24 Jam';
    }
    final raw = _lookupDay(openingHours, _dayKeyForWeekday(now.weekday));
    if (raw == null || raw.trim().isEmpty) {
      return 'Jam buka belum tersedia';
    }
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'tutup' || normalized == 'closed') {
      return 'Tutup hari ini';
    }
    if (normalized == '00:00-24:00' || normalized == '24 jam') {
      return 'Buka 24 Jam';
    }
    return raw.trim().replaceAll('-', ' - ');
  }

  /// Returns the Indonesian day key (`senin` .. `minggu`) for a weekday (1..7).
  static String dayKeyForWeekday(int weekday) => _dayKeyForWeekday(weekday);

  static String _dayKeyForWeekday(int weekday) {
    final index = weekday - 1;
    if (index < 0 || index >= _dayKeys.length) {
      return _dayKeys.first;
    }
    return _dayKeys[index];
  }

  static String? _lookupDay(Map<String, String> openingHours, String key) {
    final direct = openingHours[key];
    if (direct != null) {
      return direct;
    }
    for (final entry in openingHours.entries) {
      if (entry.key.trim().toLowerCase() == key) {
        return entry.value;
      }
    }
    return null;
  }

  static _MinutesRange? _parseRange(String? rawValue) {
    if (rawValue == null) {
      return null;
    }
    final normalized = rawValue.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'tutup' || normalized == 'closed') {
      return null;
    }
    if (normalized == '24 jam' || normalized == '00:00-24:00') {
      return const _MinutesRange(start: 0, end: _minutesPerDay);
    }

    final parts = normalized.split('-');
    if (parts.length != 2) {
      return null;
    }

    final start = _parseTimeToMinutes(parts[0]);
    final end = _parseTimeToMinutes(parts[1], allow2400: true);
    if (start == null || end == null) {
      return null;
    }
    return _MinutesRange(start: start, end: end);
  }

  static int? _parseTimeToMinutes(String input, {bool allow2400 = false}) {
    final trimmed = input.trim();
    final parts = trimmed.split(':');
    if (parts.length != 2) {
      return null;
    }
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    if (allow2400 && hour == 24 && minute == 0) {
      return _minutesPerDay;
    }
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }
    return (hour * 60) + minute;
  }
}

class _MinutesRange {
  const _MinutesRange({required this.start, required this.end});

  final int start;
  final int end;

  bool get _isOvernight => end <= start;

  bool containsToday(int minutes) {
    if (start == 0 && end == 1440) {
      return true;
    }
    if (_isOvernight) {
      return minutes >= start;
    }
    return minutes >= start && minutes < end;
  }

  bool containsOvernightSpillover(int minutes) {
    if (!_isOvernight) {
      return false;
    }
    // 00:00 as closing time means end of previous day only, no next-day spill.
    if (end == 0) {
      return false;
    }
    return minutes < end;
  }
}
