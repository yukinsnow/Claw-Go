import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import 'controller.dart';
import 'host_catalog.dart';
import 'notifications.dart';

/// One owner above both navigators. Never depends on whichever chat is visible.
class ClawNotificationHost extends ConsumerStatefulWidget {
  const ClawNotificationHost({super.key, required this.catalog, required this.onTap, required this.child});
  final GatewayHostCatalog catalog;
  final Future<void> Function(ClawNotificationTarget) onTap;
  final Widget child;
  @override
  ConsumerState<ClawNotificationHost> createState() => _ClawNotificationHostState();
}

class _ClawNotificationHostState extends ConsumerState<ClawNotificationHost> with WidgetsBindingObserver {
  String? _last;
  Timer? _heartbeat;
  void _live({bool force = false}) {
    if (!mounted) return;
    final state = taskSnapshot(_gateways.keys);
    final key = jsonEncode(state);
    if (!force && key == _last) return;
    _last = key;
    _heartbeat?.cancel();
    if (state['count'] != 0) _heartbeat = Timer(const Duration(minutes: 1), () => _live(force: true));
    unawaited(_publish(state));
  }

  Future<void> _publish(Map<String, Object> state) async {
    try {
      await _bridge.channel.invokeMethod<void>('live', state);
    } on MissingPluginException {
      return;
    } on PlatformException catch (e) {
      debugPrint('Running tasks: ${e.code}');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    for (final c in _gateways.keys.where((c) => c.connected)) {
      unawaited(c.approvals.refresh());
      unawaited(c.guard(c.refreshSessions));
    }
    _live(force: true);
  }

  final _gateways = <ClawController, StreamSubscription<Map<String, dynamic>>>{};
  late final ClawNotificationBridge _bridge;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bridge = ref.read(clawNotificationBridgeProvider);
    widget.catalog.addListener(_syncGateways);
    _syncGateways();
    unawaited(
      _bridge.listen((target) {
        if (mounted) unawaited(widget.onTap(target));
      }),
    );
  }

  void _syncGateways() {
    final owners = widget.catalog.controllers;
    for (final old in _gateways.keys.toList()) {
      if (!owners.containsValue(old)) {
        old.removeListener(_live);
        unawaited(_gateways.remove(old)!.cancel());
      }
    }
    for (final entry in owners.entries) {
      final c = entry.value;
      if (_gateways.containsKey(c)) continue;
      c.addListener(_live);
      final tracker = GatewayNoticeTracker();
      _gateways[c] = c.client.events.listen((frame) {
        final notice = tracker.consume(frame);
        final address = c.address, token = c.token, epoch = c.workspaceEpoch;
        if (notice != null) {
          unawaited(
            _post(
              notice,
              c,
              ClawNotificationTarget(backend: 'openclaw', host: entry.key, session: notice.session),
              current: () =>
                  identical(widget.catalog.controllers[entry.key], c) &&
                  !c.disposed &&
                  c.connected &&
                  c.workspaceEpoch == epoch &&
                  c.address == address &&
                  c.token == token,
            ),
          );
        }
      }, onError: (Object _) {});
    }
    _live();
  }

  Future<void> _post(
    ClawNotice notice,
    ClawController c,
    ClawNotificationTarget target, {
    required bool Function() current,
  }) async {
    if (!mounted || !current() || !ref.read(clawNotificationsEnabledProvider)) return;
    // Settings can be disabled while permission checks are in flight.
    final status = await _bridge.status();
    if (!mounted || !current() || !ref.read(clawNotificationsEnabledProvider) || status['enabled'] != true) return;
    await _bridge.show(
      id: jsonEncode([target.backend, target.host, notice.id]),
      title: noticeTitle(c, notice.session),
      body: notice.body,
      target: target,
      stillCurrent: () => mounted && current() && ref.read(clawNotificationsEnabledProvider),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeat?.cancel();
    for (final c in _gateways.keys) {
      c.removeListener(_live);
    }
    widget.catalog.removeListener(_syncGateways);
    for (final sub in _gateways.values) {
      unawaited(sub.cancel());
    }
    _bridge.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The chat a notification is about, by name. Every agent has a main chat of the same name, so those
/// name the agent too.
String noticeTitle(ClawController c, String session) {
  if (session.isEmpty) return 'Claw-Go';
  final row = c.sessions.where((s) => s['key'] == session).firstOrNull;
  final name = (row == null ? null : ClawController.runningTitle(row)) ?? appL10n.ocUntitledChat;
  final short = name.replaceAll(RegExp(r'\s+'), ' ').characters.take(48).toString();
  if (c.agents.length < 2 || !(session.endsWith(':main') || row?['kind'] == 'main')) return short;
  final id = ClawController.sessionAgentId({...?row, 'key': session});
  final agent = c.agents.where((a) => a['id'] == id).firstOrNull?['name'];
  return agent is String && agent.trim().isNotEmpty ? '${agent.trim()} · $short' : short;
}

Map<String, Object> taskSnapshot(Iterable<ClawController> hosts) {
  int count = 0;
  Map<String, dynamic>? first;
  for (final c in hosts.where((c) => c.connected && !c.disposed)) {
    for (final row in c.sessions.where(c.isSessionRunning)) {
      count++;
      if (first == null || (first['status'] == 'queued' && row['status'] != 'queued')) first = row;
    }
  }
  final title = [first?['displayName'], first?['label']]
      .whereType<String>()
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty && s != first?['key'] && !s.startsWith('agent:'))
      .firstOrNull;
  return {
    'count': count,
    'queued': first?['status'] == 'queued',
    'title': title?.characters.take(48).toString() ?? 'OpenClaw',
  };
}
