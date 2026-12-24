import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;

/// Result of one `/healthz` probe. Null means the channel was unreachable.
class ChannelProbe {
  const ChannelProbe(this.ms, this.status);
  final int ms, status;
}

typedef ChannelProber = Future<ChannelProbe?> Function(String url);

enum ChannelEditResult { ok, invalid, duplicate, full }

/// Validation shared with the connection dialog: no credentials, query or
/// fragment, and plain ws:// is limited to this device.
String? normalizeChannelAddress(String raw) {
  final text = raw.trim();
  final uri = Uri.tryParse(text);
  if (uri == null ||
      !['ws', 'wss'].contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.scheme == 'ws' && !['localhost', '127.0.0.1', '::1'].contains(uri.host))) {
    return null;
  }
  final path = uri.path.endsWith('/') ? uri.path.substring(0, uri.path.length - 1) : uri.path;
  return uri.replace(path: path).toString();
}

/// Hosts that front the same Gateway, set at build time as `a.example=b.example,…`
/// (`--dart-define=CLAW_PAIRED_HOSTS=…`). Connecting to one offers the other as a
/// channel straight away. Empty by default: channels are then added in the app.
/// A saved per-base configuration always takes precedence over this.
const _pairedHostsDefine = String.fromEnvironment('CLAW_PAIRED_HOSTS');

Map<String, String> parsePairedHosts(String raw) {
  final pairs = <String, String>{};
  for (final entry in raw.toLowerCase().split(',')) {
    final hosts = entry.split('=').map((h) => h.trim()).toList();
    if (hosts.length != 2 || hosts.any((h) => h.isEmpty) || hosts[0] == hosts[1]) continue;
    pairs[hosts[0]] = hosts[1];
    pairs[hosts[1]] = hosts[0];
  }
  return pairs;
}

@visibleForTesting
Map<String, String> pairedHosts = parsePairedHosts(_pairedHostsDefine);

List<String> presetChannels(String base) {
  final uri = Uri.tryParse(base);
  if (uri == null) return const [];
  final other = pairedHosts[uri.host.toLowerCase()];
  final defaultPort = uri.scheme == 'wss' ? 443 : 80;
  if (other == null || uri.hasPort && uri.port != defaultPort) return const [];
  return ['${uri.scheme}://$other'];
}

const maxGatewayChannels = 8;

class ChannelConfig {
  const ChannelConfig({this.extra = const [], this.mode = 'auto'});
  final List<String> extra;
  final String mode;

  Map<String, dynamic> toJson() => {'extra': extra, 'mode': mode};

  static ChannelConfig parse(dynamic raw) {
    if (raw is! Map) return const ChannelConfig();
    final extra = <String>[];
    for (final value in raw['extra'] is List ? raw['extra'] as List : const []) {
      if (value is! String) continue;
      final url = normalizeChannelAddress(value);
      if (url != null && !extra.contains(url)) extra.add(url);
    }
    final mode = raw['mode'];
    return ChannelConfig(
      extra: extra.take(maxGatewayChannels - 1).toList(),
      mode: mode is String && mode.isNotEmpty ? mode : 'auto',
    );
  }
}

String encodeChannelStore(Map<String, ChannelConfig> store) =>
    jsonEncode({for (final e in store.entries) e.key: e.value.toJson()});

Map<String, ChannelConfig> decodeChannelStore(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    final data = jsonDecode(raw);
    if (data is! Map) return {};
    return {
      for (final e in data.entries)
        if (e.key is String) e.key as String: ChannelConfig.parse(e.value),
    };
  } on FormatException {
    return {};
  }
}

/// One bounded GET /healthz on the channel's HTTP origin. Never sends the
/// Gateway token or the device identity; redirects are not followed.
Future<ChannelProbe?> probeGatewayChannel(String url, {Duration timeout = const Duration(milliseconds: 1800)}) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return null;
  final scheme = switch (uri.scheme) {
    'ws' => 'http',
    'wss' => 'https',
    'http' => 'http',
    'https' => 'https',
    _ => null,
  };
  if (scheme == null || uri.userInfo.isNotEmpty || uri.hasQuery) return null;
  final basePath = uri.path.isEmpty || uri.path == '/'
      ? ''
      : uri.path.endsWith('/')
      ? uri.path.substring(0, uri.path.length - 1)
      : uri.path;
  final target = uri.replace(scheme: scheme, path: '$basePath/healthz');
  final http = HttpClient()..connectionTimeout = timeout;
  final watch = Stopwatch()..start();
  try {
    final request = await http.getUrl(target).timeout(timeout);
    request.followRedirects = false;
    final response = await request.close().timeout(timeout);
    return ChannelProbe(watch.elapsedMilliseconds, response.statusCode);
  } on Object {
    return null;
  } finally {
    http.close(force: true);
  }
}

/// ClawDock's ordering: measure the batch concurrently, settle soon after the
/// first healthy response, prefer healthy then 3xx/4xx then unfinished then
/// unreachable then 5xx, and order each tier by latency. Ties are stable.
Future<List<String>> orderChannelCandidates({
  required List<String> channels,
  required String mode,
  ChannelProber prober = probeGatewayChannel,
  Duration collectWait = const Duration(milliseconds: 90),
  Duration chooseWait = const Duration(milliseconds: 1200),
  void Function(String url, ChannelProbe? result)? onResult,
}) async {
  if (channels.length < 2) return List.of(channels);
  if (mode != 'auto' && channels.contains(mode)) {
    return [mode, ...channels.where((url) => url != mode)];
  }
  final results = <String, ChannelProbe?>{};
  final finished = <String>{};
  final done = Completer<void>();
  Timer? settle, deadline;

  void finish() {
    settle?.cancel();
    deadline?.cancel();
    if (!done.isCompleted) done.complete();
  }

  deadline = Timer(chooseWait, finish);
  for (final url in channels) {
    unawaited(
      Future.sync(() => prober(url)).catchError((Object _) => null).then((result) {
        if (done.isCompleted) return;
        results[url] = result;
        finished.add(url);
        onResult?.call(url, result);
        if (finished.length == channels.length) {
          finish();
        } else if (result != null && result.status < 300 && settle == null) {
          settle = Timer(collectWait, finish);
        }
      }),
    );
  }
  if (!done.isCompleted) await done.future;
  int tier(String url) {
    if (!finished.contains(url)) return 2;
    final result = results[url];
    if (result == null) return 3;
    return result.status < 300
        ? 0
        : result.status < 500
        ? 1
        : 4;
  }

  int latency(String url) => results[url]?.ms ?? 0;
  final indexed = [for (final (i, url) in channels.indexed) (i, url)];
  indexed.sort((a, b) {
    final byTier = tier(a.$2).compareTo(tier(b.$2));
    if (byTier != 0) return byTier;
    final byLatency = latency(a.$2).compareTo(latency(b.$2));
    return byLatency != 0 ? byLatency : a.$1.compareTo(b.$1);
  });
  return [for (final item in indexed) item.$2];
}
