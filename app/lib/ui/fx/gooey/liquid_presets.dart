// Portions derived from Libraries.dev Gooey (https://github.com/Jakubantalik/Libraries.dev), MIT, Copyright (c) 2026 Jakub Antalik. See THIRD_PARTY_NOTICES.md.

import 'package:flutter/animation.dart';

import 'liquid_engine.dart';

/// The author's liquid tabs (sites/gooey `Tabs`): a 30 px pill slid by your
/// own animation, the liquid trailing it. The demo uses the default
/// [MoveTuning]; at this blur its droplet can show as a separate bead for a
/// couple of frames at full speed. [move] is the reference doc's tab recipe:
/// more stretch, a smaller droplet.
abstract final class LiquidTabs {
  static const move = MoveTuning(stretch: 0.6, trail: 0.35);

  /// Goo blur for a 30 px pill: a larger σ rounds its caps flat.
  static const blur = 3.5;
  static const slide = Duration(milliseconds: 250);
  static const slideCurve = Cubic(0.3, 1.05, 0.4, 1);
  static const height = 30.0;

  /// Around the tabs, and between them.
  static const padding = 3.0;
  static const gap = 3.0;
}
