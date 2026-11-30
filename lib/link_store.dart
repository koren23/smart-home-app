import 'package:flutter/foundation.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'devices.dart';
import 'widget_sync.dart';

class LinkedApp {
  final String package;
  final String name;
  final Uint8List? icon;
  const LinkedApp(this.package, this.name, this.icon);
}

/// Resolves each [AppTarget] slot to an installed app:
/// saved choice → default package → label match → unlinked.
class LinkStore extends ChangeNotifier {
  static const _prefix = 'link.';

  final Map<String, LinkedApp> _links = {};
  bool loading = true;

  LinkedApp? linkFor(AppTarget t) => _links[t.slot];

  Future<void> load() async {
    loading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final installed = await InstalledApps.getInstalledApps(
      excludeSystemApps: false,
      withIcon: false,
      detectPlatformType: false,
    );
    final byPackage = {for (final a in installed) a.packageName: a};

    final resolved = <String, String>{};
    for (final t in allTargets()) {
      final saved = prefs.getString('$_prefix${t.slot}');
      String? pkg;
      if (saved != null && byPackage.containsKey(saved)) {
        pkg = saved;
      } else if (t.package != null && byPackage.containsKey(t.package)) {
        pkg = t.package;
      } else {
        pkg = _matchByLabel(t, installed);
      }
      if (pkg != null) resolved[t.slot] = pkg;
    }

    // Fetch icons only for the apps we actually show.
    final withIcons = await InstalledApps.getInstalledApps(
      excludeSystemApps: false,
      withIcon: true,
      detectPlatformType: false,
      packageNames: resolved.values.toSet().toList(),
    );
    final iconByPackage = {for (final a in withIcons) a.packageName: a};

    _links.clear();
    resolved.forEach((slot, pkg) {
      final info = iconByPackage[pkg] ?? byPackage[pkg]!;
      _links[slot] = LinkedApp(pkg, info.name, info.icon);
    });

    loading = false;
    notifyListeners();
    syncWidget(this);
  }

  String? _matchByLabel(AppTarget t, List<AppInfo> installed) {
    for (final hint in t.labelHints) {
      final h = hint.toLowerCase();
      for (final a in installed) {
        if (a.name.toLowerCase().contains(h)) return a.packageName;
      }
    }
    return null;
  }

  Future<void> setLink(AppTarget t, AppInfo app) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix${t.slot}', app.packageName);
    _links[t.slot] = LinkedApp(app.packageName, app.name, app.icon);
    notifyListeners();
    syncWidget(this);
  }

  Future<bool> launch(AppTarget t) async {
    final link = _links[t.slot];
    if (link == null) return false;
    return await InstalledApps.startApp(link.package) ?? false;
  }
}
