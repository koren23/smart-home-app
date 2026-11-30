import 'package:flutter/material.dart';

import 'app_picker.dart';
import 'devices.dart';
import 'link_store.dart';

class DeviceCard extends StatelessWidget {
  final Device device;
  final Color accent;
  final LinkStore store;

  const DeviceCard({
    super.key,
    required this.device,
    required this.accent,
    required this.store,
  });

  Future<void> _open(BuildContext context, AppTarget target) async {
    if (store.linkFor(target) == null) {
      await _relink(context, target);
      return;
    }
    final ok = await store.launch(target);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't open ${target.appName}")),
      );
    }
  }

  Future<void> _relink(BuildContext context, AppTarget target) async {
    final app = await pickApp(
      context,
      'Which app controls "${device.name}"? (${target.appName})',
    );
    if (app != null) await store.setLink(target, app);
  }

  Future<void> _longPress(BuildContext context) async {
    if (device.secondary == null) {
      return _relink(context, device.primary);
    }
    final target = await showModalBottomSheet<AppTarget>(
      context: context,
      backgroundColor: const Color(0xFF161A22),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final t in [device.primary, device.secondary!])
              ListTile(
                leading: const Icon(Icons.link_rounded),
                title: Text('Change app for ${t.appName}'),
                onTap: () => Navigator.pop(ctx, t),
              ),
          ],
        ),
      ),
    );
    if (target != null && context.mounted) await _relink(context, target);
  }

  @override
  Widget build(BuildContext context) {
    final link = store.linkFor(device.primary);
    final linked = link != null;

    return Material(
      color: const Color(0xFF1A1F2B),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, device.primary),
        onLongPress: () => _longPress(context),
        splashColor: accent.withValues(alpha: 0.25),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: accent.withValues(alpha: 0.18)),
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
                    child: Icon(device.icon, color: accent, size: 24),
                  ),
                  const Spacer(),
                  if (device.secondary != null)
                    _SecondaryButton(
                      label: device.secondaryLabel ?? device.secondary!.appName,
                      accent: accent,
                      onTap: () => _open(context, device.secondary!),
                    ),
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
              Text(
                device.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (linked && link.icon != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.memory(link.icon!, width: 18, height: 18),
                    )
                  else
                    Icon(
                      linked ? Icons.apps_rounded : Icons.link_off_rounded,
                      size: 16,
                      color: linked ? Colors.white38 : Colors.orangeAccent,
                    ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      linked ? link.name : 'Tap to link',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: linked ? Colors.white60 : Colors.orangeAccent,
                      ),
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

class _SecondaryButton extends StatelessWidget {
  final String label;
  final Color accent;
  final VoidCallback onTap;

  const _SecondaryButton({
    required this.label,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.settings_remote_rounded, size: 14, color: accent),
              const SizedBox(width: 4),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}
