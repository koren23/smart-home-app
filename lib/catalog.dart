import 'package:flutter/material.dart';

/// Device icon keys. Each key also has a matching `wi_<key>` drawable used by
/// the home-screen widget (RoomWidgetProvider.kt).
const deviceIcons = <String, IconData>{
  'ac': Icons.ac_unit_rounded,
  'tv': Icons.tv_rounded,
  'firetv': Icons.live_tv_rounded,
  'cast': Icons.cast_rounded,
  'remote': Icons.settings_remote_rounded,
  'bulb': Icons.lightbulb_rounded,
  'fan': Icons.mode_fan_off_rounded,
  'water': Icons.water_drop_rounded,
  'vacuum': Icons.cleaning_services_rounded,
  'gate': Icons.door_sliding_rounded,
  'lock': Icons.lock_rounded,
  'camera': Icons.videocam_rounded,
  'plug': Icons.power_rounded,
  'speaker': Icons.speaker_rounded,
  'headphones': Icons.headphones_rounded,
  'pc': Icons.computer_rounded,
};

IconData deviceIcon(String key) => deviceIcons[key] ?? Icons.devices_other_rounded;

const roomIcons = <String, IconData>{
  'bed': Icons.bed_rounded,
  'sofa': Icons.weekend_rounded,
  'home': Icons.home_rounded,
  'person': Icons.person_rounded,
  'kitchen': Icons.kitchen_rounded,
  'bath': Icons.bathtub_rounded,
  'work': Icons.work_rounded,
  'garage': Icons.garage_rounded,
};

IconData roomIcon(String key) => roomIcons[key] ?? Icons.home_rounded;

const roomColors = <int>[
  0xFF7C8CFF, // indigo
  0xFFFF8A4C, // orange
  0xFF3DD6A3, // mint
  0xFFE76BD8, // pink
  0xFF4FC3F7, // sky
  0xFFFFD54F, // yellow
  0xFFFF6B6B, // red
  0xFFB388FF, // violet
];
