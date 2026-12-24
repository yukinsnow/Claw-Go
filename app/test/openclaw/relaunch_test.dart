import 'package:claw_go/openclaw/controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openclaw_client/openclaw_client.dart';

import 'host_catalog_test.dart' show MemoryStorage, NoSnapshots;
import 'workspaces_test.dart' show WorkspaceGateway;

class RelaunchGateway extends WorkspaceGateway {
  bool up = false;
  @override
  bool get connected => up;
  @override
  Future<Map<String, dynamic>> connect(String address, String token, DeviceIdentity identity) async {
    up = true;
    return {};
  }

  @override
  Future<void> disconnect() async => up = false;
}

const _host = {'claw.host.h1.address': 'wss://gw.example.test', 'claw.host.h1.token': 'secret'};

Future<ClawController> launch(MemoryStorage storage, RelaunchGateway gateway) async {
  // NoSnapshots: the offline cache is unavailable (dropped or oversized), so
  // everything asserted here must come from the small per-host UI store.
  final c = ClawController(profileId: 'h1', client: gateway, storage: storage, snapshots: NoSnapshots());
  await c.load();
  for (var i = 0; i < 50 && (c.busy || !c.connected); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  await pumpEventQueue();
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('hide toggles and last open chat survive a relaunch without the offline cache', () async {
    final storage = MemoryStorage({..._host});
    final first = await launch(storage, RelaunchGateway());
    expect(first.connected, isTrue);
    first.setHideUnnamedSessions(true);
    first.setHideAutomationSessions(true);
    await first.select('b');
    await pumpEventQueue();

    final second = await launch(storage, RelaunchGateway());
    expect(second.hideUnnamedSessions, isTrue);
    expect(second.hideAutomationSessions, isTrue);
    expect(second.hideChildSessions, isFalse);
    expect(second.sessionKey, 'b');
  });

  test('a chat deleted since last close opens a blank conversation', () async {
    final storage = MemoryStorage({..._host});
    final first = await launch(storage, RelaunchGateway());
    await first.select('b');
    await pumpEventQueue();

    final gateway = RelaunchGateway()..rows.removeWhere((r) => r['key'] == 'b');
    final second = await launch(storage, gateway);
    expect(second.connected, isTrue);
    expect(second.sessionKey, isEmpty);
    expect(gateway.calls.where((c) => c.$1 == 'sessions.messages.subscribe'), isEmpty);
  });

  test('last chat owned by another agent switches the agent filter to open it', () async {
    final storage = MemoryStorage({..._host});
    final rows = [
      {'key': 'agent:main:x', 'displayName': 'Main chat'},
      {'key': 'agent:helper:y', 'displayName': 'Helper chat'},
    ];
    final first = await launch(storage, RelaunchGateway()..rows = rows);
    first.selectAgent('helper');
    await first.select('agent:helper:y');
    await pumpEventQueue();
    // Simulate a stale agent preference pointing elsewhere.
    storage.values['claw.host.h1.ui'] = storage.values['claw.host.h1.ui']!.replaceFirst(
      '"agent":"helper"',
      '"agent":"main"',
    );

    final second = await launch(storage, RelaunchGateway()..rows = rows);
    expect(second.sessionKey, 'agent:helper:y');
    expect(second.selectedAgent, 'helper');
  });

  test('host removal deletes the stored UI state', () async {
    final storage = MemoryStorage({..._host});
    final c = await launch(storage, RelaunchGateway());
    c.setHideChildSessions(true);
    await pumpEventQueue();
    expect(storage.values.containsKey('claw.host.h1.ui'), isTrue);
    await c.removeHost();
    expect(storage.values.containsKey('claw.host.h1.ui'), isFalse);
  });
}
