int _seq = 0;

/// Unique-enough id for locally created rooms/devices.
String newId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${(_seq++).toRadixString(36)}';

class Device {
  final String id;
  final String name;
  final String iconKey;

  /// The one app this device opens. Owned by this device only.
  final String? package;
  final String? appName;

  const Device({
    required this.id,
    required this.name,
    required this.iconKey,
    this.package,
    this.appName,
  });

  Device copyWith({
    String? name,
    String? iconKey,
    String? package,
    String? appName,
    bool clearApp = false,
  }) =>
      Device(
        id: id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        package: clearApp ? null : (package ?? this.package),
        appName: clearApp ? null : (appName ?? this.appName),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': iconKey,
        'package': package,
        'appName': appName,
      };

  factory Device.fromJson(Map<String, dynamic> j) => Device(
        id: j['id'] as String,
        name: j['name'] as String,
        iconKey: j['icon'] as String? ?? 'remote',
        package: j['package'] as String?,
        appName: j['appName'] as String?,
      );
}

class Room {
  final String id;
  final String name;
  final String iconKey;
  final int color;
  final List<Device> devices;

  Room({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.color,
    List<Device>? devices,
  }) : devices = devices ?? [];

  Room copyWith({String? name, String? iconKey, int? color}) => Room(
        id: id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        color: color ?? this.color,
        devices: devices,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': iconKey,
        'color': color,
        'devices': [for (final d in devices) d.toJson()],
      };

  factory Room.fromJson(Map<String, dynamic> j) => Room(
        id: j['id'] as String,
        name: j['name'] as String,
        iconKey: j['icon'] as String? ?? 'home',
        color: j['color'] as int,
        devices: [
          for (final d in (j['devices'] as List? ?? const []))
            Device.fromJson(Map<String, dynamic>.from(d as Map)),
        ],
      );
}
