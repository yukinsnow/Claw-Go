import 'package:flutter/services.dart';

/// The app's haptics, by what happened rather than by strength.
abstract final class Feel {
  /// A selection moved.
  static void tick() => HapticFeedback.selectionClick();

  /// A key was pressed.
  static void tap() => HapticFeedback.lightImpact();

  /// A long press opening a menu, or picking something up.
  static void press() => HapticFeedback.mediumImpact();

  /// Something deleted, or a hold that went all the way.
  static void thud() => HapticFeedback.heavyImpact();

  /// A switch turned [on] or off.
  static void toggle(bool on) => on ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();

  static void sent() => HapticFeedback.lightImpact();
  static void stopped() => HapticFeedback.mediumImpact();
}
