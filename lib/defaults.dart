import 'package:installed_apps/installed_apps.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// Seed device used only on first run. [legacySlot] is the v0.1/v0.2 link
/// pref key (`link.<slot>`) so earlier app choices carry over.
class _Seed {
  final String name;
  final String icon;
  final String legacySlot;
  final String? package;
  final List<String> hints;
  const _Seed(this.name, this.icon, this.legacySlot, this.package, this.hints);
}

class _SeedRoom {
  final String name;
  final String icon;
  final int color;
  final List<_Seed> devices;
  const _SeedRoom(this.name, this.icon, this.color, this.devices);
}

const _smartLife = ['smart life', 'smartlife'];

const _seed = <_SeedRoom>[
  _SeedRoom('My Room', 'bed', 0xFF7C8CFF, [
    _Seed('AC', 'ac', 'smartlife', 'com.tuya.smartlife', _smartLife),
    _Seed('AC Remote', 'remote', 'ac_remote', null,
        ['שלט למזגן', 'מזגן', 'ac remote', 'air conditioner']),
    _Seed('TV', 'tv', 'smartlife', 'com.tuya.smartlife', _smartLife),
    _Seed('Streamer', 'cast', 'smartlife', 'com.tuya.smartlife', _smartLife),
    _Seed('RGB Lights', 'bulb', 'techlife', null, ['techlife', 'tech life']),
  ]),
  _SeedRoom('Living Room', 'sofa', 0xFFFF8A4C, [
    _Seed('Fire TV', 'firetv', 'firetv', 'com.amazon.storm.lightning.client.aosp',
        ['fire tv']),
    _Seed('Yes', 'remote', 'yes_remote', null, ['שלט ליס', 'ליס', 'yes']),
  ]),
  _SeedRoom('Home', 'home', 0xFF3DD6A3, [
    _Seed('Gate', 'gate', 'palgate', 'com.bluegate.app', ['palgate', 'pal gate']),
    _Seed('Water Heater', 'water', 'switcher', null, ['switcher']),
    _Seed('Vacuum', 'vacuum', 'roborock', 'com.roborock.smart', ['roborock']),
  ]),
  _SeedRoom('Personal', 'person', 0xFFE76BD8, [
    _Seed('Anker', 'headphones', 'soundcore', 'com.oceanwing.soundcore',
        ['soundcore', 'anker']),
    _Seed('Sony', 'headphones', 'sony', 'com.sony.songpal.mdr',
        ['sound connect', 'headphones connect']),
    _Seed('PC', 'pc', 'ltw', 'com.microsoft.appmanager', ['link to windows']),
  ]),
];

/// Builds the initial house, resolving apps with a single installed-apps scan.
Future<List<Room>> buildDefaultHome(SharedPreferences prefs) async {
  final installed = await InstalledApps.getInstalledApps(
    excludeSystemApps: false,
    withIcon: false,
    detectPlatformType: false,
  );
  final byPackage = {for (final a in installed) a.packageName: a};

  AppInfo? resolve(_Seed s) {
    final legacy = prefs.getString('link.${s.legacySlot}');
    if (legacy != null && byPackage.containsKey(legacy)) return byPackage[legacy];
    if (s.package != null && byPackage.containsKey(s.package)) {
      return byPackage[s.package];
    }
    for (final hint in s.hints) {
      final h = hint.toLowerCase();
      for (final a in installed) {
        if (a.name.toLowerCase().contains(h)) return a;
      }
    }
    return null;
  }

  return [
    for (final r in _seed)
      Room(
        id: newId(),
        name: r.name,
        iconKey: r.icon,
        color: r.color,
        devices: [
          for (final s in r.devices)
            () {
              final app = resolve(s);
              return Device(
                id: newId(),
                name: s.name,
                iconKey: s.icon,
                package: app?.packageName,
                appName: app?.name,
              );
            }(),
        ],
      ),
  ];
}
