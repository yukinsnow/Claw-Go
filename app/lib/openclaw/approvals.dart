import 'dart:async';

import 'package:openclaw_client/openclaw_client.dart';

enum ApprovalKind {
  exec('exec', 'exec'),
  plugin('plugin', 'plugin'),
  system('system-agent', 'openclaw');

  const ApprovalKind(this.wire, this.family);

  /// `kind` in `approval.resolve`.
  final String wire;

  /// Prefix of this kind's events and list method.
  final String family;
}

/// One request that waits for a person, as the review sheet shows it.
class GatewayApproval {
  const GatewayApproval({
    required this.id,
    required this.kind,
    required this.title,
    required this.text,
    required this.decisions,
    required this.expiresAt,
    this.warning = '',
    this.agentId = '',
    this.sessionKey = '',
    this.elsewhere = '',
  });

  final String id;
  final ApprovalKind kind;

  /// Empty for a command: the sheet names the kind instead.
  final String title;

  /// The whole command or change. Never shortened: it is what gets approved.
  final String text;
  final String warning, agentId, sessionKey;

  /// What may be answered here, in the Gateway's words.
  final List<String> decisions;

  /// Where a plugin wants its approval given instead; it can only be denied here.
  final String elsewhere;
  final DateTime expiresAt;

  bool get expired => !DateTime.now().isBefore(expiresAt);

  /// [record] is a requested event or a list row, [snapshot] the reviewer's view of it from
  /// `approval.get`. Null when there is nothing a person could judge.
  static GatewayApproval? parse(ApprovalKind kind, Map record, [Map? snapshot]) {
    final id = record['id'], expires = record['expiresAtMs'];
    final request = record['request'] is Map ? record['request'] as Map : const {};
    final shown = snapshot?['presentation'] is Map ? snapshot!['presentation'] as Map : const {};
    if (id is! String || id.isEmpty || expires is! num || record['canDecide'] == false) return null;
    String of(String key) => approvalText(shown[key] ?? request[key]);
    final text = switch (kind) {
      ApprovalKind.exec => approvalText(shown['commandText'] ?? request['command']),
      ApprovalKind.plugin => [of('description'), of('detail')].where((s) => s.isNotEmpty).join('\n\n'),
      // The snapshot cuts this one at 512 characters.
      ApprovalKind.system => approvalText(request['description'] ?? shown['description']),
    };
    if (text.isEmpty) return null;
    final external = shown['externalResolution'] ?? request['externalResolution'];
    final given = external is Map && external['decisions'] is List ? external['decisions'] as List : const [];
    final allowed = shown['allowedDecisions'] ?? request['allowedDecisions'];
    return GatewayApproval(
      id: id,
      kind: kind,
      title: kind == ApprovalKind.plugin ? of('title') : '',
      text: text,
      warning: of('warningText'),
      agentId: '${request['agentId'] ?? shown['agentId'] ?? ''}',
      sessionKey: '${request['sessionKey'] ?? ''}',
      elsewhere: external is Map ? approvalText(external['label']) : '',
      decisions: [
        for (final d in const ['allow-once', 'allow-always'])
          if (allowed is List && allowed.contains(d) && !given.contains(d)) d,
        'deny',
      ],
      expiresAt: DateTime.fromMillisecondsSinceEpoch(expires.toInt()),
    );
  }
}

/// Text as it really is: characters that hide or reorder others show as their code, so a command
/// cannot read as something it is not.
String approvalText(Object? raw) => raw is! String
    ? ''
    : raw.trim().replaceAllMapped(
        RegExp('[\u0000-\u0008\u000B-\u001F\u007F-\u009F\u00AD\u061C\u200B-\u200F\u2028-\u202E\u2060-\u206F\uFEFF]'),
        (m) => '\\u{${m[0]!.codeUnitAt(0).toRadixString(16)}}',
      );

/// The open approvals of one Gateway: listed after connecting, then kept up by its events.
class ApprovalInbox {
  ApprovalInbox(this._client, this._changed);

  final GatewayClient _client;
  final void Function() _changed;
  final _open = <String, GatewayApproval>{};

  /// Settled ids: a list or lookup that was already on its way must not bring one back.
  final _settled = <String>{};
  Timer? _expiry;
  int _epoch = 0;

  List<GatewayApproval> get open => _open.values.where((a) => !a.expired).toList();

  void clear() {
    _epoch++;
    _open.clear();
    _settled.clear();
    _expiry?.cancel();
  }

  /// True when [frame] was an approval event.
  bool consume(Map<String, dynamic> frame) {
    final event = frame['event'], payload = frame['payload'];
    if (event is! String || payload is! Map) return false;
    for (final kind in ApprovalKind.values) {
      if (event == '${kind.family}.approval.requested') {
        unawaited(_add(kind, payload));
        return true;
      }
      if (event == '${kind.family}.approval.resolved') {
        _settle(payload['id']);
        return true;
      }
    }
    return false;
  }

  Future<void> refresh() async {
    final epoch = _epoch, before = _open.keys.toSet(), listed = <String>{};
    await Future.wait([
      for (final kind in ApprovalKind.values)
        () async {
          try {
            final result = await _client.request('${kind.family}.approval.list');
            final rows = (result is Map ? result['approvals'] : result) as List? ?? const [];
            if (epoch != _epoch) return;
            listed.addAll([for (final row in rows.whereType<Map>()) '${row['id']}']);
            await Future.wait([for (final row in rows.whereType<Map>()) _add(kind, row)]);
          } on Object {
            // An older Gateway without this list, or a dropped connection: keep what is known.
            listed.addAll([
              for (final a in _open.values)
                if (a.kind == kind) a.id,
            ]);
          }
        }(),
    ]);
    if (epoch == _epoch) before.difference(listed).forEach(_settle);
  }

  Future<void> _add(ApprovalKind kind, Map record) async {
    final epoch = _epoch, id = record['id'];
    if (id is! String || _settled.contains(id) || _open.containsKey(id)) return;
    Map? snapshot;
    try {
      final result = await _client.request('approval.get', {'id': id});
      if (result is Map && result['approval'] is Map) snapshot = result['approval'] as Map;
      if (snapshot != null && snapshot['status'] != 'pending') return;
    } on Object {
      // The event alone carries enough to decide on.
    }
    if (epoch != _epoch || _settled.contains(id)) return;
    final approval = GatewayApproval.parse(kind, record, snapshot);
    if (approval == null || approval.expired) return;
    _open[id] = approval;
    _watchExpiry();
    _changed();
  }

  void _settle(Object? id) {
    if (id is! String) return;
    _settled.add(id);
    if (_open.remove(id) == null) return;
    _watchExpiry();
    _changed();
  }

  void _watchExpiry() {
    _expiry?.cancel();
    if (_open.isEmpty) return;
    final next = _open.values.map((a) => a.expiresAt).reduce((a, b) => a.isBefore(b) ? a : b);
    _expiry = Timer(next.difference(DateTime.now()) + const Duration(milliseconds: 50), () {
      _open.removeWhere((_, a) => a.expired);
      _changed();
      _watchExpiry();
    });
  }

  /// The decision the Gateway recorded, which is somebody else's if they were first. Null when
  /// the request ended without one.
  Future<String?> resolve(GatewayApproval approval, String decision) async {
    final result = await _client.request('approval.resolve', {
      'id': approval.id,
      'kind': approval.kind.wire,
      'decision': decision,
    });
    _settle(approval.id);
    final recorded = result is Map && result['approval'] is Map ? (result['approval'] as Map)['decision'] : null;
    return recorded is String ? recorded : null;
  }

  void dispose() => clear();
}
