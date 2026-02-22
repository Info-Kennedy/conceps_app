import 'package:battery_plus/battery_plus.dart';

class BatteryService {
  final Battery _battery = Battery();

  Future<String> getBatteryLevel() async {
    try {
      final int level = await _battery.batteryLevel;
      return '$level%';
    } catch (e) {
      return "N/A";
    }
  }

  Stream<BatteryState> get batteryStateStream => _battery.onBatteryStateChanged;
}
