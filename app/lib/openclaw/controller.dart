import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:openclaw_client/openclaw_client.dart';

import '../state/offline_snapshot.dart';
import 'admin_access.dart';
import 'approvals.dart';
import 'channels.dart';
import 'image_blocks.dart';

/// Safe diagnostic: never includes an address, keychain value or server text.
class HostRemovalException implements Exception {
  HostRemovalException(this.stage, Object cause)
    : code = cause is PlatformException && cause.details is int ? '${cause.details}' : 'failed';
  final String stage, code;
  @override
  String toString() => '$stage/$code';
}

class ClawController extends ChangeNotifier {
  ClawController({
    GatewayClient? client,
    OfflineSnapshotStore? snapshots,
    this.profileId,
    FlutterSecureStorage? storage,
  }) : client = client ?? GatewayClient(),
       snapshots = snapshots ?? OfflineSnapshotStore(),
       storage = storage ?? const FlutterSecureStorage();
  final String? profileId;
  String _key(String name) => profileId == null ? 'claw.$name' : 'claw.host.$profileId.$name';
  Future<void> Function()? onConfigured;
  final OfflineSnapshotStore snapshots;
  String? sshId;
  String? _sessionSshId;
  String? transportAddress;

  /// Extra addresses of the same Gateway plus the selection mode, by main
  /// address. Never part of the device identity or cache key.
  Map<String, ChannelConfig> _channelConfigs = {};
  final Map<String, ChannelProbe?> channelProbes = {};
  String? connectedChannel;
  late final approvals = ApprovalInbox(client, changed);
  late final admin = AdminAccess(client, storage, _key('admin'), changed);
  ChannelProber channelProber = probeGatewayChannel;
  Duration channelCollectWait = const Duration(milliseconds: 90);
  Duration channelChooseWait = const Duration(milliseconds: 1200);
  bool _probingChannels = false;
  bool get probingChannels => _probingChannels;
  Future<String> Function(String, String?)? resolveAddress;
  Future<void> Function()? closeTransport;
  final _histories = <String, List<Map<String, dynamic>>>{};
  String get _cacheScope => OfflineSnapshotStore.digest([
    'gateway',
    address,
    token,
    ?sshId,
    if (profileId != null && profileId != 'legacy') profileId!,
  ]);

  // Small per-host UI state kept apart from the (large, droppable) offline
  // snapshot so sidebar filters and the last open chat survive relaunches.
  bool _prefsLoaded = false, _prefsTouched = false, _loading = false;
  bool get loading => _loading;
  String? _prefsWritten;
  Future<void> _prefWrites = Future.value();
  Future<void> _savePrefs() {
    if (!_prefsLoaded || address.isEmpty || disposed) return _prefWrites;
    final encoded = jsonEncode({
      'scope': _cacheScope,
      'hideUnnamed': hideUnnamedSessions,
      'hideChild': hideChildSessions,
      'hideAutomation': hideAutomationSessions,
      'agent': selectedAgent,
      'group': selectedGroup,
      'selected': sessionKey,
    });
    if (encoded == _prefsWritten) return _prefWrites;
    _prefsWritten = encoded;
    return _prefWrites = _prefWrites.then((_) => storage.write(key: _key('ui'), value: encoded)).catchError((Object _) {
      if (_prefsWritten == encoded) _prefsWritten = null;
    });
  }

  Future<void> _save() {
    unawaited(_savePrefs());
    final histories = {
      for (final entry in _histories.entries)
        entry.key: [
          for (final row in entry.value)
            row.containsKey('_sentImages') ? (Map<String, dynamic>.of(row)..remove('_sentImages')) : row,
        ],
    };
    Map<String, dynamic> snapshot() => {
      'sessions': sessions,
      'groups': sessionGroups,
      'groupFilter': selectedGroup,
      'agentFilter': selectedAgent,
      'hideUnnamedSessions': hideUnnamedSessions,
      'hideChildSessions': hideChildSessions,
      'hideAutomationSessions': hideAutomationSessions,
      'selected': sessionKey,
      'histories': histories,
    };
    // Prefer recent conversations when the aggregate exceeds the disk budget.
    while (utf8.encode(jsonEncode(snapshot())).length > OfflineSnapshotStore.maxBytes && histories.isNotEmpty) {
      final oldest = histories.keys.firstWhere((key) => key != sessionKey, orElse: () => histories.keys.first);
      final rows = histories[oldest]!;
      if (histories.length == 1 && rows.length > 1) {
        histories[oldest] = rows.sublist(rows.length ~/ 2);
      } else {
        histories.remove(oldest);
      }
    }
    return snapshots.write(_cacheScope, snapshot());
  }

  Future<void> _restore() async {
    final scope = _cacheScope, selection = _selection, connection = _connectionRevision;
    Map? prefs;
    try {
      final raw = await storage.read(key: _key('ui'));
      if (raw != null) prefs = jsonDecode(raw) as Map;
    } on Object {
      prefs = null;
    }
    final cached = await snapshots.read(scope);
    if (disposed || scope != _cacheScope) return;
    _prefsLoaded = true;
    if (!_prefsTouched) {
      bool flag(String pref, String legacy) => (prefs?[pref] ?? cached?[legacy]) == true;
      hideUnnamedSessions = flag('hideUnnamed', 'hideUnnamedSessions');
      hideChildSessions = flag('hideChild', 'hideChildSessions');
      hideAutomationSessions = flag('hideAutomation', 'hideAutomationSessions');
    }
    if (selection != _selection || connection != _connectionRevision) {
      changed();
      return;
    }
    if (cached != null) _restoreSnapshot(cached);
    if (prefs != null && prefs['scope'] == scope) {
      if (prefs['agent'] is String) selectedAgent = prefs['agent'] as String;
      if (prefs.containsKey('group')) selectedGroup = prefs['group'] as String?;
      final key = prefs['selected'] is String ? prefs['selected'] as String : '';
      if (key != sessionKey) {
        sessionKey = key;
        messages = _histories[key] ?? [];
        readingCache = messages.isNotEmpty;
      }
    }
    changed();
  }

