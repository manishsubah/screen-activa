import 'dart:convert';

import 'package:flutter/material.dart';

@immutable
final class WorkSchedule {
  const WorkSchedule({
    required this.enabled,
    required this.startTime,
    required this.endTime,
    required this.weekdays,
  });

  const WorkSchedule.defaults()
      : enabled = false,
        startTime = const TimeOfDay(hour: 9, minute: 0),
        endTime = const TimeOfDay(hour: 18, minute: 0),
        weekdays = const {
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
        };

  final bool enabled;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final Set<int> weekdays;

  bool isWithinSchedule(DateTime moment) => windowStart(moment) != null;

  /// Start of the active window containing [moment], or null if outside one.
  ///
  /// An overnight window belongs to the weekday it starts on.
  DateTime? windowStart(DateTime moment) {
    if (!enabled) {
      return null;
    }
    final nowMinutes = moment.hour * 60 + moment.minute;
    final startMinutes = startTime.hour * 60 + startTime.minute;
    final endMinutes = endTime.hour * 60 + endTime.minute;
    final isOvernight = startMinutes > endMinutes;

    final int dayOffset;
    if (nowMinutes >= startMinutes && (isOvernight || nowMinutes < endMinutes)) {
      dayOffset = 0;
    } else if (isOvernight && nowMinutes < endMinutes) {
      dayOffset = -1;
    } else {
      return null;
    }

    final start = DateTime(
      moment.year,
      moment.month,
      moment.day + dayOffset,
      startTime.hour,
      startTime.minute,
    );
    return weekdays.contains(start.weekday) ? start : null;
  }

  WorkSchedule copyWith({
    bool? enabled,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    Set<int>? weekdays,
  }) {
    return WorkSchedule(
      enabled: enabled ?? this.enabled,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      weekdays: weekdays ?? this.weekdays,
    );
  }

  String toJson() {
    return jsonEncode({
      'enabled': enabled,
      'startHour': startTime.hour,
      'startMinute': startTime.minute,
      'endHour': endTime.hour,
      'endMinute': endTime.minute,
      'weekdays': weekdays.toList()..sort(),
    });
  }

  factory WorkSchedule.fromJson(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final rawDays = (map['weekdays'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<int>()
        .toSet();
    return WorkSchedule(
      enabled: map['enabled'] as bool? ?? false,
      startTime: TimeOfDay(
        hour: map['startHour'] as int? ?? 9,
        minute: map['startMinute'] as int? ?? 0,
      ),
      endTime: TimeOfDay(
        hour: map['endHour'] as int? ?? 18,
        minute: map['endMinute'] as int? ?? 0,
      ),
      weekdays: rawDays.isEmpty ? const WorkSchedule.defaults().weekdays : rawDays,
    );
  }
}
