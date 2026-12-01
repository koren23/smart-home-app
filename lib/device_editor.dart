import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';

import 'app_picker.dart';
import 'catalog.dart';
import 'home_store.dart';
import 'models.dart';

const sheetColor = Color(0xFF161A22);

/// Add (device == null) or edit a device: name, icon, room, app.
Future<void> showDeviceEditor(
  BuildContext context,
  HomeStore store, {
  Device? device,
  required String roomId,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: sheetColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _DeviceEditor(store: store, device: device, roomId: roomId),
  );
}

class _DeviceEditor extends StatefulWidget {
  final HomeStore store;
  final Device? device;
  final String roomId;
  const _DeviceEditor({required this.store, this.device, required this.roomId});

  @override
  State<_DeviceEditor> createState() => _DeviceEditorState();
}

class _DeviceEditorState extends State<_DeviceEditor> {
  late final TextEditingController _name;
  late String _icon;
  late String _roomId;
  String? _package;
  String? _appName;
  AppInfo? _pickedApp;

  bool get _isNew => widget.device == null;

  @override
  void initState() {
    super.initState();
    final d = widget.device;
    _name = TextEditingController(text: d?.name ?? '');
    _icon = d?.iconKey ?? 'remote';
    _roomId = widget.roomId;
    _package = d?.package;
    _appName = d?.appName;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickApp() async {
    final app = await pickApp(context, 'Which app opens this device?');
    if (app == null) return;
    setState(() {
      _pickedApp = app;
      _package = app.packageName;
      _appName = app.name;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Give the device a name')));
      return;
    }
    if (_pickedApp != null) widget.store.cacheApp(_pickedApp!);
    final device = (widget.device ??
            Device(id: newId(), name: name, iconKey: _icon))
        .copyWith(
      name: name,
      iconKey: _icon,
      package: _package,
      appName: _appName,
      clearApp: _package == null,
    );
    await widget.store.saveDevice(device, _roomId);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${widget.device!.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.store.deleteDevice(widget.device!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final rooms = widget.store.rooms;
    final accent = Color(rooms.firstWhere((r) => r.id == _roomId).color);
    final appIcon = _pickedApp?.icon ??
        (widget.device != null ? widget.store.appFor(widget.device!)?.icon : null);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(_isNew ? 'Add device' : 'Edit device',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: _input('Name', Icons.edit_rounded),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _roomId,
              decoration: _input('Room', Icons.meeting_room_rounded),
              dropdownColor: sheetColor,
              items: [
                for (final r in rooms)
                  DropdownMenuItem(value: r.id, child: Text(r.name)),
              ],
              onChanged: (v) => setState(() => _roomId = v!),
            ),
            const SizedBox(height: 12),
            // App row
            Material(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickApp,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      if (appIcon != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(appIcon, width: 32, height: 32),
                        )
                      else
                        Icon(
                          _package == null ? Icons.link_off_rounded : Icons.apps_rounded,
                          size: 32,
                          color: _package == null ? Colors.orangeAccent : Colors.white54,
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('App',
                                style: TextStyle(fontSize: 12, color: Colors.white54)),
                            Text(
                              _appName ?? _package ?? 'Choose app',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Icon', style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in deviceIcons.entries)
                  _IconChoice(
                    icon: e.value,
                    selected: e.key == _icon,
                    accent: accent,
                    onTap: () => setState(() => _icon = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (!_isNew)
                  TextButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    label: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _input(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white10,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );

class _IconChoice extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.25) : Colors.white10,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? accent : Colors.transparent, width: 2),
        ),
        child: Icon(icon, color: selected ? accent : Colors.white70),
      ),
    );
  }
}
