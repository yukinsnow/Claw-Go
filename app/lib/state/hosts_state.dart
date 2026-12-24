import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../remote/secret_store.dart';
import '../remote/ssh/ssh_host_config.dart';
import '../remote/ssh/ssh_transport.dart';
import 'read_list_epoch.dart';

export '../remote/link_status.dart' show HostLinkStatus, HostLinkPhase, HostLinkStep, HostLinkError, HostLinkErrorKind;
export '../remote/ssh/ssh_transport.dart' show PresentedHostKey;
export '../remote/ssh/ssh_host_config.dart';

/// The three kinds of DSH host the app can talk to.
enum HostKind { local, ssh, relay }

/// Keystore-backed in the app; tests override with [MemorySecretStore].
final secretStoreProvider = Provider<SecretStore>((ref) => SecureSecretStore());

class HostsState {
  const HostsState({this.ssh = const [], this.loaded = false, this.readError});

  final List<SshHostConfig> ssh;
  final bool loaded;
  final AsyncError<Never>? readError;

  SshHostConfig? sshById(String id) {
    for (final h in ssh) {
      if (h.id == id) return h;
    }
    return null;
  }
}

/// Saved SSH hosts: configs in SharedPreferences, secrets in [SecretStore].
class HostsController extends Notifier<HostsState> {
  static const prefsKey = 'remote_ssh_hosts';

  SecretStore get _secrets => ref.read(secretStoreProvider);
  Future<void>? _loadAttempt;

  @override
  HostsState build() {
    _loadAttempt = _load();
    return const HostsState();
  }

  /// Shares the current read. A failed read is retried on the next request.
  Future<void> get ready => _loadAttempt ??= _load();

  Future<void> _load() async {
    final owner = ref;
    final String? raw;
    try {
      raw = (await SharedPreferences.getInstance()).getString(prefsKey);
    } catch (error, stack) {
      // An unreadable store may still contain hosts. Keep that distinct from a missing host.
      if (owner.mounted) {
        _loadAttempt = null;
        state = HostsState(readError: AsyncError(error, stack));
      }
      return;
    }

    var hosts = const <SshHostConfig>[];
    try {
      if (raw != null) {
        final list = jsonDecode(raw);
        if (list is List) hosts = list.map(SshHostConfig.fromJson).whereType<SshHostConfig>().toList();
      }
    } catch (_) {
      // Keep the existing fallback for corrupt JSON in a readable store.
    }
    if (owner.mounted) state = HostsState(ssh: hosts, loaded: true);
  }

  Future<bool> _waitForSnapshot() async {
    final owner = ref;
    await ready;
    return owner.mounted && state.loaded;
  }

  Future<bool> _persist(List<SshHostConfig> hosts) async {
    state = HostsState(ssh: List.unmodifiable(hosts), loaded: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(prefsKey, jsonEncode([for (final h in hosts) h.toJson()]));
    } catch (_) {
      return false;
    }
  }

  /// Adds or replaces [config]. With [secrets], stores the one matching the
  /// auth method and deletes the other kind, so a host never keeps a stale
  /// password next to its key.
  /// Returns the preferences write result. A false result does not undo the
  /// in-memory config or any completed secret operations.
  Future<bool> saveSsh(SshHostConfig config, {SshSecrets? secrets}) async {
    if (!await _waitForSnapshot()) return false;
    return _saveLoaded(config, secrets: secrets);
  }

  Future<bool> _saveLoaded(SshHostConfig config, {SshSecrets? secrets}) async {
    ref.read(readListCredentialEpochProvider.notifier).advance();
    if (secrets != null) await _writeSecrets(config, secrets);
    final hosts = [...state.ssh];
    final index = hosts.indexWhere((h) => h.id == config.id);
    if (index >= 0) {
      hosts[index] = config;
    } else {
      hosts.add(config);
    }
    return _persist(hosts);
  }

  Future<void> _writeSecrets(SshHostConfig config, SshSecrets secrets) async {
    final id = config.id;
    Future<void> put(String key, String? value) async {
      if (value == null || value.isEmpty) {
        await _secrets.delete(key);
      } else {
        await _secrets.write(key, value);
      }
    }

    await put(
      SshSecrets.attachTokenKey(id),
      config.dshMode == SshDshMode.attachOnly ? secrets.attachToken?.trim() : null,
    );
    if (config.auth == SshAuthMethod.password) {
      await put(SshSecrets.passwordKey(id), secrets.password);
      await _secrets.delete(SshSecrets.privateKeyKey(id));
      await _secrets.delete(SshSecrets.passphraseKey(id));
    } else {
      await put(SshSecrets.privateKeyKey(id), secrets.privateKey?.trim());
      await put(SshSecrets.passphraseKey(id), secrets.passphrase);
      await _secrets.delete(SshSecrets.passwordKey(id));
    }
  }

  /// Editors need a complete read before writing the loaded credentials back.
  Future<SshSecrets> loadSecrets(String id, {bool throwOnReadError = false}) async {
    Future<String?> get(String key) async {
      try {
        return await _secrets.read(key);
      } catch (_) {
        if (throwOnReadError) rethrow;
        return null;
      }
    }

    return SshSecrets(
      password: await get(SshSecrets.passwordKey(id)),
      privateKey: await get(SshSecrets.privateKeyKey(id)),
      passphrase: await get(SshSecrets.passphraseKey(id)),
      attachToken: await get(SshSecrets.attachTokenKey(id)),
    );
  }

  /// Removes the host and its secrets; switches back to 本机 if it was active.
  /// Returns whether the host list was saved; credential cleanup remains best effort.
  Future<bool> removeSsh(String id) async {
    if (!await _waitForSnapshot()) return false;
    final saved = await _persist([...state.ssh.where((h) => h.id != id)]);
    for (final key in [
      SshSecrets.passwordKey(id),
      SshSecrets.privateKeyKey(id),
      SshSecrets.passphraseKey(id),
      SshSecrets.attachTokenKey(id),
    ]) {
      try {
        await _secrets.delete(key);
      } catch (_) {}
    }
    return saved;
  }

  /// Trust on first use: remembers the key the person accepted.
  Future<void> pinHostKey(String id, PresentedHostKey key) async {
    if (!await _waitForSnapshot()) return;
    final host = state.sshById(id);
    if (host == null) return;
    await _saveLoaded(host.copyWith(hostKeyType: () => key.type, hostKeyFingerprint: () => key.fingerprint));
  }

  /// Forgets the pinned key (after the person confirmed the machine changed).
  Future<void> resetHostKey(String id) async {
    if (!await _waitForSnapshot()) return;
    final host = state.sshById(id);
    if (host == null) return;
    await _saveLoaded(host.copyWith(hostKeyType: () => null, hostKeyFingerprint: () => null));
  }
}

final hostsProvider = NotifierProvider<HostsController, HostsState>(HostsController.new);
