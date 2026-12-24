// The phone counterpart of DSH Web's right-side session panels (trajectory,
// changes, files, progress, context, subagents) as one full-screen page with a
// glass segmented control — and, on bigger windows, the same tabs as a sheet
// (medium) or a column beside the chat (wide).

import 'package:flutter/material.dart';

import '../../feel/feel.dart';
import '../common/segmented_pill.dart';

/// Capsule tabs with the [SegmentedPill] look (track, thumb, labels), but the
/// thumb follows the [TabController]'s swipe progress, moving with the pages.
class GlassSegments extends StatelessWidget {
  const GlassSegments({super.key, required this.controller, required this.labels});

  final TabController controller;
  final List<String> labels;

  void _select(int i) {
    if (controller.index != i) Feel.tick();
    controller.animateTo(i);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final animation = controller.animation!;
    const inset = SegmentedPill.inset;
    final track = dark ? Colors.white.withValues(alpha: 0.07) : colors.onSurface.withValues(alpha: 0.06);
    final thumb = dark ? Colors.white.withValues(alpha: 0.2) : Colors.white;
    final style = SegmentedPill.labelStyle(context);
    return DecoratedBox(
      decoration: ShapeDecoration(color: track, shape: const StadiumBorder()),
      child: SizedBox(
        height: 36,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final segment = (constraints.maxWidth - 2 * inset) / labels.length;
            return AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final at = animation.value;
                return Stack(
                  children: [
                    Positioned(
                      left: inset + at * segment,
                      top: inset,
                      bottom: inset,
                      width: segment,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: thumb,
                          shape: const StadiumBorder(),
                          shadows: dark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 6,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: inset),
                      child: Row(
                        children: [
                          for (final (i, label) in labels.indexed)
                            Expanded(
                              child: Semantics(
                                button: true,
                                selected: (at - i).abs() < 0.5,
                                inMutuallyExclusiveGroup: true,
                                label: label,
                                excludeSemantics: true,
                                // A screen reader's tap, as the finger's below.
                                onTap: () => _select(i),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _select(i),
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          label,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: style.copyWith(
                                            fontWeight: (at - i).abs() < 0.5 ? FontWeight.w600 : FontWeight.w500,
                                            color: Color.lerp(
                                              colors.onSurface,
                                              colors.onSurfaceVariant,
                                              (at - i).abs().clamp(0.0, 1.0),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
