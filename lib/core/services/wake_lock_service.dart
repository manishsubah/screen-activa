import 'package:screen_activa/core/errors/app_exception.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

abstract interface class WakeLockService {
  Future<void> enable();
  Future<void> disable();
  Future<bool> isEnabled();
}

final class WakeLockServiceImpl implements WakeLockService {
  const WakeLockServiceImpl();

  @override
  Future<void> enable() async {
    try {
      await WakelockPlus.enable();
    } catch (error) {
      throw WakeLockException('Failed to enable wake lock.', error);
    }
  }

  @override
  Future<void> disable() async {
    try {
      await WakelockPlus.disable();
    } catch (error) {
      throw WakeLockException('Failed to disable wake lock.', error);
    }
  }

  @override
  Future<bool> isEnabled() async {
    try {
      return await WakelockPlus.enabled;
    } catch (error) {
      throw WakeLockException('Failed to query wake lock state.', error);
    }
  }
}
