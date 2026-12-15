import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:screen_activa/features/schedule/domain/work_schedule.dart';

void main() {
  test('isWithinSchedule matches active weekday and time window', () {
    const schedule = WorkSchedule(
      enabled: true,
      startTime: TimeOfDay(hour: 9, minute: 0),
      endTime: TimeOfDay(hour: 18, minute: 0),
      weekdays: {DateTime.monday, DateTime.tuesday},
    );

    // 2026-12-14 is a Monday.
    final inside = DateTime(2026, 12, 14, 10, 30);
    final outsideTime = DateTime(2026, 12, 14, 19, 0);
    final outsideDay = DateTime(2026, 12, 16, 10, 30); // Wednesday

    expect(schedule.isWithinSchedule(inside), isTrue);
    expect(schedule.isWithinSchedule(outsideTime), isFalse);
    expect(schedule.isWithinSchedule(outsideDay), isFalse);
  });

  test('WorkSchedule round-trips through JSON', () {
    const original = WorkSchedule(
      enabled: true,
      startTime: TimeOfDay(hour: 8, minute: 30),
      endTime: TimeOfDay(hour: 17, minute: 45),
      weekdays: {DateTime.monday, DateTime.wednesday, DateTime.friday},
    );

    final decoded = WorkSchedule.fromJson(original.toJson());
    expect(decoded.enabled, original.enabled);
    expect(decoded.startTime, original.startTime);
    expect(decoded.endTime, original.endTime);
    expect(decoded.weekdays, original.weekdays);
  });
}
