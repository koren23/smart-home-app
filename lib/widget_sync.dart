import 'dart:convert';

import 'package:home_widget/home_widget.dart';

import 'devices.dart';
import 'link_store.dart';

/// Pushes rooms + resolved packages to the home-screen widget
/// (read natively by RoomWidgetProvider.kt) and asks it to redraw.
Future<void> syncWidget(LinkStore store) async {
  final data = [
    for (final r in rooms)
      {
        'name': r.name,
        'accent': r.accent.toARGB32(),
        'devices': [
          for (final d in r.devices)
            {
              'name': d.name,
              'icon': d.widgetIcon,
              'package': store.linkFor(d.primary)?.package,
            },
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
