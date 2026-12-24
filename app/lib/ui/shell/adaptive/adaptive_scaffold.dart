// The home screen's frame on tablets and foldables:
// the conversation list as a rail or a sidebar on the left, the chat in the
// middle, 对话详情 as a column on the right (DSH Web's AppFrame, `push`
// presentation: the chat gives way, the panel's left edge moves with it).

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import 'adaptive_layout.dart';

/// The resolved [AdaptiveLayout] for everything under the home frame.
///
/// The chat header reads it to drop its ≡ key next to the rail, to name what
/// ≡ does, and to show the corner key that brings a folded panel back; 对话详情
/// reads it to choose page, sheet or panel.
class AdaptiveChrome extends InheritedWidget {
  const AdaptiveChrome({super.key, required this.layout, required super.child});

  final AdaptiveLayout layout;

  static AdaptiveChrome? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AdaptiveChrome>();

  /// The layout without listening (for a tap handler).
  static AdaptiveLayout? layoutOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AdaptiveChrome>()?.layout;

  /// The chat header draws its ≡ key (the rail carries its own).
  bool get showsMenuKey => layout.left != LeftPane.rail;

  /// What the ≡ key says it does.
  String get menuTooltip => menuTooltipFor(layout);

  static String menuTooltipFor(AdaptiveLayout layout) => switch (layout.menuAction) {
    MenuAction.collapse => appL10n.shellCollapseChatList,
    MenuAction.expand => appL10n.shellExpandChatList,
    MenuAction.overlay => appL10n.shellChatList,
  };

  /// The chat header shows the key that unfolds 对话详情 again.
  bool get showsPanelKey => layout.panelAvailable && !layout.panelShown;

  @override
  bool updateShouldNotify(AdaptiveChrome oldWidget) => oldWidget.layout != layout;
}
