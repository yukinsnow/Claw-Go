import '../l10n/l10n.dart';
import 'controller.dart';

/// Captures protocol ownership once. Never repoints an open page to a new host
/// or conversation, or shows its delayed result after that scope has retired.
class GatewayFeatureScope {
  GatewayFeatureScope(this.controller, {this.session})
    : epoch = controller.workspaceEpoch,
      selection = controller.selectionRevision;
  final ClawController controller;
  final String? session;
  final int epoch, selection;
  bool get current =>
      !controller.disposed &&
      controller.connected &&
      controller.workspaceEpoch == epoch &&
      (session == null || (controller.sessionKey == session && controller.selectionRevision == selection));
  Future<dynamic> read(String method, [Map<String, dynamic> params = const {}]) async {
    if (!current) throw StateError(appL10n.ocFeatureScopeChanged);
    final methods = (controller.client.hello['features'] as Map?)?['methods'];
    if (methods is List && !methods.contains(method)) throw StateError(appL10n.ocFeatureUnavailable);
    try {
      final result = await controller.client.request(method, params);
      if (!current) throw StateError(appL10n.ocFeatureScopeChanged);
      return result;
    } catch (_) {
      if (!current) throw StateError(appL10n.ocFeatureScopeChanged);
      rethrow;
    }
  }
}

String safeFeatureError(Object error, ClawController c) =>
    c.token.isEmpty ? '$error' : '$error'.replaceAll(c.token, '[redacted]');
