import 'package:flutter/material.dart';

/// One app a device tile can open. [package] is a best-guess package name;
/// [labelHints] are matched against installed app names when the package
/// isn't found (or isn't known).
class AppTarget {
  final String slot; // persistence key
  final String appName;
  final String? package;
  final List<String> labelHints;

  const AppTarget({
    required this.slot,
    required this.appName,
    this.package,
    this.labelHints = const [],
  });
}

class Device {
  final String name;
  final String subtitle;
  final IconData icon;
  final String widgetIcon; // drawable name suffix used by the home-screen widget
  final AppTarget primary;
  final AppTarget? secondary;
  final String? secondaryLabel;

  const Device({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.widgetIcon,
    required this.primary,
    this.secondary,
    this.secondaryLabel,
  });
}

class Room {
  final String name;
  final IconData icon;
  final Color accent;
  final List<Device> devices;

  const Room({
    required this.name,
    required this.icon,
    required this.accent,
    required this.devices,
  });
}

// SmartLife is shared by three tiles, so they share one slot.
const _smartLife = AppTarget(
  slot: 'smartlife',
  appName: 'SmartLife',
  package: 'com.tuya.smartlife',
  labelHints: ['smart life', 'smartlife'],
);

const rooms = <Room>[
  Room(
    name: 'My Room',
    icon: Icons.bed_rounded,
    accent: Color(0xFF7C8CFF),
    devices: [
      Device(
        name: 'AC',
        subtitle: 'Air conditioner',
        icon: Icons.ac_unit_rounded,
        widgetIcon: 'ac',
        primary: _smartLife,
        secondary: AppTarget(
          slot: 'ac_remote',
          appName: 'שלט למזגן',
          labelHints: ['שלט למזגן', 'מזגן', 'ac remote', 'air conditioner'],
        ),
        secondaryLabel: 'IR remote',
      ),
      Device(
        name: 'TV',
        subtitle: 'Room TV',
        icon: Icons.tv_rounded,
        widgetIcon: 'tv',
        primary: _smartLife,
      ),
      Device(
        name: 'Streamer',
        subtitle: 'Room streamer',
        icon: Icons.cast_rounded,
        widgetIcon: 'cast',
        primary: _smartLife,
      ),
      Device(
        name: 'RGB Lights',
        subtitle: 'Room LEDs',
        icon: Icons.lightbulb_rounded,
        widgetIcon: 'bulb',
        primary: AppTarget(
          slot: 'techlife',
          appName: 'TechLife Pro',
          labelHints: ['techlife', 'tech life'],
        ),
      ),
    ],
  ),
  Room(
    name: 'Living Room',
    icon: Icons.weekend_rounded,
    accent: Color(0xFFFF8A4C),
    devices: [
      Device(
        name: 'Fire TV',
        subtitle: 'Living room TV',
        icon: Icons.live_tv_rounded,
        widgetIcon: 'firetv',
        primary: AppTarget(
          slot: 'firetv',
          appName: 'Fire TV',
          package: 'com.amazon.storm.lightning.client.aosp',
          labelHints: ['fire tv'],
        ),
      ),
      Device(
        name: 'Yes',
        subtitle: 'Yes box remote',
        icon: Icons.settings_remote_rounded,
        widgetIcon: 'remote',
        primary: AppTarget(
          slot: 'yes_remote',
          appName: 'שלט ליס',
          labelHints: ['שלט ליס', 'ליס', 'yes'],
        ),
      ),
    ],
  ),
  Room(
    name: 'Home',
    icon: Icons.home_rounded,
    accent: Color(0xFF3DD6A3),
    devices: [
      Device(
        name: 'Gate',
        subtitle: 'Home gate',
        icon: Icons.door_sliding_rounded,
        widgetIcon: 'gate',
        primary: AppTarget(
          slot: 'palgate',
          appName: 'PalGate',
          package: 'com.bluegate.app',
          labelHints: ['palgate', 'pal gate'],
        ),
      ),
      Device(
        name: 'Water Heater',
        subtitle: 'Boiler',
        icon: Icons.water_drop_rounded,
        widgetIcon: 'water',
        primary: AppTarget(
          slot: 'switcher',
          appName: 'Switcher',
          labelHints: ['switcher'],
        ),
      ),
      Device(
        name: 'Vacuum',
        subtitle: 'Robot cleaner',
        icon: Icons.cleaning_services_rounded,
        widgetIcon: 'vacuum',
        primary: AppTarget(
          slot: 'roborock',
          appName: 'Roborock',
          package: 'com.roborock.smart',
          labelHints: ['roborock'],
        ),
      ),
    ],
  ),
  Room(
    name: 'Personal',
    icon: Icons.person_rounded,
    accent: Color(0xFFE76BD8),
    devices: [
      Device(
        name: 'Anker',
        subtitle: 'Headphones',
        icon: Icons.headphones_rounded,
        widgetIcon: 'headphones',
        primary: AppTarget(
          slot: 'soundcore',
          appName: 'Soundcore',
          package: 'com.oceanwing.soundcore',
          labelHints: ['soundcore', 'anker'],
        ),
      ),
      Device(
        name: 'Sony',
        subtitle: 'Headphones',
        icon: Icons.headset_rounded,
        widgetIcon: 'headphones',
        primary: AppTarget(
          slot: 'sony',
          appName: 'Sound Connect',
          package: 'com.sony.songpal.mdr',
          labelHints: ['sound connect', 'headphones connect'],
        ),
      ),
      Device(
        name: 'PC',
        subtitle: 'Link to Windows',
        icon: Icons.computer_rounded,
        widgetIcon: 'pc',
        primary: AppTarget(
          slot: 'ltw',
          appName: 'Link to Windows',
          package: 'com.microsoft.appmanager',
          labelHints: ['link to windows'],
        ),
      ),
    ],
  ),
];

/// Every distinct target, used to resolve all links in one pass.
List<AppTarget> allTargets() {
  final seen = <String, AppTarget>{};
  for (final r in rooms) {
    for (final d in r.devices) {
      seen[d.primary.slot] = d.primary;
      if (d.secondary != null) seen[d.secondary!.slot] = d.secondary!;
    }
  }
  return seen.values.toList();
}
