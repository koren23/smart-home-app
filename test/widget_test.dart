import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_hub/catalog.dart';
import 'package:smart_home_hub/models.dart';

void main() {
  test('room/device JSON round-trip keeps each device\'s own app', () {
    final room = Room(id: 'r', name: 'My Room', iconKey: 'bed', color: 0xFF7C8CFF, devices: [
      const Device(id: 'a', name: 'AC', iconKey: 'ac', package: 'com.tuya.smartlife', appName: 'SmartLife'),
      const Device(id: 'b', name: 'TV', iconKey: 'tv', package: 'com.tuya.smartlife', appName: 'SmartLife'),
    ]);
    final back = Room.fromJson(jsonDecode(jsonEncode(room.toJson())) as Map<String, dynamic>);
    expect(back.devices.length, 2);
    expect(back.color, 0xFF7C8CFF);

    // Changing one device's app must not touch the other.
    back.devices[1] = back.devices[1].copyWith(package: 'com.other', appName: 'Other');
    expect(back.devices[0].package, 'com.tuya.smartlife');
    expect(back.devices[1].package, 'com.other');
  });

  test('clearApp removes the link', () {
    const d = Device(id: 'x', name: 'X', iconKey: 'tv', package: 'p', appName: 'P');
    final c = d.copyWith(clearApp: true);
    expect(c.package, isNull);
    expect(c.appName, isNull);
  });

  test('ids are unique', () {
    final ids = {for (var i = 0; i < 500; i++) newId()};
    expect(ids.length, 500);
  });

  test('every device icon has a key', () {
    expect(deviceIcons.length, 16);
  });
}
