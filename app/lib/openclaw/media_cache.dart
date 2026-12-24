import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

/// Stable id for a cache entry. Sources are hashed so paths and query tokens
/// never appear as filenames.
String gatewayCacheId(Iterable<Object?> parts) =>
    sha256.convert(utf8.encode(parts.map((part) => part ?? '').join('\u001f'))).toString();

String? gatewayMediaExtension(String name, String mime) {
  final dot = name.lastIndexOf('.');
  if (dot > 0) {
    final ext = name.substring(dot + 1).toLowerCase();
    if (RegExp(r'^[a-z0-9]{1,8}$').hasMatch(ext)) return '.$ext';
  }
  return switch (mime.toLowerCase()) {
    'image/jpeg' => '.jpg',
    'image/png' => '.png',
    'image/gif' => '.gif',
    'image/webp' => '.webp',
    'image/heic' => '.heic',
    'video/mp4' => '.mp4',
    'video/quicktime' => '.mov',
    'audio/mpeg' => '.mp3',
    'audio/mp4' => '.m4a',
    'audio/wav' || 'audio/x-wav' => '.wav',
    'audio/ogg' => '.ogg',
    _ => null,
  };
}

String gatewayMediaKind(String mime, String name) {
  final type = mime.toLowerCase();
  if (type.startsWith('image/')) return 'image';
  if (type.startsWith('video/')) return 'video';
  if (type.startsWith('audio/')) return 'audio';
  final ext = gatewayMediaExtension(name, '');
  if (const ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.heic', '.heif', '.bmp'].contains(ext)) return 'image';
  if (const ['.mp4', '.mov', '.m4v', '.mkv', '.webm'].contains(ext)) return 'video';
  if (const ['.mp3', '.wav', '.m4a', '.flac', '.ogg', '.aac'].contains(ext)) return 'audio';
  return 'file';
}

String gatewayCacheName(String name) {
  final base = name.split(RegExp(r'[/\\]')).last.replaceAll(RegExp(r'[\x00-\x1f\x7f]'), '_');
  return base.isEmpty || base == '.' || base == '..' ? 'file' : base;
}

class GatewayMediaEntry {
  GatewayMediaEntry({
    required this.id,
    required this.file,
    required this.name,
    required this.mime,
    required this.kind,
    required this.bytes,
    required this.createdAt,
  });

  final String id;
  final File file;
  final String name, mime, kind;
  final int bytes;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'file': file.uri.pathSegments.last,
    'name': name,
    'mime': mime,
    'kind': kind,
    'bytes': bytes,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  static GatewayMediaEntry? fromJson(String id, Object? raw, Directory directory) {
    if (raw is! Map) return null;
    final fileName = raw['file'];
    if (fileName is! String || fileName.isEmpty || fileName.contains('/') || fileName.contains(r'\\')) {
      return null;
    }
    final name = raw['name'];
    final mime = raw['mime'];
    final kind = raw['kind'];
    final bytes = raw['bytes'];
    final createdAt = raw['createdAt'];
    if (name is! String || mime is! String || kind is! String || bytes is! num || createdAt is! num) return null;
    return GatewayMediaEntry(
      id: id,
      file: File('${directory.path}/$fileName'),
      name: name,
      mime: mime,
      kind: kind,
      bytes: bytes.toInt(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt.toInt()),
    );
  }
}

/// Persistent cache for media already fetched from a Gateway. Files live under
/// application support with an atomically replaced JSON index; a file is only
/// announced after its bytes are fully on disk.
class GatewayMediaCache {
  GatewayMediaCache({Future<Directory> Function()? directory, this.maxBytes = 512 * 1024 * 1024})
    : _directoryProvider = directory ?? _defaultDirectory;

  static GatewayMediaCache instance = GatewayMediaCache();

  static Future<Directory> _defaultDirectory() async {
    // The iOS app container's HOME is the same sandbox root path_provider
    // reports; deriving it avoids a platform round-trip before images can use
    // the cache. Widget tests use a private temp directory so they never wait
    // on a platform channel that has no test host and never touch the home dir.
    if (Platform.isIOS) {
      final home = Platform.environment['HOME'];
      if (home != null && home.isNotEmpty) {
        return Directory('$home/Library/Application Support/claw-go-media-cache');
      }
    }
    if (Platform.environment['FLUTTER_TEST'] == 'true') {
      return Directory('${Directory.systemTemp.path}/claw-go-media-cache-test-$pid');
    }
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/gateway-media-cache');
  }

  final Future<Directory> Function() _directoryProvider;
  final int maxBytes;
  static const maxFileBytes = 100 * 1024 * 1024;
  String? _lastDirectoryPath;
  Map<String, GatewayMediaEntry>? _index;
  Future<void>? _tail;

  Future<T> _locked<T>(Future<T> Function() action) async {
    while (_tail != null) {
      try {
        await _tail;
      } on Object {
        // The previous operation's own caller handles its error.
      }
    }
    final gate = Completer<void>();
    _tail = gate.future;
    try {
      return await action();
    } finally {
      if (identical(_tail, gate.future)) _tail = null;
      if (!gate.isCompleted) gate.complete();
    }
  }

  Future<Directory> _directory() async {
    final directory = await _directoryProvider();
    // Tests and host migrations can change the app container path; never reuse
    // an index that belonged to the previous directory.
    if (_lastDirectoryPath != directory.path) {
      _lastDirectoryPath = directory.path;
      _index = null;
    }
    if (!directory.existsSync()) directory.createSync(recursive: true);
    return directory;
  }

  Map<String, GatewayMediaEntry> _loadIndex(Directory directory) {
    if (_index != null) return _index!;
    final entries = <String, GatewayMediaEntry>{};
    try {
      final index = File('${directory.path}/index.json');
      if (index.existsSync()) {
        final raw = jsonDecode(index.readAsStringSync());
        if (raw is Map) {
          for (final item in raw.entries) {
            if (item.key is! String) continue;
            final entry = GatewayMediaEntry.fromJson(item.key as String, item.value, directory);
            if (entry != null && entry.file.existsSync()) entries[item.key as String] = entry;
          }
        }
      }
    } on Object {
      // A damaged index must not take down loading; next write replaces it.
    }
    return _index = entries;
  }

  void _writeIndex(Directory directory, Map<String, GatewayMediaEntry> entries) {
    final index = File('${directory.path}/index.json');
    final temporary = File('${index.path}.tmp');
    temporary.writeAsStringSync(
      jsonEncode({for (final item in entries.entries) item.key: item.value.toJson()}),
      flush: true,
    );
    temporary.renameSync(index.path);
  }

  void _trim(Directory directory, Map<String, GatewayMediaEntry> entries, String keep) {
    var total = entries.values.fold<int>(0, (sum, entry) => sum + entry.bytes);
    if (total <= maxBytes) return;
    final oldestFirst = entries.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final entry in oldestFirst) {
      if (total <= maxBytes) break;
      if (entry.id == keep) continue;
      entries.remove(entry.id);
      total -= entry.bytes;
      try {
        if (entry.file.existsSync()) entry.file.deleteSync();
      } on Object {
        // The previous file is no longer referenced; leaving it is harmless.
      }
    }
  }

  Future<GatewayMediaEntry?> lookup(String id) => _locked(() async {
    try {
      final directory = await _directory();
      final entries = _loadIndex(directory);
      final entry = entries[id];
      if (entry != null && entry.file.existsSync()) return entry;
      if (entry != null) entries.remove(id);
    } on Object {
      // Cache lookup is best-effort; the caller falls back to the network.
    }
    return null;
  });

  Future<GatewayMediaEntry?> putBytes({
    required String id,
    required String name,
    required String mime,
    required List<int> bytes,
  }) => _locked(() async {
    if (bytes.isEmpty || bytes.length > maxFileBytes) return null;
    try {
      final directory = await _directory();
      final entries = _loadIndex(directory);
      final cleanName = gatewayCacheName(name);
      final kind = gatewayMediaKind(mime, cleanName);
      final extension = gatewayMediaExtension(cleanName, mime);
      final file = File('${directory.path}/$id${extension ?? ''}');
      final previous = entries[id];
      if (previous != null && previous.file.path != file.path) {
        try {
          if (previous.file.existsSync()) previous.file.deleteSync();
        } on Object {
          // The previous file is no longer referenced; leaving it is harmless.
        }
      }
      final temporary = File('${file.path}.tmp');
      temporary.writeAsBytesSync(bytes, flush: true);
      temporary.renameSync(file.path);
      final entry = GatewayMediaEntry(
        id: id,
        file: file,
        name: cleanName,
        mime: mime,
        kind: kind,
        bytes: bytes.length,
        createdAt: DateTime.now(),
      );
      entries[id] = entry;
      _trim(directory, entries, id);
      _writeIndex(directory, entries);
      return entry;
    } on Object {
      return null;
    }
  });

  Future<GatewayMediaEntry?> putFile({
    required String id,
    required String name,
    required String mime,
    required File source,
  }) => _locked(() async {
    try {
      final size = await source.length();
      if (size == 0 || size > maxFileBytes) return null;
      final directory = await _directory();
      final entries = _loadIndex(directory);
      final cleanName = gatewayCacheName(name);
      final kind = gatewayMediaKind(mime, cleanName);
      final extension = gatewayMediaExtension(cleanName, mime);
      final file = File('${directory.path}/$id${extension ?? ''}');
      final previous = entries[id];
      if (previous != null && previous.file.path != file.path) {
        try {
          if (previous.file.existsSync()) previous.file.deleteSync();
        } on Object {
          // The previous file is no longer referenced; leaving it is harmless.
        }
      }
      final temporary = File('${file.path}.tmp');
      await source.copy(temporary.path);
      temporary.renameSync(file.path);
      final entry = GatewayMediaEntry(
        id: id,
        file: file,
        name: cleanName,
        mime: mime,
        kind: kind,
        bytes: size,
        createdAt: DateTime.now(),
      );
      entries[id] = entry;
      _trim(directory, entries, id);
      _writeIndex(directory, entries);
      return entry;
    } on Object {
      return null;
    }
  });

  Future<List<GatewayMediaEntry>> list() => _locked(() async {
    try {
      final directory = await _directory();
      final entries = _loadIndex(directory);
      entries.removeWhere((_, entry) => !entry.file.existsSync());
      return entries.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on Object {
      return const [];
    }
  });

  Future<void> remove(String id) => _locked(() async {
    try {
      final directory = await _directory();
      final entries = _loadIndex(directory);
      final entry = entries.remove(id);
      if (entry != null && entry.file.existsSync()) entry.file.deleteSync();
      _writeIndex(directory, entries);
    } on Object {
      // The in-memory index is invalidated so the next read reflects disk.
      _index = null;
    }
  });

  Future<void> clear() => _locked(() async {
    try {
      final directory = await _directory();
      if (directory.existsSync()) {
        for (final child in directory.listSync()) {
          try {
            if (child is File) child.deleteSync();
          } on Object {
            // Continue clearing the remaining cached files.
          }
        }
      }
      _index = {};
    } on Object {
      _index = null;
    }
  });
}
