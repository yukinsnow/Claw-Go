// The horizontal safe area, mirrored.
//
// A phone on its side reports its camera cutout (or a three-button
// navigation bar) on one side only. Content keeps clear of it on both sides,
// the way iOS hands out landscape safe areas, so a centred layout stays
// centred on the glass and left / right keys stay mirror images.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// [sideInsetOf] for a known [padding].
double sideInsetFor(EdgeInsets padding) => math.max(padding.left, padding.right);

/// [media] for content [inset] in from both sides: narrower by both insets,
/// with no horizontal system insets left (they are behind it now).
MediaQueryData sideTrimmed(MediaQueryData media, double inset) {
  EdgeInsets trim(EdgeInsets e) => EdgeInsets.fromLTRB(0, e.top, 0, e.bottom);
  return media.copyWith(
    size: Size(math.max(0, media.size.width - 2 * inset), media.size.height),
    padding: trim(media.padding),
    viewPadding: trim(media.viewPadding),
    viewInsets: trim(media.viewInsets),
    systemGestureInsets: trim(media.systemGestureInsets),
  );
}

/// Insets [child] by [sideInsetOf] on both sides and hands it a window
/// without horizontal insets, so it lays out as if there were no cutout.
///
/// Draws nothing itself: a page's backdrop stays edge to edge behind it.
/// The same widgets wrap [child] at every inset (zero when upright), so
/// turning the phone keeps its state.
class SideSafeArea extends StatelessWidget {
  const SideSafeArea({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final inset = sideInsetFor(media.padding);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: MediaQuery(data: sideTrimmed(media, inset), child: child),
    );
  }
}
