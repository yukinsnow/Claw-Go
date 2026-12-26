import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:openclaw_client/openclaw_client.dart';

/// Whether chats started here carry the owner's authority (`operator.admin`), which the Gateway
/// wants before an agent may change OpenClaw itself. Off until the person asks for it and somebody
/// approves this device on the Gateway; meanwhile the app stays connected without it.
class AdminAccess {
  AdminAccess(this._client, this._storage, this._key, this._changed);

  final GatewayClient _client;
  final FlutterSecureStorage _storage;
  final String _key;
  final void Function() _changed;

  static const scope = 'operator.admin';

  /// Approving usually happens in a browser on the same phone, which drops this connection. For
  /// this long, connecting again also checks for the approval.
  static const askWindow = Duration(minutes: 30);

  bool _wanted = false;
  DateTime? _askedAt;

  /// The Gateway's id for the request that waits for approval.
  String? requestId;

  bool get granted =>
      _client.connected &&
      (_client.hello['auth'] as Map?)?['scopes'] is List &&
      ((_client.hello['auth'] as Map)['scopes'] as List).contains(scope);
  bool get waiting => !granted && _askedAt != null;

  Future<void> load() async {
    final saved = await _storage.read(key: _key) ?? '';
    _wanted = saved == 'on';
    final asked = int.tryParse(saved.startsWith('asked:') ? saved.substring(6) : '');
    _askedAt = asked == null ? null : DateTime.fromMillisecondsSinceEpoch(asked);
    if (_askedAt != null && DateTime.now().difference(_askedAt!) > askWindow) await _forget();
  }

  Future<void> _forget() async {
    _wanted = false;
    _askedAt = null;
    requestId = null;
    await _storage.delete(key: _key);
  }

  /// [GatewayClient.connect], without the extra scope when the Gateway won't give it.
  Future<void> connect(String address, String token, DeviceIdentity identity) async {
    _client.admin = _wanted || _askedAt != null;
    try {
      await _client.connect(address, token, identity);
    } on GatewayException catch (e) {
      final details = e.details;
      if (!_client.admin || details is! Map || details['reason'] != 'scope-upgrade') rethrow;
      // Still waiting, or the approval was taken back.
      if (_askedAt == null) await _forget();
      if (details['requestId'] is String) requestId = details['requestId'] as String;
      _client.admin = false;
      await _client.connect(address, token, identity);
    }
    if (granted && !_wanted) {
      _wanted = true;
      _askedAt = null;
      requestId = null;
      await _storage.write(key: _key, value: 'on');
    }
  }

  /// Files the request. True once it is approved, false when it was turned down or ran out.
  /// The caller reconnects to use it.
  Future<bool> request() async {
    final result = await _client.request('device.scopes.requestUpgrade', {
      'scopes': [...GatewayClient.scopes, scope],
    });
    final id = requestId = (result as Map)['requestId'] as String;
    _askedAt = DateTime.now();
    await _storage.write(key: _key, value: 'asked:${_askedAt!.millisecondsSinceEpoch}');
    _changed();
    while (true) {
      try {
        final answer = await _client.request('device.scopes.waitUpgrade', {'requestId': id}) as Map;
        if (requestId != id) return false;
        if (answer['status'] == 'approved') return true;
      } on TimeoutException {
        continue;
      } on GatewayException {
        // Expired, or this Gateway can't tell.
      } on StateError {
        // Disconnected: the next connection finds out.
        return false;
      }
      if (requestId == id) await _forget();
      _changed();
      return false;
    }
  }

  Future<void> turnOff() => _forget();
}
