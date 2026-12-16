import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:screen_activa/design_system/design_system.dart';
import 'package:screen_activa/features/schedule/application/schedule_notifier.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  static const _dayLabels = <int, String>{
    DateTime.monday: 'Mon',
    DateTime.tuesday: 'Tue',
    DateTime.wednesday: 'Wed',
    DateTime.thursday: 'Thu',
    DateTime.friday: 'Fri',
    DateTime.saturday: 'Sat',
    DateTime.sunday: 'Sun',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider);
    final notifier = ref.read(scheduleProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.huge),
      children: [
        Card(
          child: SwitchListTile(
            title: const Text('Recurring Schedule'),
            subtitle: const Text(
              'Automatically keep screen active during selected hours.',
            ),
            value: schedule.enabled,
            onChanged: (value) => unawaited(notifier.setEnabled(value)),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.wb_sunny_outlined),
                title: const Text('Start Time'),
                trailing: Text(
                  schedule.startTime.format(context),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: schedule.startTime,
                  );
                  if (picked != null) {
                    await notifier.setStartTime(picked);
                  }
                },
              ),
              const Divider(height: AppSize.hairline),
              ListTile(
                leading: const Icon(Icons.nights_stay_outlined),
                title: const Text('End Time'),
                trailing: Text(
                  schedule.endTime.format(context),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: schedule.endTime,
                  );
                  if (picked != null) {
                    await notifier.setEndTime(picked);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionCard(
          title: 'Active Days',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: _dayLabels.entries.map((entry) {
              final selected = schedule.weekdays.contains(entry.key);
              return FilterChip(
                label: Text(entry.value),
                selected: selected,
                onSelected: (_) =>
                    unawaited(notifier.toggleWeekday(entry.key)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
