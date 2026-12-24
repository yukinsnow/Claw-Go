import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// One figure of a [PageHero]: the value (number in tabular figures, unit
/// smaller and quieter) over a short label.
class HeroStat extends StatelessWidget {
  const HeroStat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  /// `12 分钟`, `1.2 GB`, `85%` → number + unit. The unit must start with a
  /// non-digit, so a bare `34` or `3080` stays whole; nor with `-` / `+`, so a
  /// version like `0.2.1-rc.2` stays whole too.
  static final _numberThenUnit = RegExp(r'^([0-9][0-9.,:]*)(\s*)([^0-9\s.,:+\-].*)$');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = DshColors.of(context);
    final numberStyle = AppType.tabular(theme.textTheme.titleLarge!);
    final unitStyle = theme.textTheme.labelMedium?.copyWith(color: colors.textTertiary, fontWeight: FontWeight.w400);
    final match = _numberThenUnit.firstMatch(value.trim());
    final Widget figure = match == null
        ? Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: numberStyle)
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(text: match.group(1), style: numberStyle),
                // Keep the author's spacing: `2 小时` has a space, `85%` none.
                TextSpan(text: '${match.group(2)}${match.group(3)}', style: unitStyle),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          figure,
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textTertiary),
          ),
        ],
      ),
    );
  }
}
