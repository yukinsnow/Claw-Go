// The overview card at the top of hub pages (settings, phone control): the one
// thing on the page that matters most, at a glance.

import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/theme.dart';

/// Row chevron with its optical correction: the glyph's ink sits 7dp inside its
/// 20dp box on the right, so it is nudged 3dp outward to end where a switch
/// track ends (16dp from the card edge with 12dp row padding).
class OverviewChevron extends StatelessWidget {
  const OverviewChevron({super.key});

  /// How far the drawn chevron is moved right.
  static const nudge = 3.0;

  /// Rightmost ink of the 20dp Material chevron inside its box.
  static const inkRight = 15.58 / 24 * 20;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(nudge, 0),
      child: ExcludeSemantics(child: Icon(AppIcons.disclosure, size: 20, color: DshColors.of(context).textTertiary)),
    );
  }
}
