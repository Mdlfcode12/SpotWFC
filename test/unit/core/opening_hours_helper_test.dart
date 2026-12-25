import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/utils/opening_hours_helper.dart';

void main() {
  group('OpeningHoursHelper', () {
    const sampleSchedule = {
      'senin': '08:00-22:00',
      'selasa': '08:00-22:00',
      'rabu': '10:00-02:00',
      'kamis': '08:00-00:00',
      'jumat': '00:00-24:00',
      'sabtu': '09:00-23:00',
      'minggu': 'tutup',
    };

    test('returns true when within regular daytime hours', () {
      final mondayNoon = DateTime(2026, 12, 21, 12, 30); // Monday
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: mondayNoon),
        isTrue,
      );
    });

    test('returns false at exact closing time and before opening', () {
      final mondayEarly = DateTime(2026, 12, 21, 7, 59);
      final mondayClose = DateTime(2026, 12, 21, 22, 0);
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: mondayEarly),
        isFalse,
      );
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: mondayClose),
        isFalse,
      );
    });

    test('supports overnight schedule spillover from previous day', () {
      // Wednesday is 10:00-02:00, so Thursday 01:15 is still open.
      final thursdayLateNight = DateTime(2026, 12, 24, 1, 15);
      final thursdayAfterClose = DateTime(2026, 12, 24, 2, 15);
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: thursdayLateNight),
        isTrue,
      );
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: thursdayAfterClose),
        isFalse,
      );
    });

    test('does not spill over after 00:00 closing time', () {
      // Thursday is 08:00-00:00, Friday 00:30 should NOT match Thursday,
      // though Friday itself is 00:00-24:00.
      const schedule = {'kamis': '08:00-00:00', 'jumat': '09:00-21:00'};
      final fridayMidnight = DateTime(2026, 12, 25, 0, 30);
      expect(
        OpeningHoursHelper.isOpenNow(schedule, now: fridayMidnight),
        isFalse,
      );
    });

    test('supports 24-hour flag and 00:00-24:00 entry', () {
      final sundayMidnight = DateTime(2026, 12, 27, 3, 0);
      expect(
        OpeningHoursHelper.isOpenNow(
          sampleSchedule,
          now: sundayMidnight,
          isOpen24Hours: true,
        ),
        isTrue,
      );
      final fridayDawn = DateTime(2026, 12, 25, 4, 0);
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: fridayDawn),
        isTrue,
      );
    });

    test('returns false when closed or schedule is empty', () {
      final sundayNoon = DateTime(2026, 12, 27, 12, 0);
      expect(
        OpeningHoursHelper.isOpenNow(sampleSchedule, now: sundayNoon),
        isFalse,
      );
      expect(OpeningHoursHelper.isOpenNow(const {}, now: sundayNoon), isFalse);
    });

    test('returns concise Indonesian labels for today hours', () {
      expect(
        OpeningHoursHelper.todayHoursLabel(
          sampleSchedule,
          now: DateTime(2026, 12, 21, 10),
        ),
        '08:00 - 22:00',
      );
      expect(
        OpeningHoursHelper.todayHoursLabel(
          sampleSchedule,
          now: DateTime(2026, 12, 25, 10),
        ),
        'Buka 24 Jam',
      );
      expect(
        OpeningHoursHelper.todayHoursLabel(
          sampleSchedule,
          now: DateTime(2026, 12, 27, 10),
        ),
        'Tutup hari ini',
      );
    });
  });
}
