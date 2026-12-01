import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';

/// Bottom sheet listing installed launchable apps, searchable.
Future<AppInfo?> pickApp(BuildContext context, String title) {
  return showModalBottomSheet<AppInfo>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xFF161A22),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _AppPicker(title: title),
  );
}

class _AppPicker extends StatefulWidget {
  final String title;
  const _AppPicker({required this.title});

  @override
  State<_AppPicker> createState() => _AppPickerState();
}

class _AppPickerState extends State<_AppPicker> {
  List<AppInfo>? _apps;
  String _query = '';

  // Installed apps are scanned once per session; later opens are instant.
  static List<AppInfo>? _cache;

  @override
  void initState() {
    super.initState();
    if (_cache != null) {
      _apps = _cache;
      return;
    }
    InstalledApps.getInstalledApps(
      withIcon: true,
      detectPlatformType: false,
    ).then((apps) {
      apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _cache = apps;
      if (mounted) setState(() => _apps = apps);
    });
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final apps = _apps
        ?.where((a) =>
            a.name.toLowerCase().contains(q) ||
            a.packageName.toLowerCase().contains(q))
        .toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              widget.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search apps',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: apps == null
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: apps.length,
                    itemBuilder: (_, i) {
                      final a = apps[i];
                      return ListTile(
                        leading: a.icon != null
                            ? Image.memory(a.icon!, width: 40, height: 40)
                            : const Icon(Icons.android, size: 40),
                        title: Text(a.name),
                        subtitle: Text(
                          a.packageName,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.white38),
                        ),
                        onTap: () => Navigator.pop(context, a),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
