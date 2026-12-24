import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../media/files_channel.dart';
import '../state/attachments.dart' show formatBytes;
import '../ui/chat/image_viewer.dart' show ImageViewerPage;
import '../ui/settings/settings_widgets.dart';
import '../ui/shell/page_frame.dart';
import 'media_cache.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _date(DateTime date) {
  final local = date.toLocal();
  return '${local.year}-${_two(local.month)}-${_two(local.day)} ${_two(local.hour)}:${_two(local.minute)}';
}

/// Settings row: shows the cache size and opens the browser.
class GatewayCacheSettingsTile extends StatefulWidget {
  const GatewayCacheSettingsTile({super.key});
  @override
  State<GatewayCacheSettingsTile> createState() => _GatewayCacheSettingsTileState();
}

class _GatewayCacheSettingsTileState extends State<GatewayCacheSettingsTile> {
  Future<(int, int)>? _summary;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _summary = GatewayMediaCache.instance.list().then(
      (entries) => (entries.length, entries.fold<int>(0, (sum, entry) => sum + entry.bytes)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<(int, int)>(
      future: _summary,
      builder: (context, snapshot) {
        final data = snapshot.data;
        return SettingsTile(
          key: const ValueKey('gateway-media-cache'),
          icon: Icons.perm_media_outlined,
          title: l.ocCacheTitle,
          subtitle: data == null ? l.ocCacheCalculating : l.ocCacheSummary(data.$1, formatBytes(data.$2)),
          onTap: () async {
            await Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const GatewayMediaCachePage()));
            if (mounted) setState(_reload);
          },
        );
      },
    );
  }
}

class GatewayMediaCachePage extends StatefulWidget {
  const GatewayMediaCachePage({super.key});
  @override
  State<GatewayMediaCachePage> createState() => _GatewayMediaCachePageState();
}

class _GatewayMediaCachePageState extends State<GatewayMediaCachePage> {
  Future<List<GatewayMediaEntry>>? _entries;
  String _filter = 'all';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _entries = GatewayMediaCache.instance.list();
    });
  }

  Future<void> _delete(GatewayMediaEntry entry) async {
    await GatewayMediaCache.instance.remove(entry.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.ocCacheDeleted)));
    _reload();
  }

  Future<void> _clear() async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l.ocCacheClearTitle),
        content: Text(l.ocCacheClearBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l.ocCacheClearConfirm)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    await GatewayMediaCache.instance.clear();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _filter = 'all';
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.ocCacheRemoved)));
    _reload();
  }

  void _openImage(GatewayMediaEntry entry) {
    Navigator.of(context).push<void>(ImageViewerPage.route(title: entry.name, image: FileImage(entry.file)));
  }

  Future<void> _openFile(GatewayMediaEntry entry) async {
    try {
      await const FilesChannel().open(entry.file.path, name: entry.name);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.ocCacheOpenFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppPage.list(
      title: l.ocCacheTitle,
      children: [
        FutureBuilder<List<GatewayMediaEntry>>(
          future: _entries,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done && !snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final all = snapshot.data ?? const <GatewayMediaEntry>[];
            final total = all.fold<int>(0, (sum, entry) => sum + entry.bytes);
            final counts = {
              for (final kind in const ['image', 'video', 'audio', 'file'])
                kind: all.where((entry) => entry.kind == kind).length,
            };
            final shown = _filter == 'all' ? all : all.where((entry) => entry.kind == _filter).toList();
            final theme = Theme.of(context);
            final images = shown.where((entry) => entry.kind == 'image').toList();
            final files = shown.where((entry) => entry.kind != 'image').toList();
            Widget grid(List<GatewayMediaEntry> items) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final entry = items[index];
                  return _ImageTile(
                    key: ValueKey('cache-image-${entry.id}'),
                    entry: entry,
                    onOpen: () => _openImage(entry),
                    onDelete: () => _delete(entry),
                  );
                },
              ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.ocCacheSummary(all.length, formatBytes(total)),
                          key: const ValueKey('cache-summary'),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey('cache-clear'),
                        onPressed: all.isEmpty || _busy ? null : _clear,
                        icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                        label: Text(l.ocCacheClear),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (final item in [
                        ('all', l.ocCacheAll, all.length),
                        ('image', l.ocCacheImages, counts['image']!),
                        ('video', l.ocCacheVideos, counts['video']!),
                        ('audio', l.ocCacheAudios, counts['audio']!),
                        ('file', l.ocCacheOther, counts['file']!),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: ValueKey('cache-filter-${item.$1}'),
                            label: Text('${item.$2} ${item.$3}'),
                            selected: _filter == item.$1,
                            onSelected: (_) => setState(() => _filter = item.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                if (all.isEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 48, 24, 8),
                    child: Icon(Icons.perm_media_outlined, size: 48, color: theme.colorScheme.outline),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
                    child: Text(l.ocCacheEmpty, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(l.ocCacheEmptyHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                  ),
                ] else if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(l.ocCacheEmpty, textAlign: TextAlign.center),
                  )
                else ...[
                  if (images.isNotEmpty) grid(images),
                  for (final entry in files)
                    ListTile(
                      key: ValueKey('cache-file-${entry.id}'),
                      leading: Icon(
                        entry.kind == 'video'
                            ? Icons.movie_outlined
                            : entry.kind == 'audio'
                            ? Icons.music_note
                            : Icons.insert_drive_file_outlined,
                      ),
                      title: Text(entry.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${formatBytes(entry.bytes)} · ${entry.mime} · ${_date(entry.createdAt)}'),
                      trailing: IconButton(
                        key: ValueKey('cache-delete-${entry.id}'),
                        tooltip: l.commonDelete,
                        onPressed: () => _delete(entry),
                        icon: const Icon(Icons.delete_outline),
                      ),
                      onTap: () => _openFile(entry),
                    ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({super.key, required this.entry, required this.onOpen, required this.onDelete});
  final GatewayMediaEntry entry;
  final VoidCallback onOpen, onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Material(
            color: scheme.surfaceContainerHighest,
            child: InkWell(
              onTap: onOpen,
              child: Image.file(
                entry.file,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined, color: scheme.outline),
              ),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Material(
              color: Colors.black.withValues(alpha: .42),
              shape: const CircleBorder(),
              child: InkWell(
                key: ValueKey('cache-image-delete-${entry.id}'),
                customBorder: const CircleBorder(),
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