  void _restoreSnapshot(Map<String, dynamic> cached) {
    try {
      sessions = (cached['sessions'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      sessionGroups = (cached['groups'] as List? ?? []).whereType<String>().toList();
      selectedGroup = cached['groupFilter'] as String?;
      selectedAgent = cached['agentFilter'] as String? ?? 'main';
      _histories.clear();
      for (final entry in (cached['histories'] as Map).entries) {
        _histories[entry.key as String] = (entry.value as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      sessionKey = cached['selected'] as String? ?? '';
      messages = _histories[sessionKey] ?? [];
      readingCache = messages.isNotEmpty;
    } on Object {
      sessions = [];
      sessionGroups = [];
      selectedGroup = null;
      selectedAgent = 'main';
      groupCatalogSupported = false;
      messages = [];
      sessionKey = '';
      _histories.clear();
    }
  }

  void _rememberHistory() {
    readingCache = false;
    _histories.remove(sessionKey);
    _histories[sessionKey] = messages;
    while (_histories.length > 20) {
      _histories.remove(_histories.keys.first);
    }
    unawaited(_save());
  }

  final GatewayClient client;
  final FlutterSecureStorage storage;
  StreamSubscription<Map<String, dynamic>>? _events;
  String address = '', token = '', error = '', sessionKey = '';
  bool busy = false, sending = false, disposed = false, readingCache = false;
  List<Map<String, dynamic>> sessions = [], messages = [], models = [], agents = [];
  String? selectedAgent = 'main';
  bool hideUnnamedSessions = false, hideChildSessions = false, hideAutomationSessions = false;
  bool isUnnamedSession(Map<String, dynamic> row) {
    final key = row['key'];
    return key is String &&
        key.startsWith('agent:') &&
        (row['displayName'] as String? ?? '').trim().isEmpty &&
        (row['label'] as String? ?? '').trim().isEmpty;
  }

  bool isChildSession(Map<String, dynamic> row) {
    final key = row['key'];
    final depth = row['spawnDepth'];
    final parent = row['spawnedBy'];
    return (key is String && key.contains(':subagent:')) ||
        (depth is num && depth > 0) ||
        (parent is String && parent.isNotEmpty);
  }

  bool isAutomationSession(Map<String, dynamic> row) {
    final key = row['key'];
    final classification = row['classification'];
    final createdVia = row['createdVia'];
    return (key is String && key.contains(':cron:')) ||
        classification == 'cron' ||
        classification == 'automation' ||
        createdVia == 'cron' ||
        createdVia == 'automation';
  }

  bool _shown(Map<String, dynamic> row) =>
      !(hideUnnamedSessions && isUnnamedSession(row)) &&
      !(hideChildSessions && isChildSession(row)) &&
      !(hideAutomationSessions && isAutomationSession(row));

  void setHideUnnamedSessions(bool value) {
    if (hideUnnamedSessions == value) return;
    hideUnnamedSessions = value;
    _prefsTouched = true;
    changed();
    unawaited(_save());
  }

  void setHideChildSessions(bool value) {
    if (hideChildSessions == value) return;
    hideChildSessions = value;
    _prefsTouched = true;
    changed();
    unawaited(_save());
  }

  void setHideAutomationSessions(bool value) {
    if (hideAutomationSessions == value) return;
    hideAutomationSessions = value;
    _prefsTouched = true;
    changed();
    unawaited(_save());
  }

  // Shortcuts use the full, paginated roster. Do not subscribe to other chats.
  Iterable<Map<String, dynamic>> get runningSessions sync* {
    if (!connected || disposed) return;
    final known = agents.map((a) => a['id']).toSet();
    for (final row in sessions) {
      final key = row['key'];
      if (key is! String ||
          key.isEmpty ||
          key == 'global' ||
          key == 'unknown' ||
          row['archived'] == true ||
          row['archivedAt'] != null ||
          row['incognito'] == true ||
          row['hidden'] == true ||
          !_shown(row) ||
          !isSessionRunning(row)) {
        continue;
      }
      final agent = sessionAgentId(row);
      if (agent.isEmpty || (known.isNotEmpty && !known.contains(agent))) continue;
      if (key.startsWith('agent:') && key.split(':')[1] != agent) continue;
      if (hideUnnamedSessions && runningTitle(row) == null) continue;
      yield row;
    }
  }

  static String? runningTitle(Map<String, dynamic> row) {
    for (final field in ['displayName', 'label', 'title']) {
      final text = row[field];
      if (text is! String) continue;
      final title = text.trim();
      if (title.isNotEmpty && title != row['key'] && !title.startsWith('agent:')) return title;
    }
    return null;
  }

  Future<void> jumpToRunning(String key, Object? sessionId) async {
    final row = runningSessions.where((s) => s['key'] == key && s['sessionId'] == sessionId).firstOrNull;
    if (row == null) return;
    final agent = sessionAgentId(row);
    if (agent != selectedAgent || (selectedGroup != null && (row['category'] ?? '') != selectedGroup)) {
      selectedGroup = null;
    }
    selectedAgent = agent;
    // select() must still see the previous key to unsubscribe it. Tapping the
    // current chat must not interrupt its stream or reset its viewport.
    if (sessionKey != key || syncFailed) {
      await select(key);
    } else {
      changed();
      unawaited(_save());
    }
  }

  Iterable<Map<String, dynamic>> get agentSessions =>
      sessions.where((row) => sessionAgentId(row) == selectedAgent && _shown(row));
  List<Map<String, dynamic>> get scopedSessions =>
      agentSessions.where((row) => selectedGroup == null || (row['category'] ?? '') == selectedGroup).toList();

  static String sessionAgentId(Map<String, dynamic> row) {
    final explicit = row['agentId'] ?? row['agent'];
    if (explicit is String && explicit.isNotEmpty) return explicit;
    final key = row['key'];
    if (key is String && key.startsWith('agent:')) return key.split(':')[1];
    return 'main';
  }

  void selectAgent(String? id) {
    if (id == null || id == selectedAgent) return;
    final previous = sessionKey;
    ++_selection;
    selectedAgent = id;
    selectedGroup = null;
    sessionKey = '';
    messages = [];
    readingCache = syncing = syncFailed = false;
    _clearLive();
    if (connected && previous.isNotEmpty) unawaited(_releaseSession(previous));
    changed();
    unawaited(_save());
  }

  Future<void> _releaseSession(String key) async {
    try {
      await client.request('sessions.messages.unsubscribe', {'key': key});
    } catch (_) {
      // The selection is already retired; its cleanup must not fail the new chat.
    }
  }

  List<String> sessionGroups = [];
  String? selectedGroup;
  bool groupCatalogSupported = false;
  int get workspaceEpoch => _connectionRevision;
  void selectGroup(String? name) {
    selectedGroup = name;
    changed();
    unawaited(_save());
  }

  void _checkWorkspaceEpoch(int epoch) {
    if (disposed || _removing || epoch != _connectionRevision || !connected) {
      throw StateError('Gateway changed during workspace operation');
    }
  }

  Future<List<Map<String, dynamic>>> groupDefaults() async {
    final epoch = workspaceEpoch;
    final result = await client.request('sessions.groups.defaults') as Map;
    _checkWorkspaceEpoch(epoch);
    return (result['defaults'] as List? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> addGroup(String name) async {
    final epoch = workspaceEpoch;
    await refreshSessions(); // Merge the current catalog; never put an outdated local-only list.
    _checkWorkspaceEpoch(epoch);
    await client.request('sessions.groups.put', {
      'names': <String>{
        ...sessionGroups,
        ...sessions.map((s) => s['category']).whereType<String>().where((s) => s.isNotEmpty),
        name,
      }.toList(),
    });
    _checkWorkspaceEpoch(epoch);
    await refreshSessions();
    _checkWorkspaceEpoch(epoch);
    if (!sessionGroups.contains(name)) throw StateError('Gateway did not retain the group');
    selectGroup(name);
  }

  Future<void> renameGroup(String name, String to) async {
    final epoch = workspaceEpoch;
    await client.request('sessions.groups.rename', {'name': name, 'to': to});
    _checkWorkspaceEpoch(epoch);
    await refreshSessions();
    _checkWorkspaceEpoch(epoch);
    if (!sessionGroups.contains(to)) throw StateError('Gateway did not retain the group rename');
    if (selectedGroup == name) selectGroup(to);
  }

  Future<void> deleteGroup(String name) async {
    final epoch = workspaceEpoch;
    await client.request('sessions.groups.delete', {'name': name});
    _checkWorkspaceEpoch(epoch);
    await refreshSessions();
    _checkWorkspaceEpoch(epoch);
    if (sessionGroups.contains(name) || sessions.any((s) => s['category'] == name)) {
      throw StateError('Gateway did not remove the group');
    }
    if (selectedGroup == name) selectGroup(null);
  }

  Future<void> updateGroupDirectory(String name, String? cwd) async {
    final epoch = workspaceEpoch;
    await client.request('sessions.groups.update', {'name': name, 'cwd': cwd, 'worktree': false});
    _checkWorkspaceEpoch(epoch);
    final defaults = await groupDefaults();
    _checkWorkspaceEpoch(epoch);
    final actual = defaults.where((d) => d['name'] == name).firstOrNull;
    if ((actual?['cwd'] ?? '') != (cwd ?? '') || actual?['worktree'] == true) {
      throw StateError('Gateway did not retain the directory default');
    }
    changed();
  }

  Future<void> moveSessionGroup(String key, String? name) async {
    final epoch = workspaceEpoch;
    await client.request('sessions.patch', {'key': key, 'category': name});
    _checkWorkspaceEpoch(epoch);
    await refreshSessions();
    _checkWorkspaceEpoch(epoch);
    final row = sessions.where((s) => s['key'] == key).firstOrNull;
    if (row == null || (row['category'] ?? '') != (name ?? '')) throw StateError('Gateway did not retain membership');
  }

  int _sessionRefresh = 0, _sessionEvents = 0;

  /// Aggregate direct activity is authoritative; descendants may still be working.
  bool completed(Map<String, dynamic> row) => row['status'] == 'done' && !isSessionRunning(row);
  bool unread(Map<String, dynamic> row) => row['_unread'] == true;

  void markRead(String key) {
    final row = sessions.where((r) => r['key'] == key).firstOrNull;
    if (row == null || row.remove('_unread') != true) return;
    unawaited(_save());
    changed();
  }

  // Stored with the host-scoped roster. A metadata edit is not a new reply.
  void _attention(Map<String, dynamic> row, Map<String, dynamic> previous, {bool terminal = false}) {
    final run = row['lastRunId'];
    final fresh = run is String && run.isNotEmpty && (previous['lastRunId'] != run || previous['status'] != 'done');
    if (unread(previous) || (row['status'] == 'done' && (fresh || (terminal && run == null)))) {
      row['_unread'] = true;
    }
  }

  bool isSessionRunning(Map<String, dynamic> session) {
    if (session['hasActiveSubagentRun'] == true) return true;
    if (session['hasActiveRun'] is bool) return session['hasActiveRun'] == true;
    final ids = session['activeRunIds'];
    if (ids is List) return ids.isNotEmpty;
    return session['status'] == 'running' || session['status'] == 'queued';
  }

  // Pending echoes are transient. Once matched, display-only image fallbacks
  // may be retained in the encrypted, host-scoped offline snapshot.
  final _outgoing = <_OutgoingPrompt>[];
  bool _visiblePrompt(_OutgoingPrompt prompt) =>
      prompt.sessionKey == sessionKey && (sessionKey.isNotEmpty || prompt.selection == _selection);

  List<Map<String, dynamic>> get visibleMessages {
    final rows = [...messages];
    for (final prompt in _outgoing.where(_visiblePrompt)) {
      final echo = {...prompt.message, '_pending': prompt.state.name};
      // Waiting prompts run after everything above them. One the Gateway will
      // never run stays where it was sent instead of trailing newer messages.
      final at = prompt.state == PromptState.undelivered
          ? rows.indexWhere((m) => m['timestamp'] is num && (m['timestamp'] as num) > prompt.sentAt)
          : -1;
      at < 0 ? rows.add(echo) : rows.insert(at, echo);
    }
    return rows;
  }

  /// Sessions with a submitted prompt whose run has not produced a terminal
  /// chat event yet. Covers the gap before the Gateway reports activity.
  final _awaiting = <String>{};

  /// DSH-style "replying" dots: shown from the moment a prompt is sent until
  /// the first streamed text arrives or the run ends.
  bool get awaitingReply {
    if (!connected || live.isNotEmpty || sessionKey.isEmpty && _outgoing.isEmpty) return false;
    // Dots only announce that work started; real process replaces them.
    if (steps.any((s) => !_finishedRuns.contains(s.runId))) return false;
    if (_awaiting.contains(sessionKey) ||
        _outgoing.any((p) => _visiblePrompt(p) && p.state != PromptState.undelivered)) {
      return true;
    }
    final session = sessions.where((s) => s['key'] == sessionKey).firstOrNull;
    return session != null && isSessionRunning(session);
  }

  void _retainImages(Map<String, dynamic> row, Map previous) {
    final files = gatewayFiles(previous);
    if (files.isNotEmpty && gatewayFiles(row).isEmpty) row['_localFiles'] = files;
    // Bytes this device just sent: shown instead of re-downloading the
    // Gateway copy (which can fail behind proxies/other hosts). Memory only;
    // `_save` strips them so the offline snapshot budget is not consumed.
    final sent =
        previous['_sentImages'] ??
        (previous['_echo'] == true
            ? gatewayImages(previous)
                  .where((b) => b['data'] is String || (b['source'] is Map && (b['source'] as Map)['data'] is String))
                  .toList()
            : null);
    if (sent is List && sent.isNotEmpty) row['_sentImages'] = sent;
    final images = gatewayImages(previous);
    // Canonical references take precedence; only keep display-only local bytes
    // for older Gateways that replace the admitted image with plain text.
    if (images.isNotEmpty && !gatewayImages(row).any(gatewayImageUsable)) {
      row['_localImages'] = images;
    }
  }

  void _replaceHistory(List rows) {
    final previous = messages;
    messages = rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    final used = <int>{};
    for (final row in messages) {
      final id = row['id'] ?? row['messageId'] ?? row['idempotencyKey'] ?? row['requestId'];
      var match = -1;
      for (var i = 0; i < previous.length; i++) {
        final old = previous[i];
        if (!used.contains(i) &&
            old['role'] == row['role'] &&
            (id != null
                ? [old['id'], old['messageId'], old['idempotencyKey'], old['requestId']].contains(id)
                : messageText(old) == messageText(row))) {
          match = i;
          break;
        }
      }
      if (match >= 0) {
        used.add(match);
        _retainImages(row, previous[match]);
      }
    }
    _reconcileOutgoing();
  }

  /// Settles echoes by the Gateway's own record of each input. A queued prompt
  /// can run long after it was sent, and its row may be older than the loaded
  /// page by the time this device looks again, so rows alone cannot settle it.
  void _applyReceipts(List receipts) {
    var settled = false;
    for (final receipt in receipts.whereType<Map>()) {
      final prompt = _outgoing.where((p) => p.id == receipt['runId']).firstOrNull;
      if (receipt['state'] == 'consumed') {
        _outgoing.remove(prompt);
        settled = true;
      } else if (receipt['cancelled'] == true) {
        prompt?.state = PromptState.undelivered;
        settled = true;
      } else {
        prompt?.state = receipt['queued'] == true ? PromptState.queued : PromptState.sending;
      }
    }
    // From here the session's own activity says whether a reply is coming; its
    // end event may have been missed too.
    if (settled && !_outgoing.any((p) => _visiblePrompt(p) && p.state != PromptState.undelivered)) {
      _awaiting.remove(sessionKey);
    }
  }

  void _reconcileOutgoing() {
    _outgoing.removeWhere((prompt) {
      if (prompt.sessionKey != sessionKey) return false;
      final users = messages.where((m) => m['role'] == 'user').toList();
      // Gateways persist the user row's idempotency key as `<id>:user`.
      bool ours(Object? v) => v == prompt.id || v == '${prompt.id}:user';
      final keyed = users.where(
        (m) => ours(m['idempotencyKey']) || ours(m['requestId']) || ours((m['__openclaw'] as Map?)?['idempotencyKey']),
      );
      final sameText = users.where((m) => messageText(m) == messageText(prompt.message)).toList();
      final row =
          keyed.firstOrNull ?? (sameText.length > prompt.previousMatches ? sameText[prompt.previousMatches] : null);
      if (row == null) return false;
      _retainImages(row, {...prompt.message, '_echo': true});
      return true;
    });
  }

  final Map<String, Map<String, dynamic>> tools = {};
  final Map<String, String> live = {};

  /// Live run process in arrival order: thinking segments and tool calls.
  /// Kept until the post-run history refresh lands, so the saved transcript
  /// replaces it without a blank frame.
  final List<LiveStep> steps = [];
  final Set<String> _finishedRuns = {};

  void _clearLive() {
    live.clear();
    tools.clear();
    steps.clear();
    _finishedRuns.clear();
  }

  bool isRunLive(String run) => !_finishedRuns.contains(run);

  LiveStep? _step(String run, String id) => steps.where((s) => s.runId == run && s.id == id).firstOrNull;
  int _selection = 0, _historyRequest = 0, _connectionRevision = 0;
  String? _submissionFingerprint, _submissionId;

  /// Changes even when reopening the same conversation; viewports must reset.
  int get selectionRevision => _selection;
  bool get connected => client.connected;
  void changed() {
    if (!disposed) notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    try {
      await _load();
    } finally {
      _loading = false;
    }
  }

  Future<void> _load() async {
    final revision = _connectionRevision;
    final savedAddress = await storage.read(key: _key('address')) ?? '';
    final savedToken = await storage.read(key: _key('token')) ?? '';
    final savedSsh = await storage.read(key: _key('sshId'));
    final savedChannels = await storage.read(key: _key('channels'));
    if (disposed || revision != _connectionRevision) return;
    _channelConfigs = decodeChannelStore(savedChannels);
    await admin.load();
    sshId = _sessionSshId = savedSsh;
    address = savedAddress;
    token = savedToken;
    await _restore();
    changed();
    if (address.isNotEmpty && token.isNotEmpty && !disposed && revision == _connectionRevision && !connected && !busy) {
      unawaited(connect(address, token));
    }
  }

  Future<void> guard(Future<void> Function() operation) async {
    error = '';
    changed();
    try {
      await operation();
    } catch (e) {
      // Never display a server string containing the configured credential.
      error = token.isEmpty ? '$e' : '$e'.replaceAll(token, '[redacted]');
    }
    changed();
  }

  Completer<void>? _connecting;
  Future<void>? _removal;
  bool _removing = false;

  ChannelConfig _channelsFor(String base) => _channelConfigs[base] ?? ChannelConfig(extra: presetChannels(base));

  /// Main address first. An SSH tunnel only reaches its own address, so it
  /// never tries (or reveals credentials to) extra channels.
  List<String> get channelCandidates {
    if (address.isEmpty) return const [];
    final config = _channelsFor(address);
    if (sshId != null) return [address];
    return [address, ...config.extra.where((url) => url != address)];
  }

  String get channelMode => address.isEmpty ? 'auto' : _channelsFor(address).mode;
  String get activeChannel => connectedChannel ?? address;

  Future<void> _channelWrites = Future.value();
  Future<void>? _pendingChannelWrite;
  int _channelEpoch = 0;
  Future<void> _saveChannels() {
    if (disposed || _removing) return _channelWrites;
    final payload = encodeChannelStore(_channelConfigs), epoch = _channelEpoch;
    final pending = _channelWrites
        .catchError((Object _) {})
        .then((_) async {
          if (disposed || _removing || epoch != _channelEpoch) return;
          await storage.write(key: _key('channels'), value: payload);
        })
        .catchError((Object _) {
          // A keychain failure leaves the in-memory selection usable for this run.
        });
    _channelWrites = pending;
    _pendingChannelWrite = pending;
    unawaited(
      pending.whenComplete(() {
        if (identical(_pendingChannelWrite, pending)) _pendingChannelWrite = null;
      }),
    );
    return pending;
  }

  void _writeChannelConfig(String base, ChannelConfig config) {
    if (disposed || _removing) return;
    _channelConfigs = {..._channelConfigs, base: config};
    unawaited(_saveChannels());
  }

  ChannelEditResult addChannel(String raw) {
    final url = normalizeChannelAddress(raw);
    if (url == null || address.isEmpty) return ChannelEditResult.invalid;
    final config = _channelsFor(address);
    if (url == address || config.extra.contains(url)) return ChannelEditResult.duplicate;
    if (config.extra.length >= maxGatewayChannels - 1) return ChannelEditResult.full;
    _writeChannelConfig(address, ChannelConfig(extra: [...config.extra, url], mode: config.mode));
    changed();
    return ChannelEditResult.ok;
  }

  void removeChannel(String url) {
    if (url == address || address.isEmpty) return;
    final config = _channelsFor(address);
    if (!config.extra.contains(url)) return;
    _writeChannelConfig(
      address,
      ChannelConfig(
        extra: config.extra.where((u) => u != url).toList(),
        mode: config.mode == url ? 'auto' : config.mode,
      ),
    );
    changed();
  }

  void setChannelMode(String mode) {
    if (address.isEmpty) return;
    final config = _channelsFor(address);
    final next = mode == 'auto' || channelCandidates.contains(mode) ? mode : 'auto';
    if (next == config.mode) return;
    _writeChannelConfig(address, ChannelConfig(extra: config.extra, mode: next));
    changed();
  }

  /// Measures every channel for display without changing the active socket.
  Future<void> probeChannels() async {
    final channels = channelCandidates;
    if (channels.isEmpty || _probingChannels) return;
    _probingChannels = true;
    changed();
    try {
      await Future.wait([
        for (final url in channels)
          Future.sync(() => channelProber(url)).catchError((Object _) => null).then((result) {
            if (!disposed) channelProbes[url] = result;
          }),
      ]);
    } finally {
      _probingChannels = false;
      if (!disposed) changed();
    }
  }

  Future<void> connect(String url, String secret) async {
    if (busy || disposed || _removing) return;
    final done = Completer<void>();
    _connecting = done;
    final revision = ++_connectionRevision;
    bool current() => !disposed && !_removing && revision == _connectionRevision;
    try {
      await guard(() async {
        busy = true;
        changed();
        try {
          await _events?.cancel();
          _events = client.events.listen(_onEvent);
          final uri = Uri.tryParse(url.trim());
          if (uri == null ||
              !['ws', 'wss'].contains(uri.scheme) ||
              uri.host.isEmpty ||
              uri.userInfo.isNotEmpty ||
              uri.hasQuery ||
              uri.hasFragment ||
              (sshId == null && uri.scheme == 'ws' && !['localhost', '127.0.0.1', '::1'].contains(uri.host)) ||
              (sshId != null && uri.scheme != 'ws')) {
            throw const FormatException('Use a secure Gateway URL without credentials or query parameters');
          }
          if (!current()) return;
          final identity = await DeviceIdentity.create(await storage.read(key: _key('identity')));
          if (!current()) return;
          await storage.write(key: _key('identity'), value: await identity.exportSeed());
          if (!current()) return;
          final changedHost = address != url.trim() || token != secret.trim() || _sessionSshId != sshId;
          _sessionSshId = sshId;
          address = url.trim();
          token = secret.trim();
          if (changedHost) {
            ++_selection;
            syncing = syncFailed = false;
            sessionKey = '';
            sessions = [];
            sessionGroups = [];
            selectedGroup = null;
            groupCatalogSupported = false;
            messages = [];
            _histories.clear();
            _outgoing.clear();
            _clearLive();
            models = [];
            agents = [];
            _submissionFingerprint = null;
            _submissionId = null;
            readingCache = false;
            await _restore();
            changed();
          }
          if (!current()) return;
          await storage.write(key: _key('sshId'), value: sshId);
          await storage.write(key: _key('address'), value: address);
          await storage.write(key: _key('token'), value: token);
          if (!current()) return;
          await onConfigured?.call();
          if (!current()) return;
          await client.disconnect();
          if (!current()) return;
          transportAddress = null;
          connectedChannel = null;
          approvals.clear();
          final candidates = channelCandidates;
          final order = candidates.length > 1
              ? await orderChannelCandidates(
                  channels: candidates,
                  mode: channelMode,
                  prober: channelProber,
                  collectWait: channelCollectWait,
                  chooseWait: channelChooseWait,
                  onResult: (url, result) {
                    if (!disposed) {
                      channelProbes[url] = result;
                      changed();
                    }
                  },
                )
              : candidates;
          if (!current()) return;
          for (final candidate in order) {
            if (!current()) return;
            transportAddress = await resolveAddress?.call(candidate, sshId) ?? candidate;
            if (!current()) {
              await closeTransport?.call();
              return;
            }
            try {
              await admin.connect(transportAddress!, token, identity);
              connectedChannel = candidate;
              break;
            } catch (e) {
              transportAddress = null;
              connectedChannel = null;
              await client.disconnect();
              // A server rejection is not a dead route: report it instead of
              // sending credentials through the remaining channels.
              if (e is GatewayException || candidate == order.last) rethrow;
            }
          }
          if (!current() || connectedChannel == null) return;
          changed();
          unawaited(approvals.refresh());
          await client.request('sessions.subscribe');
          if (!current()) return;
          await refreshSessions();
          if (!current()) return;
          if (sessionKey.isNotEmpty) {
            final row = sessions.where((s) => s['key'] == sessionKey).firstOrNull;
            if (row == null) {
              // The chat open at last close was deleted or archived: start blank.
              ++_selection;
              sessionKey = '';
              messages = [];
              readingCache = false;
              changed();
              unawaited(_save());
            } else {
              final agent = sessionAgentId(row);
              if (agent != selectedAgent) {
                selectedAgent = agent;
                selectedGroup = null;
              }
              await select(sessionKey);
            }
          }
          if (!current()) return;
          try {
            final agentCatalog = await client.request('agents.list') as Map;
            agents = (agentCatalog['agents'] as List? ?? [])
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            if (agents.isNotEmpty && !agents.any((a) => a['id'] == selectedAgent)) selectedAgent = 'main';
          } on Object {
            agents = [];
          }
          final catalog = await client.request('models.list') as Map;
          if (!current()) return;
          models = (catalog['models'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        } finally {
          busy = false;
          changed();
        }
      });
    } finally {
      if (identical(_connecting, done)) _connecting = null;
      done.complete();
    }
  }

  /// Turns the owner's authority for this device on (once approved on the Gateway) or off.
  Future<void> setAdmin(bool on) => guard(() async {
    if (on) {
      if (await admin.request()) await connect(address, token);
    } else {
      final had = admin.granted;
      await admin.turnOff();
      if (had) await connect(address, token);
    }
  });

  Future<void> removeHost() => _removal ??= _removeHost().whenComplete(() => _removal = null);

  Future<void> _removeHost() async {
    if (disposed) throw StateError('Controller disposed');
    _removing = true;
    ++_connectionRevision;
    busy = true;
    changed();
    var stage = 'disconnect';
    try {
      // Cancel transport work, then wait for any in-flight keychain writes.
      // Never let a late connect recreate credentials after their deletion.
      final connecting = _connecting;
      await client.disconnect();
      await closeTransport?.call();
      await connecting?.future;
      final pendingChannels = _pendingChannelWrite;
      if (pendingChannels != null) await pendingChannels;
      ++_channelEpoch;
      busy = true;
      stage = 'storage';
      for (final field in ['sshId', 'address', 'token', 'identity', 'ui', 'channels', 'admin']) {
        final key = _key(field);
        // Direct profiles have no SSH item. Some Apple keychain queries for
        // an absent sync item can fail even though normal reads work.
        if (await storage.read(key: key) != null) await storage.delete(key: key);
      }
      stage = 'disconnect';
      sshId = null;
      transportAddress = null;
      connectedChannel = null;
      _channelConfigs = {};
      channelProbes.clear();
      await closeTransport?.call();
      await _events?.cancel();
      _events = null;
      await client.disconnect();
      ++_selection;
      syncing = syncFailed = false;
      address = token = error = sessionKey = '';
      sessions = [];
      sessionGroups = [];
      selectedGroup = null;
      selectedAgent = 'main';
      groupCatalogSupported = false;
      messages = [];
      models = [];
      _histories.clear();
      _outgoing.clear();
      _clearLive();
      _submissionFingerprint = _submissionId = null;
      readingCache = false;
    } catch (e) {
      throw HostRemovalException(stage, e);
    } finally {
      _removing = false;
      busy = false;
      changed();
    }
  }

  Future<void> refreshSessions() async {
    final connection = _connectionRevision, request = ++_sessionRefresh;
    final events = _sessionEvents;
    bool current() => !disposed && !_removing && connection == _connectionRevision && request == _sessionRefresh;
    final rows = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final result = await client.request('sessions.list', {
        'limit': 100,
        if (offset > 0) 'offset': offset,
        'includeGlobal': false,
        'includeUnknown': false,
      }) as Map;
      if (!current()) return;
      if (events != _sessionEvents) return refreshSessions();
      final page = (result['sessions'] as List? ?? []).whereType<Map>();
      rows.addAll(page.map((e) => Map<String, dynamic>.from(e)));
      if (result['hasMore'] != true) break;
      final next = result['nextOffset'] as int? ?? offset + page.length;
      if (next <= offset) throw StateError('Invalid Gateway pagination');
      offset = next;
    }
    final previous = {for (final row in sessions) row['key']: row};
    for (final row in rows) {
      final old = previous[row['key']];
      if (old != null) _attention(row, old);
    }
    sessions = {for (final row in rows) row['key']: row}.values.toList();
    changed();
    try {
      final catalog = await client.request('sessions.groups.list') as Map;
      if (!current()) return;
      groupCatalogSupported = true;
      final names = <String>[
        for (final group in catalog['groups'] as List? ?? [])
          if (group is Map && group['name'] is String) group['name'] as String,
      ];
      final order = (catalog['sectionOrder'] as List? ?? []).whereType<String>();
      sessionGroups = <String>{
        for (final id in order)
          if (id.startsWith('category:') && names.contains(id.substring(9))) id.substring(9),
        ...names,
      }.toList();
    } on GatewayException catch (e) {
      // Older Gateways may not implement the optional catalog RPC. Row categories
      // still group correctly; authentication and transport errors remain visible.
      final unsupported =
          e.code == 'METHOD_NOT_FOUND' ||
          (e.code == 'INVALID_REQUEST' && e.message.toLowerCase().contains('unknown method'));
      if (!unsupported) rethrow;
      if (current()) {
        sessionGroups = [];
        groupCatalogSupported = false;
      }
    }
    if (!current()) return;
    unawaited(_save());
    changed();
  }

  bool syncing = false, syncFailed = false;
  int? _manualSyncSelection;
  bool get resyncing => _manualSyncSelection == _selection;

  Future<void> select(String key) async {
    final previous = sessionKey;
    sessionKey = key;
    final selection = ++_selection;
    messages = _histories[key] ?? [];
    _reconcileOutgoing();
    readingCache = messages.isNotEmpty;
    _clearLive();
    changed();
    unawaited(_save());
    if (!connected) {
      syncing = false;
      changed();
      return;
    }
    syncing = true;
    syncFailed = false;
    changed();
    try {
      if (previous.isNotEmpty) await client.request('sessions.messages.unsubscribe', {'key': previous});
      if (selection != _selection) return;
      await client.request('sessions.messages.subscribe', {'key': key});
      if (selection != _selection) return;
      await history();
    } catch (_) {
      // A retired request must not put its error banner onto the new chat.
      if (selection != _selection) return;
      syncFailed = true;
      rethrow;
    } finally {
      if (selection == _selection) {
        syncing = false;
        changed();
      }
    }
  }

  /// Re-establish the subscription as well as history after a failed sync.
  Future<void> resync() async {
    if (resyncing || sessionKey.isEmpty) return;
    final operation = select(sessionKey);
    final selection = _selection;
    _manualSyncSelection = selection;
    changed();
    try {
      await operation;
    } finally {
      if (_manualSyncSelection == selection) _manualSyncSelection = null;
      changed();
    }
  }

  Future<void> newSession({String? outgoingId, String? group}) async {
    final epoch = workspaceEpoch;
    final selection = _selection;
    final category = group ?? selectedGroup;
    final agent = selectedAgent;
    Map<String, dynamic>? defaults;
    if (category != null && category.isNotEmpty) {
      try {
        defaults = (await groupDefaults()).where((d) => d['name'] == category).firstOrNull;
      } on GatewayException catch (e) {
        if (e.code != 'METHOD_NOT_FOUND' &&
            !(e.code == 'INVALID_REQUEST' && e.message.toLowerCase().contains('unknown method'))) {
          rethrow;
        }
      }
      _checkWorkspaceEpoch(epoch);
    }
    if (selection != _selection || agent != selectedAgent) throw StateError('Selection changed');
    final result = await client.request('sessions.create', {
      'agentId': selectedAgent ?? 'main',
      'idempotencyKey': wireId(),
      if (category != null && category.isNotEmpty) 'category': category,
      if (defaults?['cwd'] is String) 'cwd': defaults!['cwd'],
      if (defaults?['worktree'] == true) 'worktree': true,
    }) as Map;
    _checkWorkspaceEpoch(epoch);
    final key = result['sessionKey'] ?? result['key'] ?? (result['session'] as Map?)?['key'];
    if (key is! String) throw StateError('Gateway did not return a session key');
    await refreshSessions();
    _checkWorkspaceEpoch(epoch);
    // Bind the send to the create response, never to a later UI selection.
    for (final prompt in _outgoing) {
      if (prompt.id == outgoingId) prompt.sessionKey = key;
    }
    if (selection != _selection || agent != selectedAgent) return;
    if (selectedGroup != null && selectedGroup != category) selectGroup(null);
    await select(key);
  }

  Future<void> history() async {
    final key = sessionKey, selection = _selection;
    final request = ++_historyRequest;
    if (key.isEmpty || !connected) return;
    final capabilities = (client.hello['features'] as Map?)?['capabilities'];
    final waiting = capabilities is List && capabilities.contains('chat-input-custody-v1')
        ? _outgoing.where((p) => p.sessionKey == key).map((p) => p.id).take(50).toList()
        : const <String>[];
    final result = await client.request('chat.history', {
      'sessionKey': key,
      'limit': 150,
      if (waiting.isNotEmpty) 'inputRunIds': waiting,
    }) as Map;
    if (selection != _selection || request != _historyRequest) return;
    // Rows first: a matched row takes over the echo's local images.
    _replaceHistory(result['messages'] as List? ?? []);
    _applyReceipts(result['inputReceipts'] as List? ?? const []);
    _rememberHistory();
    if (_finishedRuns.isNotEmpty) {
      steps.removeWhere((s) => _finishedRuns.contains(s.runId));
      tools.removeWhere((k, _) => _finishedRuns.any((r) => k.startsWith('$r:')));
      _finishedRuns.clear();
    }
    changed();
  }

  Future<void> send(
    String text, {
    String? group,
    String queueMode = 'followup',
    List<Map<String, dynamic>> attachments = const [],
  }) async {
    if (sending) return;
    sending = true;
    final connection = _connectionRevision;
    final key = sessionKey;
    final fingerprint = jsonEncode([
      key,
      text,
      queueMode,
      attachments,
      if (key.isEmpty) ...[selectedAgent, group ?? selectedGroup],
    ]);
    if (_submissionFingerprint != fingerprint) {
      _submissionFingerprint = fingerprint;
      _submissionId = wireId();
    }
    final id = _submissionId!;
    final content = <Map<String, dynamic>>[
      if (text.isNotEmpty) {'type': 'text', 'text': text},
      for (final file in attachments)
        {
          'type': file['type'] ?? 'image',
          'fileName': file['fileName'],
          'mimeType': file['mimeType'],
          'sizeBytes': file['sizeBytes'],
          if (file['type'] == 'image' || file['type'] == null)
            'source': {'type': 'base64', 'media_type': file['mimeType'], 'data': file['content']},
        },
    ];
    final prompt = _OutgoingPrompt(
      selection: _selection,
      sessionKey: key,
      id: id,
      message: {'role': 'user', 'content': content},
      previousMatches: visibleMessages.where((m) => m['role'] == 'user' && messageText(m) == text).length,
    );
    _outgoing.add(prompt);
    if (key.isNotEmpty) _awaiting.add(key);
    changed();
    try {
      if (key.isEmpty) {
        await newSession(outgoingId: id, group: group);
        _checkWorkspaceEpoch(connection);
        if (prompt.sessionKey.isEmpty) throw StateError('Session unavailable');
        _awaiting.add(prompt.sessionKey);
        _submissionFingerprint = jsonEncode([prompt.sessionKey, text, queueMode, attachments]);
        changed();
      }
      if (connection != _connectionRevision) throw StateError('Gateway changed during send');
      await client.request('chat.send', {
        'sessionKey': prompt.sessionKey,
        'message': text,
        'idempotencyKey': id,
        'queueMode': queueMode,
        if (attachments.isNotEmpty) 'attachments': attachments,
      });
      if (connection != _connectionRevision) return;
      _submissionFingerprint = null;
      _submissionId = null;
      // Keep the echo until history contains the actual user row. Admission
      // can precede transcript persistence, especially for queued messages.
      if (sessionKey == prompt.sessionKey) unawaited(guard(history));
    } catch (_) {
      _outgoing.remove(prompt);
      _awaiting.remove(prompt.sessionKey);
      rethrow;
    } finally {
      sending = false;
      changed();
    }
  }

  Future<void> abort() async {
    await client.request('chat.abort', {'sessionKey': sessionKey});
    await history();
  }

  Future<bool> setThinkingLevel(String key, String? level, int epoch, int revision) async {
    bool current() =>
        !disposed &&
        connected &&
        sessionKey == key &&
        key.isNotEmpty &&
        workspaceEpoch == epoch &&
        selectionRevision == revision;
    if (!current()) return false;
    await client.request('sessions.patch', {'key': key, 'thinkingLevel': level});
    if (!current()) return false;
    await refreshSessions();
    final row = sessions.where((r) => r['key'] == key).firstOrNull;
    return current() && row != null && row['thinkingLevel'] == level;
  }

  Future<void> model(String value) async {
    await client.request('sessions.patch', {'key': sessionKey, 'model': value});
    await refreshSessions();
  }

  void _onEvent(Map<String, dynamic> frame) {
    if (approvals.consume(frame)) return;
    final event = frame['event'];
    if (event == 'connection.closed') {
      approvals.clear();
      connectedChannel = null;
      changed();
      return;
    }
    final p = frame['payload'];
    if (p is! Map) return;
    if (event == 'sessions.changed' || event == 'sessions.updated') {
      ++_sessionEvents;
      final snapshot = p['session'];
      final key = p['sessionKey'] ?? p['key'] ?? (snapshot is Map ? snapshot['key'] : null);
      final row = sessions.where((row) => row['key'] == key).firstOrNull;
      if (key is! String || row == null || p['reason'] == 'delete' || p['reason'] == 'groups') {
        unawaited(guard(refreshSessions));
      } else {
        final previous = Map<String, dynamic>.of(row);
        final id = p['sessionId'] ?? (snapshot is Map ? snapshot['sessionId'] : null);
        if ((id != null && row['sessionId'] != null && id != row['sessionId']) ||
            (snapshot is Map && snapshot['key'] != null && snapshot['key'] != key)) {
          unawaited(guard(refreshSessions));
          return;
        }
        if (snapshot is Map) row.addAll(Map<String, dynamic>.from(snapshot));
        // Incremental omission means unchanged, including aggregate activity.
        for (final field in [
          'category',
          'displayName',
          'label',
          'updatedAt',
          'status',
          'lastRunId',
          'activeRunIds',
          'archived',
          'archivedAt',
          'hidden',
          'incognito',
          'thinkingLevel',
          'thinkingLevels',
          'thinkingOptions',
          'thinkingDefault',
          'hasActiveRun',
          'hasActiveSubagentRun',
        ]) {
          if (p.containsKey(field)) row[field] = p[field];
        }
        final ids = p['activeRunIds'] ?? (snapshot is Map ? snapshot['activeRunIds'] : null);
        final active = p['hasActiveRun'] ?? (snapshot is Map ? snapshot['hasActiveRun'] : null);
        if (ids is List && active is! bool) row.remove('hasActiveRun');
        final status = p['status'] ?? (snapshot is Map ? snapshot['status'] : null);
        if (status is String && ids == null && active == null && row['hasActiveRun'] is! bool) {
          row.remove('activeRunIds');
        }
        if (p['phase'] == 'end' && !isSessionRunning(row)) _awaiting.remove(key);
        // The Gateway queued, took or dropped an input: ask what became of ours.
        final reason = '${p['reason'] ?? ''}';
        if (key == sessionKey &&
            (reason == 'send' || reason.startsWith('agent.input.')) &&
            _outgoing.any(_visiblePrompt)) {
          unawaited(guard(history));
        }
        _attention(row, previous, terminal: p['phase'] == 'end');
        if (snapshot is! Map &&
            ![
              'category',
              'displayName',
              'label',
              'updatedAt',
              'status',
              'activeRunIds',
              'hasActiveRun',
              'hasActiveSubagentRun',
            ].any(p.containsKey)) {
          unawaited(guard(refreshSessions));
        }
        unawaited(_save());
        changed();
      }
      return;
    }
    if (event == 'chat' && ['final', 'aborted', 'error'].contains(p['state'])) {
      _awaiting.remove(p['sessionKey']);
    }
    if (p['sessionKey'] != sessionKey) return;
    if (event == 'session.message') {
      // Delivery mirrors (message tool attachments) can arrive before the run's
      // final chat event; fetch the persisted display projection immediately.
      unawaited(guard(history));
    } else if (event == 'chat') {
      final run = '${p['runId']}';
      if (p['state'] == 'delta') {
        if (p['message'] != null) {
          live[run] = messageText(p['message']);
        } else {
          final delta = p['deltaText'] as String? ?? '';
          live[run] = p['replace'] == true ? delta : (live[run] ?? '') + delta;
        }
      }
      if (['final', 'aborted', 'error'].contains(p['state'])) {
        live.remove(run);
        _finishedRuns.add(run);
        for (final step in steps) {
          if (step.runId == run) step.done = true;
        }
        if (p['state'] == 'error') error = '${p['errorMessage'] ?? 'Agent run failed'}';
        unawaited(guard(history));
      }
    } else if (event == 'agent' && p['stream'] == 'thinking') {
      final data = p['data'] is Map ? Map<String, dynamic>.from(p['data'] as Map) : <String, dynamic>{};
      final run = '${p['runId']}';
      if (data['phase'] == 'persisted') return;
      final id = 'thinking:${data['itemId'] ?? 'latest'}';
      var step = _step(run, id);
      final text = data['text'];
      if (text is String) {
        step ??= (steps..add(LiveStep(runId: run, id: id, kind: LiveStepKind.thinking))).last;
        step.text = text;
      } else if (data['delta'] is String) {
        step ??= (steps..add(LiveStep(runId: run, id: id, kind: LiveStepKind.thinking))).last;
        step.text += data['delta'] as String;
      }
      // A thinking segment ends when anything after it starts.
      for (final s in steps) {
        if (s.runId == run && s != step && s.kind == LiveStepKind.thinking) s.done = true;
      }
    } else if (event == 'agent' && p['stream'] == 'tool') {
      final data = Map<String, dynamic>.from(p['data'] as Map? ?? {});
      final run = '${p['runId']}';
      final callId = '${data['toolCallId'] ?? data['name']}';
      final key = '$run:$callId';
      tools[key] = {...?tools[key], ...data};
      final id = 'tool:$callId';
      final step = _step(run, id) ?? (steps..add(LiveStep(runId: run, id: id, kind: LiveStepKind.tool))).last;
      step.tool = tools[key]!;
      final phase = data['phase'];
      if (phase == 'result' || phase == 'end' || phase == 'error') step.done = true;
      if (data['isError'] == true || phase == 'error') step.error = true;
      for (final s in steps) {
        if (s.runId == run && s.kind == LiveStepKind.thinking) s.done = true;
      }
    }
    changed();
  }

  String toolText(Map<String, dynamic> tool) => const JsonEncoder.withIndent('  ').convert(tool);
  @override
  void dispose() {
    disposed = true;
    approvals.dispose();
    unawaited(_events?.cancel());
    unawaited(client.dispose());
    unawaited(closeTransport?.call());
    super.dispose();
  }
}

class _OutgoingPrompt {
  _OutgoingPrompt({
    required this.selection,
    required this.sessionKey,
    required this.id,
    required this.message,
    required this.previousMatches,
  });
  final int selection;
  String sessionKey;
  final String id;
  final Map<String, dynamic> message;
  final int previousMatches;
  final int sentAt = DateTime.now().millisecondsSinceEpoch;
  PromptState state = PromptState.sending;
}

/// Where a prompt this device sent stands until its transcript row is loaded.
enum PromptState { sending, queued, undelivered }

enum LiveStepKind { thinking, tool }

class LiveStep {
  LiveStep({required this.runId, required this.id, required this.kind});
  final String runId, id;
  final LiveStepKind kind;
  String text = '';
  Map<String, dynamic> tool = const {};
  bool done = false, error = false;
}
