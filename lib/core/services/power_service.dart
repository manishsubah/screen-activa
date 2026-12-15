import 'package:battery_plus/battery_plus.dart';

enum PowerSource {
  pluggedIn,
  battery,
  unknown,
}

final class PowerSnapshot {
  const PowerSnapshot({
    required this.batteryLevel,
    required this.source,
  });

  final int batteryLevel;
  final PowerSource source;
}

abstract interface class PowerService {
  Future<PowerSnapshot> getSnapshot();
  Stream<PowerSource> watchPowerSource();
}

final class BatteryPlusPowerService implements PowerService {
  BatteryPlusPowerService({Battery? battery}) : _battery = battery ?? Battery();

  final Battery _battery;

  @override
  Future<PowerSnapshot> getSnapshot() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      return PowerSnapshot(
        batteryLevel: level,
        source: _mapState(state),
      );
    } catch (_) {
      return const PowerSnapshot(
        batteryLevel: 100,
        source: PowerSource.unknown,
      );
    }
  }

  @override
  Stream<PowerSource> watchPowerSource() {
    return _battery.onBatteryStateChanged.map(_mapState);
  }

  PowerSource _mapState(BatteryState state) {
    return switch (state) {
      BatteryState.charging ||
      BatteryState.full ||
      BatteryState.connectedNotCharging =>
        PowerSource.pluggedIn,
      BatteryState.discharging => PowerSource.battery,
      BatteryState.unknown => PowerSource.unknown,
    };
  }
}
