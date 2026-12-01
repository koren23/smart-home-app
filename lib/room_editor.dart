import 'package:flutter/material.dart';

import 'catalog.dart';
import 'home_store.dart';
import 'models.dart';

/// Add (room == null) or edit a room: name, icon, color.
Future<void> showRoomEditor(BuildContext context, HomeStore store, {Room? room}) {
  return showDialog(
    context: context,
    builder: (_) => _RoomEditor(store: store, room: room),
  );
}

Future<void> confirmDeleteRoom(BuildContext context, HomeStore store, Room room) async {
  final n = room.devices.length;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Delete "${room.name}"?'),
      content: n == 0
          ? null
          : Text('Its $n device${n == 1 ? '' : 's'} will be deleted too.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
        ),
      ],
    ),
  );
  if (ok == true) await store.deleteRoom(room.id);
}

class _RoomEditor extends StatefulWidget {
  final HomeStore store;
  final Room? room;
  const _RoomEditor({required this.store, this.room});

  @override
  State<_RoomEditor> createState() => _RoomEditorState();
}

class _RoomEditorState extends State<_RoomEditor> {
  late final TextEditingController _name;
  late String _icon;
  late int _color;

  @override
  void initState() {
    super.initState();
    final r = widget.room;
    _name = TextEditingController(text: r?.name ?? '');
    _icon = r?.iconKey ?? 'home';
    _color = r?.color ?? roomColors[widget.store.rooms.length % roomColors.length];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final r = widget.room;
    if (r == null) {
      await widget.store.addRoom(
        Room(id: newId(), name: name, iconKey: _icon, color: _color),
      );
    } else {
      await widget.store.updateRoom(r.copyWith(name: name, iconKey: _icon, color: _color));
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(_color);
    return AlertDialog(
      backgroundColor: const Color(0xFF161A22),
      title: Text(widget.room == null ? 'Add room' : 'Edit room'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              autofocus: widget.room == null,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Room name'),
            ),
            const SizedBox(height: 16),
            const Text('Icon', style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in roomIcons.entries)
                  InkWell(
                    onTap: () => setState(() => _icon = e.key),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: e.key == _icon ? accent.withValues(alpha: 0.25) : Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: e.key == _icon ? accent : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Icon(e.value,
                          color: e.key == _icon ? accent : Colors.white70, size: 22),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Color', style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in roomColors)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: c == _color ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(backgroundColor: accent),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
