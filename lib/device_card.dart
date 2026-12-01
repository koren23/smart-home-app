import 'package:flutter/material.dart';

import 'catalog.dart';
import 'device_editor.dart';
import 'home_store.dart';
import 'models.dart';

class DeviceCard extends StatelessWidget {
  final Device device;
  final Room room;
  final HomeStore store;

  const DeviceCard({
    super.key,
    required this.device,
    required this.room,
    required this.store,
  });

  void _edit(BuildContext context) =>
      showDeviceEditor(context, store, device: device, roomId: room.id);

  Future<void> _open(BuildContext context) async {
    if (store.editMode || device.package == null) return _edit(context);
    final ok = await store.launch(device);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Couldn't open ${device.appName ?? device.package}"),
          action: SnackBarAction(label: 'Change app', onPressed: () => _edit(context)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(room.color);
    final app = store.appFor(device);
    final linked = device.package != null;
    final missing = linked && !store.isInstalled(device);
    final edit = store.editMode;

    final String status;
    final Color statusColor;
    if (!linked) {
      status = 'Tap to choose app';
      statusColor = Colors.orangeAccent;
    } else if (missing) {
      status = '${device.appName ?? device.package} · not installed';
      statusColor = Colors.orangeAccent;
    } else {
      status = app?.name ?? device.appName ?? device.package!;
      statusColor = Colors.white60;
    }

    return Material(
      color: const Color(0xFF1A1F2B),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        onLongPress: () => _edit(context),
        splashColor: accent.withValues(alpha: 0.25),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: edit ? accent.withValues(alpha: 0.6) : accent.withValues(alpha: 0.18),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent.withValues(alpha: 0.14), Colors.transparent],
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(deviceIcon(device.iconKey), color: accent, size: 24),
                  ),
                  const Spacer(),
                  if (edit) Icon(Icons.edit_rounded, size: 18, color: accent),
                ],
              ),
              const Spacer(),
              Text(
                device.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (app?.icon != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.memory(app!.icon!, width: 18, height: 18, gaplessPlayback: true),
                    )
                  else
                    Icon(
                      linked && !missing ? Icons.apps_rounded : Icons.link_off_rounded,
                      size: 16,
                      color: statusColor,
                    ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: statusColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "+ Add device" tile shown at the end of a room in edit mode.
class AddDeviceCard extends StatelessWidget {
  final Room room;
  final HomeStore store;
  const AddDeviceCard({super.key, required this.room, required this.store});

  @override
  Widget build(BuildContext context) {
    final accent = Color(room.color);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => showDeviceEditor(context, store, roomId: room.id),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.4), width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: accent, size: 32),
              const SizedBox(height: 6),
              Text('Add device', style: TextStyle(color: accent, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
