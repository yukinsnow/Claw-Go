import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';

/// "搜索对话" at the top of the sessions drawer. Opens [SessionSearchPage];
/// picking a result opens that conversation and closes the drawer.
class SessionSearchBar extends ConsumerWidget {
  const SessionSearchBar({
    super.key,
    required this.onClose,
    this.padding = const EdgeInsets.fromLTRB(10, 2, 10, 6),
    required this.onSearch,
    this.trailing,
  });

  /// Closes the drawer.
  final VoidCallback onClose;

  /// Protocol-specific search; the shared search surface stays identical.
  final VoidCallback onSearch;
  final EdgeInsetsGeometry padding;

  /// A key beside the bar, outside it (the list's options when nothing else
  /// in the drawer has room for them).
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tertiary = DshColors.of(context).textTertiary;
    final bar = Semantics(
      button: true,
      label: l10n.shellSearchChats,
      onTap: onSearch,
      excludeSemantics: true,
      child: GlassSurface(
        tier: GlassTier.pill,
        stadium: true,
        onTap: onSearch,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              Icon(AppIcons.search, size: 20, color: tertiary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.shellSearchChats,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: tertiary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: padding,
      child: trailing == null
          ? bar
          : Row(
              children: [
                Expanded(child: bar),
                trailing!,
              ],
            ),
    );
  }
}
