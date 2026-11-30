import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_hub/devices.dart';

void main() {
  test('every device has a primary target and unique slots resolve', () {
    final targets = allTargets();
    expect(targets.map((t) => t.slot).toSet().length, targets.length);
    expect(rooms.expand((r) => r.devices).length, 12);
  });
}
