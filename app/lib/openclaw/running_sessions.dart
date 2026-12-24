import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'controller.dart';

/// Shortcuts only: each conversation remains in its usual group.
class RunningSessions extends StatelessWidget {
  const RunningSessions({super.key, required this.rows, required this.controller, required this.onJump});
  final List<Map<String, dynamic>> rows;
  final ClawController controller;
  final void Function(String key, Object? sessionId) onJump;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final names = {for (final agent in controller.agents) agent['id']: agent['name']};
    Widget task(Map<String, dynamic> row) {
      final key = row['key'] as String, id = row['sessionId'];
      final agent = ClawController.sessionAgentId(row);
      final name = names[agent];
      final title = ClawController.runningTitle(row) ?? context.l10n.ocUntitledChat;
      return ListTile(
        key: ValueKey(('running-chat', key)),
        selected: controller.sessionKey == key,
        selectedTileColor: colors.primary.withValues(alpha: .1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        minLeadingWidth: 16,
        horizontalTitleGap: 10,
        dense: true,
        leading: const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2)),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 94),
          child: Text(
            name is String && name.trim().isNotEmpty ? name : agent,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(color: colors.primary),
          ),
        ),
        onTap: () => onJump(key, id),
      );
    }

    return ExpansionTile(
      initiallyExpanded: true,
      dense: true,
      tilePadding: const EdgeInsets.symmetric(horizontal: 10),
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text('${context.l10n.ocRunningChats} · ${rows.length}', style: theme.textTheme.titleSmall),
      children: [for (final row in rows) task(row)],
    );
  }
}
