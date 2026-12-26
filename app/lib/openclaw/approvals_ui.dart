import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/common/app_sheet.dart';
import '../ui/theme/app_icons.dart';
import '../ui/theme/theme.dart';
import 'approvals.dart';
import 'controller.dart';

/// Shows the open approvals one after another and closes with the last of them.
/// Swiping it away decides nothing: they stay open, and [ApprovalBanner] leads back.
Future<void> showGatewayApprovals(BuildContext context, ClawController controller) =>
    showAppSheet<void>(context, isScrollControlled: true, builder: (_) => ApprovalSheet(controller: controller));

class ApprovalSheet extends StatefulWidget {
  const ApprovalSheet({super.key, required this.controller});
  final ClawController controller;

  /// The sheet comes up by itself, maybe under a finger already on its way down.
  static const armDelay = Duration(milliseconds: 700);

  @override
  State<ApprovalSheet> createState() => _ApprovalSheetState();
}

class _ApprovalSheetState extends State<ApprovalSheet> {
  ClawController get c => widget.controller;
  GatewayApproval? _shown;
  bool _armed = false, _busy = false, _failed = false, _closed = false;
  Timer? _arm, _clock;

  @override
  void initState() {
    super.initState();
    c.addListener(_sync);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    _show(c.approvals.open.firstOrNull);
  }

  @override
  void dispose() {
    c.removeListener(_sync);
    _arm?.cancel();
    _clock?.cancel();
    super.dispose();
  }

  void _show(GatewayApproval? next) {
    _shown = next;
    _failed = _armed = false;
    _arm?.cancel();
    _arm = Timer(ApprovalSheet.armDelay, () {
      if (mounted) setState(() => _armed = true);
    });
  }

  void _sync() {
    if (!mounted || _busy || _closed) return;
    final open = c.approvals.open;
    if (open.any((a) => a.id == _shown?.id)) return setState(() {});
    if (open.isEmpty) {
      _closed = true;
      Navigator.of(context).pop();
      return;
    }
    setState(() => _show(open.first));
  }

  Future<void> _decide(String decision) async {
    final approval = _shown!, l = context.l10n, messenger = ScaffoldMessenger.maybeOf(context);
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final recorded = await c.approvals.resolve(approval, decision);
      if (recorded != decision) messenger?.showSnackBar(SnackBar(content: Text(l.ocApprovalSettled)));
    } on Object {
      if (mounted) _failed = true;
    }
    _busy = false;
    if (!mounted) return;
    setState(() {});
    if (!_failed) _sync();
  }

  @override
  Widget build(BuildContext context) {
    final a = _shown;
    if (a == null) return const SizedBox.shrink();
    final l = context.l10n, theme = Theme.of(context), colors = DshColors.of(context);
    final left = a.expiresAt.difference(DateTime.now());
    final ready = _armed && !_busy && c.connected;
    final session = c.sessions.where((s) => s['key'] == a.sessionKey).firstOrNull;
    final agent = c.agents.where((x) => x['id'] == a.agentId).firstOrNull?['name'] ?? a.agentId;
    final origin = [
      '$agent',
      if (session != null) ClawController.runningTitle(session) ?? '',
    ].where((s) => s.isNotEmpty).join(' · ');
    final others = c.approvals.open.length - 1;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(AppIcons.lock, size: 22, color: colors.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      a.title.isNotEmpty
                          ? a.title
                          : switch (a.kind) {
                              ApprovalKind.exec => l.ocApprovalExec,
                              ApprovalKind.plugin => l.ocApprovalPlugin,
                              ApprovalKind.system => l.ocApprovalSystem,
                            },
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                [
                  if (origin.isNotEmpty) origin,
                  l.ocApprovalExpires(
                    '${left.inMinutes.clamp(0, 999)}:${'${left.inSeconds.clamp(0, 1 << 30) % 60}'.padLeft(2, '0')}',
                  ),
                  if (others > 0) l.ocApprovalMore(others),
                ].join('  ·  '),
                style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary),
              ),
              if (a.warning.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(a.warning, style: theme.textTheme.bodyMedium?.copyWith(color: colors.warning)),
              ],
              const SizedBox(height: 14),
              Flexible(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.codeWellBg,
                    border: Border.all(color: colors.codeWellBorder),
                    borderRadius: BorderRadius.circular(AppShape.md),
                  ),
                  child: Scrollbar(
                    child: SingleChildScrollView(
                      key: ValueKey(a.id),
                      padding: const EdgeInsets.all(14),
                      child: SelectableText(
                        a.text,
                        style: a.kind == ApprovalKind.plugin
                            ? theme.textTheme.bodyMedium
                            : AppType.mono(size: 13.5, height: 1.5, color: colors.codeWellFg),
                      ),
                    ),
                  ),
                ),
              ),
              if (a.elsewhere.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(l.ocApprovalElsewhere(a.elsewhere), style: theme.textTheme.bodyMedium),
              ],
              if (_failed) ...[
                const SizedBox(height: 12),
                Text(l.ocApprovalFailed, style: theme.textTheme.bodyMedium?.copyWith(color: colors.danger)),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('approval-deny'),
                      onPressed: ready ? () => _decide('deny') : null,
                      child: Text(l.ocApprovalDeny),
                    ),
                  ),
                  if (a.decisions.contains('allow-once')) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const ValueKey('approval-allow-once'),
                        onPressed: ready ? () => _decide('allow-once') : null,
                        child: Text(l.ocApprovalAllowOnce),
                      ),
                    ),
                  ],
                ],
              ),
              if (a.decisions.contains('allow-always'))
                TextButton(
                  key: const ValueKey('approval-allow-always'),
                  onPressed: ready ? () => _decide('allow-always') : null,
                  child: Text(l.ocApprovalAllowAlways),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Above the composer while something waits for an answer.
class ApprovalBanner extends StatelessWidget {
  const ApprovalBanner({super.key, required this.count, required this.onReview});
  final int count;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, colors = DshColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        color: colors.warningContainer,
        child: ListTile(
          key: const ValueKey('gateway-approvals'),
          onTap: onReview,
          leading: Icon(AppIcons.lock, color: colors.onWarningContainer),
          title: Text(l.ocApprovalWaiting(count), style: TextStyle(color: colors.onWarningContainer)),
          trailing: TextButton(onPressed: onReview, child: Text(l.ocApprovalReview)),
        ),
      ),
    );
  }
}
