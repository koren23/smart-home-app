import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'defaults.dart';
import 'models.dart';
import 'widget_sync.dart';

/// All rooms/devices, persisted as one JSON blob. Each device owns its app.
class HomeStore extends ChangeNotifier {
  static const _key = 'home.v1';

  List<Room> rooms = [];
  bool loading = true;
  bool editMode = false;

  /// package → app info with icon; null value = not installed.
  final Map<String, AppInfo?> _apps = {};

  AppInfo? appFor(Device d) => d.package == null ? null : _apps[d.package];
  bool isInstalled(Device d) =>
      d.package != null && (!_apps.containsKey(d.package) || _apps[d.package] != null);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      rooms = [
        for (final r in jsonDecode(raw) as List)
          Room.fromJson(Map<String, dynamic>.from(r as Map)),
      ];
    } else {
      rooms = await buildDefaultHome(prefs);
      await _save();
    }
    loading = false;
    notifyListeners();
    await refreshIcons(all: true);
    syncWidget(rooms);
  }

  /// Fetches icons for linked packages in one call. With [all]=false only
  /// packages not cached yet are fetched (cheap; used on resume).
  Future<void> refreshIcons({bool all = false}) async {
    final wanted = {
      for (final r in rooms)
        for (final d in r.devices)
          if (d.package != null && (all || !_apps.containsKey(d.package))) d.package!,
    };
    if (wanted.isEmpty) return;
    final found = await InstalledApps.getInstalledApps(
      excludeSystemApps: false,
      excludeNonLaunchableApps: false,
      withIcon: true,
      detectPlatformType: false,
      packageNames: wanted.toList(),
    );
    final byPkg = {for (final a in found) a.packageName: a};
    for (final p in wanted) {
      _apps[p] = byPkg[p];
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode([for (final r in rooms) r.toJson()]));
  }

  Future<void> _commit() async {
    notifyListeners();
    await _save();
    syncWidget(rooms);
  }

  void toggleEdit() {
    editMode = !editMode;
    notifyListeners();
  }

  /// Remember an app picked in the picker (it already has its icon).
  void cacheApp(AppInfo app) => _apps[app.packageName] = app;

  // ---- rooms ----
  Future<void> addRoom(Room room) async {
    rooms.add(room);
    await _commit();
  }

  Future<void> updateRoom(Room room) async {
    final i = rooms.indexWhere((r) => r.id == room.id);
    if (i >= 0) rooms[i] = room;
    await _commit();
  }

  Future<void> deleteRoom(String roomId) async {
    rooms.removeWhere((r) => r.id == roomId);
    await _commit();
  }

  // ---- devices ----
  Room? roomOf(String deviceId) {
    for (final r in rooms) {
      if (r.devices.any((d) => d.id == deviceId)) return r;
    }
    return null;
  }

  /// Inserts or updates [device] and places it in [roomId] (moving if needed).
  Future<void> saveDevice(Device device, String roomId) async {
    final current = roomOf(device.id);
    final target = rooms.firstWhere((r) => r.id == roomId);
    if (current != null && current.id == target.id) {
      final i = current.devices.indexWhere((d) => d.id == device.id);
      current.devices[i] = device;
    } else {
      current?.devices.removeWhere((d) => d.id == device.id);
      target.devices.add(device);
    }
    await _commit();
  }

  Future<void> deleteDevice(String deviceId) async {
    for (final r in rooms) {
      r.devices.removeWhere((d) => d.id == deviceId);
    }
    await _commit();
  }

  Future<bool> launch(Device d) async {
    if (d.package == null) return false;
    return await InstalledApps.startApp(d.package!) ?? false;
  }
}
