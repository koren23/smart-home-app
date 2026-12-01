import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import 'models.dart';

/// Pushes rooms + each device's own package to the home-screen widget
/// (read natively by RoomWidgetProvider.kt) and asks it to redraw.
Future<void> syncWidget(List<Room> rooms) async {
  final data = [
    for (final r in rooms)
      {
        'name': r.name,
        'accent': r.color,
        'devices': [
          for (final d in r.devices)
            {'name': d.name, 'icon': d.iconKey, 'package': d.package},
        ],
      },
  ];
  try {
    await HomeWidget.saveWidgetData<String>('rooms', jsonEncode(data));
    await HomeWidget.updateWidget(androidName: 'RoomWidgetProvider');
  } catch (_) {
    // Widget sync is best-effort; never break the app over it.
  }
}
