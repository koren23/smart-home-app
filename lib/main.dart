import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'catalog.dart';
import 'device_card.dart';
import 'home_store.dart';
import 'models.dart';
import 'room_editor.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const SmartHomeApp());
}

const _bg = Color(0xFF0E1117);

class SmartHomeApp extends StatelessWidget {
  const SmartHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Home',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C8CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final store = HomeStore();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.dispose();
    super.dispose();
  }

  // Cheap: only fetches icons for apps not cached yet (no full rescan).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !store.loading) store.refreshIcons();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final edit = store.editMode;
        return PopScope(
          canPop: !edit,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && edit) store.toggleEdit();
          },
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverSafeArea(
                  bottom: false,
                  sliver: SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 12, 8),
                    sliver: SliverToBoxAdapter(child: _header(context, edit)),
                  ),
                ),
                if (store.loading)
                  const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  for (final room in store.rooms) ..._room(context, room, edit),
                  if (store.rooms.isEmpty && !edit)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text('No rooms yet — tap ✏️ to add one',
                            style: TextStyle(color: Colors.white38)),
                      ),
                    ),
                  if (edit)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: OutlinedButton.icon(
                          onPressed: () => showRoomEditor(context, store),
                          icon: const Icon(Icons.add_home_rounded),
                          label: const Text('Add room'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, bool edit) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart Home',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                edit
                    ? 'Tap a device to edit it'
                    : 'Tap to open · long-press to edit',
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
            ],
          ),
        ),
        edit
            ? FilledButton.icon(
                onPressed: store.toggleEdit,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Done'),
              )
            : IconButton.filledTonal(
                onPressed: store.toggleEdit,
                icon: const Icon(Icons.edit_rounded),
                tooltip: 'Edit rooms & devices',
              ),
      ],
    );
  }

  List<Widget> _room(BuildContext context, Room room, bool edit) {
    final accent = Color(room.color);
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(20, 20, edit ? 4 : 20, 10),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              Icon(roomIcon(room.iconKey), size: 18, color: accent),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  room.name.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(height: 1, color: accent.withValues(alpha: 0.2)),
              ),
              if (edit)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: accent),
                  onSelected: (v) {
                    if (v == 'edit') showRoomEditor(context, store, room: room);
                    if (v == 'delete') confirmDeleteRoom(context, store, room);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit room')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete room', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
          children: [
            for (final d in room.devices)
              DeviceCard(key: ValueKey(d.id), device: d, room: room, store: store),
            if (edit) AddDeviceCard(room: room, store: store),
          ],
        ),
      ),
      if (!edit && room.devices.isEmpty)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('No devices', style: TextStyle(color: Colors.white38)),
          ),
        ),
    ];
  }
}
