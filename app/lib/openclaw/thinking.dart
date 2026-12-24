import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'controller.dart';
import 'home.dart' show gatewayModelSelected;

/// The stored id can differ from its label (e.g. low is displayed as on).
class ThinkingProfile {
  ThinkingProfile._(this.identity, this.levels, this.explicit, this.inherited);
  final (Object?, Object?, Object?) identity;
  final Map<String, String> levels;
  final String? explicit, inherited;

  static final _id = RegExp(r'^[a-zA-Z0-9_-]{1,32}$');
  static String? _valid(dynamic value) => value is String && _id.hasMatch(value) ? value : null;

  static Map<String, String> _levels(Map<String, dynamic> source) {
    final result = <String, String>{};
    final entries = source['thinkingLevels'];
    if (entries is List) {
      for (final entry in entries.whereType<Map>()) {
        final id = _valid(entry['id']);
        if (id == null) continue;
        final label = entry['label'];
        result.putIfAbsent(
          id,
          () => label is String && label.trim().isNotEmpty && label.length <= 40 ? label.trim() : id,
        );
      }
    }
    final options = source['thinkingOptions'];
    if (result.isEmpty && options is List) {
      for (final item in options) {
        final id = _valid(item);
        if (id != null) result[id] = id;
      }
    }
    return result;
  }

  factory ThinkingProfile.read(ClawController c) {
    final row = c.sessions.where((s) => s['key'] == c.sessionKey).firstOrNull ?? const <String, dynamic>{};
    final identity = (
      row['sessionId'],
      row['modelProvider'] ?? row['providerOverride'],
      row['model'] ?? row['modelOverride'],
    );
    var levels = _levels(row);
    var inherited = _valid(row['thinkingDefault']);
    if (levels.isEmpty && row['thinkingLevels'] == null && row['thinkingOptions'] == null) {
      final matches = c.models.where((m) => gatewayModelSelected(c, m)).toList();
      if (matches.length == 1) {
        levels = _levels(matches.single);
        inherited ??= _valid(matches.single['thinkingDefault']);
      }
    }
    return ThinkingProfile._(identity, levels, _valid(row['thinkingLevel']), inherited);
  }

  String label(L10n l, String id) {
    final name = levels[id] ?? id;
    return switch (name.toLowerCase()) {
      'off' => l.ocEffortOff,
      'on' => l.ocEffortOn,
      'minimal' => l.ocEffortMinimal,
      'low' => l.ocEffortLow,
      'medium' => l.ocEffortMedium,
      'high' => l.ocEffortHigh,
      'xhigh' => l.ocEffortXhigh,
      'adaptive' => l.ocEffortAdaptive,
      'max' => l.ocEffortMax,
      'ultra' => l.ocEffortUltra,
      'persistent' => l.ocEffortPersistent,
      _ => name,
    };
  }
}

class ThinkingChoices extends StatelessWidget {
  const ThinkingChoices({
    super.key,
    required this.profile,
    required this.busy,
    required this.failed,
    required this.onSelect,
  });
  final ThinkingProfile profile;
  final bool busy, failed;
  final void Function(ThinkingProfile, String?) onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final inherited = profile.inherited;
    final defaultLabel = inherited == null
        ? l.ocEffortDefault
        : '${l.ocEffortDefault} · ${profile.label(l, inherited)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.ocEffort, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(profile.levels.isEmpty ? l.ocEffortUnavailable : l.ocEffortHint, style: theme.textTheme.bodySmall),
        if (profile.levels.isNotEmpty || profile.explicit != null) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final id in <String?>[null, ...profile.levels.keys])
                ChoiceChip(
                  key: ValueKey(('effort', id)),
                  label: Text(id == null ? defaultLabel : profile.label(l, id)),
                  selected: id == profile.explicit,
                  onSelected: busy
                      ? null
                      : (selected) {
                          if (selected) onSelect(profile, id);
                        },
                ),
            ],
          ),
        ],
        if (busy) const LinearProgressIndicator(),
        if (failed)
          Text(
            l.ocEffortFailed,
            key: const ValueKey('effort-error'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
      ],
    );
  }
}
