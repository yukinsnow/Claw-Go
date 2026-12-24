// 引用追问 in the composer and in the bubble it becomes. The passage itself
// travels as a Markdown blockquote (`state/composer_quote.dart`).

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../state/composer_quote.dart';
import '../../common/expand_reveal.dart';
import '../../theme/theme.dart';

/// Keeps the outgoing tray inside [ExpandReveal] until it unmounts the child.
class ClosingTrayChild extends StatefulWidget {
  const ClosingTrayChild(this.child, {super.key});

  final Widget? child;

  @override
  State<ClosingTrayChild> createState() => _ClosingTrayChildState();
}

class _ClosingTrayChildState extends State<ClosingTrayChild> {
  Widget _last = const SizedBox.shrink();

  @override
  Widget build(BuildContext context) => _last = widget.child ?? _last;
}

/// The quote a sent message opens with, at the top of its bubble: a thin
/// bar and up to two quiet lines (secondary text: the only quiet colour that
/// passes AA on the bubble).
class BubbleQuote extends StatelessWidget {
  const BubbleQuote(this.quote, {super.key, this.color});

  final String quote;

  /// Optional ink override (for gradient or high-contrast bubbles where [ColorScheme.onSurfaceVariant] lacks contrast).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final surfaces = DshSurfaces.of(context);
    final ink = color;
    // One step under the message text, still on the chat text scale.
    final style = AppType.chatBody(
      context,
      scale: 14 / 16,
      color: ink == null ? theme.colorScheme.onSurfaceVariant : ink.withValues(alpha: 0.85),
    );
    return Semantics(
      label: l10n.chatQuoteSemantics(quoteLine(quote)),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: (ink ?? surfaces.onUserBubble).withValues(alpha: ink == null ? 0.25 : 0.45),
              width: 2,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Text(quoteLine(quote), maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
        ),
      ),
    );
  }
}
